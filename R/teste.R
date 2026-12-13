library(fredr)
library(tidyverse)
library(lubridate)
library(tidysynth)

fredr_set_key("34dd6fed84eb05fde2a5556dfcee5a44")

paises_ids <- c(
  "Brasil"        = "BRAPROINDMISMEI",
  "Mexico"        = "MEXPRINTO01IXOBSAM",
  "India"         = "INDPROINDMISMEI",
  "Africa_do_Sul" = "ZAFPROMANMISMEI",
  "Chile"         = "CHLPROINDMISMEI",
  "Colombia"      = "COLPRINTO01IXOBSAM",
  "Polonia"       = "POLPROINDMISMEI",
  "Turquia"       = "TURPROINDMISMEI",
  "Indonesia"     = "IDNPROMANMISMEI"   # confirmado: mensal, dessazonalizado, 1986-2023, Index 2015=100
)

# ---------------------------------------------------------------------------
# 0. Descoberta automática de mais doadores (pool ainda pequeno demais)
# ---------------------------------------------------------------------------
# Em vez de sair garimpando IDs de série manualmente (fácil de errar código
# ou pegar frequência/cobertura erradas), usamos a própria API do FRED para
# BUSCAR candidatos de produção industrial por país e VALIDAR automaticamente
# se cada um tem cobertura mensal completa 2002-2019, sem buracos, antes de
# aceitar o candidato no painel. Só entra quem passa no teste de cobertura.

candidatos_paises <- c(
  "Argentina", "Peru", "Malaysia", "Thailand", "Russia",
  "Hungary", "Philippines", "Romania", "Vietnam", "Egypt",
  "Czech Republic", "Israel", "Morocco", "Bulgaria", "Slovakia",
  "Slovenia", "Croatia", "Serbia", "Ukraine", "Kazakhstan",
  "Ecuador", "Costa Rica", "Uruguay", "Paraguay", "Bolivia",
  "Sri Lanka", "Pakistan", "Bangladesh", "Tunisia", "Estonia",
  "Latvia", "Lithuania", "Greece", "Portugal", "Korea",
  "Japan", "China", "Australia", "New Zealand", "Canada",
  "Norway", "Finland", "Austria", "Belgium", "Switzerland"
)

datas_alvo <- seq(as.Date("2002-01-01"), as.Date("2019-12-01"), by = "month")

buscar_serie_valida <- function(nome_pais) {

  cat("Verificando:", nome_pais, "... ")

  resultado <- tryCatch({

    # Tenta duas frases de busca diferentes, porque a nomenclatura do FRED/OECD
    # varia (alguns países aparecem só sob "Industrial Production", não sob
    # "Production of Total Industry")
    frases_busca <- c(
      paste("Production of Total Industry", nome_pais),
      paste("Industrial Production Index", nome_pais)
    )

    candidatos <- map_dfr(frases_busca, function(frase) {
      tryCatch(
        fredr_series_search_text(search_text = frase, limit = 20),
        error = function(e) NULL
      )
    })

    # Guarda contra o caso em que NENHUMA das frases de busca retornou
    # resultado (map_dfr, nesse caso, gera um tibble sem colunas, e um
    # distinct(id) quebraria por falta da coluna).
    if (nrow(candidatos) == 0 || !"id" %in% names(candidatos)) {
      cat("sem candidatos.\n")
      return(NULL)
    }

    candidatos <- candidatos %>% distinct(id, .keep_all = TRUE)

    # Prioriza séries mensais, dessazonalizadas, com index 2015=100 (padrão
    # OECD MEI que o script já usa para os demais países)
    candidatos <- candidatos %>%
      filter(frequency_short == "M") %>%
      arrange(desc(seasonal_adjustment_short == "SA"), desc(observation_end))

    if (nrow(candidatos) == 0) {
      cat("nenhuma série mensal encontrada.\n")
      return(NULL)
    }

    for (sid in candidatos$id) {
      Sys.sleep(0.3)  # respeita o rate limit da API do FRED (~120 req/min)
      obs <- tryCatch(
        fredr(series_id = sid, observation_start = as.Date("2002-01-01"),
              observation_end = as.Date("2019-12-01")),
        error = function(e) NULL
      )
      if (is.null(obs) || nrow(obs) == 0) next

      gaps <- length(setdiff(datas_alvo, obs$date))
      if (gaps == 0) {
        cat("OK ->", sid, "\n")
        return(tibble(pais = nome_pais, series_id = sid))
      }
    }
    cat("candidatos existem, mas nenhum sem gaps.\n")
    NULL
  }, error = function(e) {
    cat("erro inesperado (", conditionMessage(e), ") - pulando.\n")
    NULL
  })

  resultado
}

cat("\n--- Buscando e validando candidatos adicionais no FRED (pode levar alguns minutos) ---\n")
descobertas <- map_dfr(candidatos_paises, buscar_serie_valida)

if (nrow(descobertas) > 0) {
  cat("Séries aprovadas (cobertura mensal completa 2002-2019, sem gaps):\n")
  print(descobertas)
  cat("\nAdicione as que quiser ao vetor `paises_ids` acima, ex.:\n")
  cat(paste0('  "', descobertas$pais, '" = "', descobertas$series_id, '"'), sep = "\n")
} else {
  cat("Nenhum candidato novo passou na validação de cobertura completa.\n")
  cat("Tente relaxar o filtro de gaps ou usar séries trimestrais interpoladas.\n")
}

# Depois de rodar o bloco acima e decidir quais países entram, adicione-os
# manualmente a `paises_ids` (nome do país = series_id validado) e rode o
# restante do script normalmente. Isso mantém o controle explícito de quem
# entra no pool, em vez de aceitar qualquer série automaticamente.

painel_bruto <- map_dfr(
  paises_ids,
  ~ fredr(series_id = .x, observation_start = as.Date("2002-01-01")),
  .id = "pais"
)

# ---------------------------------------------------------------------------
# 1. Checagem de integridade do painel (datas faltantes / desalinhadas)
# ---------------------------------------------------------------------------
# Antes de qualquer coisa, garante que cada país tem uma série mensal
# completa entre jan/2002 e dez/2019 SEM buracos. Se algum país falhar
# aqui, o mes_id abaixo ficaria desalinhado e o modelo inteiro seria inválido.

datas_esperadas <- seq(as.Date("2002-01-01"), as.Date("2019-12-01"), by = "month")

checagem_cobertura <- painel_bruto %>%
  filter(date <= as.Date("2019-12-01")) %>%
  group_by(pais) %>%
  summarise(
    n_obs = n(),
    data_min = min(date),
    data_max = max(date),
    n_esperado = length(datas_esperadas),
    datas_faltantes = list(setdiff(datas_esperadas, date)),
    .groups = "drop"
  )

cat("\n--- Checagem de cobertura temporal por país ---\n")
print(checagem_cobertura %>% select(pais, n_obs, data_min, data_max, n_esperado))

paises_com_gap <- checagem_cobertura %>%
  filter(lengths(datas_faltantes) > 0) %>%
  pull(pais)

if (length(paises_com_gap) > 0) {
  cat("\nAVISO: os seguintes países têm meses faltantes e serão excluídos",
      "da análise até serem investigados manualmente:\n")
  print(paises_com_gap)
}

# ---------------------------------------------------------------------------
# 2. Construção do índice temporal a partir da DATA (não de row_number cego)
# ---------------------------------------------------------------------------
# mes_id é calculado como número de meses desde jan/2002, usando a data real.
# Isso garante que mes_id == 156 signifique dez/2014 para TODOS os países,
# mesmo que algum tenha início de série ou pequenas diferenças de cobertura.

painel_preparado <- painel_bruto %>%
  filter(date <= as.Date("2019-12-01")) %>%
  filter(!pais %in% paises_com_gap) %>%
  arrange(pais, date) %>%
  group_by(pais) %>%
  mutate(
    mes_id = interval(as.Date("2002-01-01"), date) %/% months(1) + 1,
    base_dez2014 = value[date == as.Date("2014-12-01")],
    value_norm = (value / base_dez2014) * 100
  ) %>%
  ungroup() %>%
  drop_na(value_norm)

# Confirma que dez/2014 corresponde a mes_id == 156 para todos os países
checagem_mes_id <- painel_preparado %>%
  filter(date == as.Date("2014-12-01")) %>%
  distinct(pais, mes_id)

cat("\n--- Confirmação: mes_id de Dezembro/2014 por país (deve ser 156) ---\n")
print(checagem_mes_id)

if (any(checagem_mes_id$mes_id != 156)) {
  stop("mes_id de dez/2014 não é 156 para todos os países. Corrija o alinhamento antes de continuar.")
}

# ---------------------------------------------------------------------------
# 3. Gráfico descritivo (trajetórias normalizadas)
# ---------------------------------------------------------------------------
ggplot(painel_preparado, aes(x = date, y = value_norm, color = pais)) +
  geom_line(alpha = 0.7, linewidth = 0.8) +
  geom_vline(xintercept = as.Date("2014-12-01"), linetype = "dashed", color = "black") +
  geom_hline(yintercept = 100, linetype = "dotted", color = "gray50") +
  labs(
    title = "Trajetória da Produção Industrial (Países Emergentes)",
    subtitle = "Índice normalizado: Dezembro de 2014 = 100",
    x = "Ano",
    y = "Índice (Dez/2014 = 100)",
    color = "País"
  ) +
  theme_minimal()

# ---------------------------------------------------------------------------
# 4. Controle sintético
# ---------------------------------------------------------------------------
# Predictors reformulados:
# - Removidas as âncoras de mês único (ipi_set_2014, ipi_nov_2014), que
#   forçavam o ajuste nos últimos meses antes do tratamento e induziam
#   sobreajuste (overfitting) em ruído de curto prazo específico do Brasil.
# - Mantidas apenas médias de janelas amplas, definidas por lógica econômica
#   (pré-crise, crise 2008-09, recuperação), sem otimizar em cima do
#   resultado já conhecido.
# - generate_placebos = TRUE liga a inferência por permutação (padrão Abadie),
#   necessária para dizer se o efeito é estatisticamente distinguível de ruído.

modelo_sintetico <- painel_preparado %>%
  synthetic_control(
    outcome = value_norm,
    unit = pais,
    time = mes_id,
    i_unit = "Brasil",
    i_time = 156,
    generate_placebos = TRUE
  ) %>%
  generate_predictor(
    time_window = 1:80,
    media_boom_pre_08 = mean(value_norm, na.rm = TRUE)
  ) %>%
  generate_predictor(
    time_window = 81:92,
    media_choque_08 = mean(value_norm, na.rm = TRUE)
  ) %>%
  generate_predictor(
    time_window = 93:156,
    media_recuperacao = mean(value_norm, na.rm = TRUE)
  ) %>%
  generate_weights(optimization_window = 1:156) %>%
  generate_control()

grafico_trajetoria <- modelo_sintetico %>%
  plot_trends() +
  labs(
    title = "Produção Industrial: Brasil Real vs. Brasil Sintético",
    subtitle = "Intervenção estrutural em Dezembro de 2014",
    x = "Meses desde Jan/2002",
    y = "Índice (Dez 2014 = 100)"
  ) +
  theme_minimal()

print(grafico_trajetoria)

# ---------------------------------------------------------------------------
# 5. Pesos do Brasil sintético
# ---------------------------------------------------------------------------
pesos_doadores <- modelo_sintetico %>%
  grab_synthetic_control() %>%
  arrange(desc(weight)) %>%
  filter(weight > 0.001) %>%
  select(País = unit, Peso = weight) %>%
  mutate(Peso = round(Peso, 4))

cat("\n--- Pesos do Brasil Sintético ---\n")
print(pesos_doadores)

# ---------------------------------------------------------------------------
# 6. Efeito estimado (bruto, sem inferência ainda)
# ---------------------------------------------------------------------------
tabela_impacto <- modelo_sintetico %>%
  grab_synthetic_control() %>%
  filter(mes_id > 156) %>%
  summarise(
    Meses_Avaliados = n(),
    Perda_Media_Mensal_Pontos = mean(real_y - synth_y),
    Perda_Acumulada_Pontos = sum(real_y - synth_y)
  )

cat("\n--- Estimativa do Efeito (bruto) na Indústria (2015-2019) ---\n")
print(tabela_impacto)

# ---------------------------------------------------------------------------
# 7. Inferência por placebos (essencial para reivindicar causalidade)
# ---------------------------------------------------------------------------
# Compara o ajuste pré-tratamento (RMSPE pré) com o gap pós-tratamento do
# Brasil contra a distribuição do mesmo gap em cada país doador tratado
# como "placebo". Um resultado é considerado informativo quando o gap do
# Brasil é grande em relação à maioria dos placebos.

grafico_placebos <- modelo_sintetico %>%
  plot_placebos() +
  labs(
    title = "Inferência por Placebo: Brasil vs. Demais Países do Pool",
    subtitle = "Gaps com RMSPE pré-tratamento muito maior que o do Brasil foram removidos automaticamente"
  ) +
  theme_minimal()

print(grafico_placebos)

significancia <- modelo_sintetico %>%
  grab_significance()

cat("\n--- Significância (razão RMSPE pós/pré e p-valor empírico) ---\n")
print(significancia)

# ---------------------------------------------------------------------------
# 8. Robustez: leave-one-out no pool de doadores
# ---------------------------------------------------------------------------
# Reestima o modelo removendo, um de cada vez, cada doador com peso > 0,
# para checar se o resultado depende excessivamente de um único país.

doadores_com_peso <- pesos_doadores$País

resultados_loo <- map_dfr(doadores_com_peso, function(pais_excluido) {

  painel_loo <- painel_preparado %>%
    filter(pais != pais_excluido)

  modelo_loo <- painel_loo %>%
    synthetic_control(
      outcome = value_norm,
      unit = pais,
      time = mes_id,
      i_unit = "Brasil",
      i_time = 156,
      generate_placebos = FALSE
    ) %>%
    generate_predictor(
      time_window = 1:80,
      media_boom_pre_08 = mean(value_norm, na.rm = TRUE)
    ) %>%
    generate_predictor(
      time_window = 81:92,
      media_choque_08 = mean(value_norm, na.rm = TRUE)
    ) %>%
    generate_predictor(
      time_window = 93:156,
      media_recuperacao = mean(value_norm, na.rm = TRUE)
    ) %>%
    generate_weights(optimization_window = 1:156) %>%
    generate_control()

  modelo_loo %>%
    grab_synthetic_control() %>%
    filter(mes_id > 156) %>%
    summarise(
      Perda_Acumulada_Pontos = sum(real_y - synth_y)
    ) %>%
    mutate(Doador_Excluido = pais_excluido)
})

cat("\n--- Robustez Leave-One-Out (exclui cada doador com peso, um de cada vez) ---\n")
print(resultados_loo %>% select(Doador_Excluido, Perda_Acumulada_Pontos))