# ==============================================================================
# PROJETO DE INICIAÇÃO CIENTÍFICA — IME-USP
# Produção Industrial no Brasil: Análise Exploratória, STL e Controle Sintético
# Pesquisador: João Vitor Vasconcelos Lima | Orientação: Profª. Dra. Airlane Alencar
# ==============================================================================

# ---- 0. Configuração do Ambiente e Pacotes ----
set.seed(23)

suppressPackageStartupMessages({
  library(tidyverse)
  library(lubridate)
  library(fredr)
  library(tidysynth)
  library(dotenv)
  library(strucchange)
})

# Resolução dinâmica do caminho da pasta dados/
caminho_dados <- if (dir.exists("dados")) "dados" else if (dir.exists("../dados")) "../dados" else "."
arquivo_pim   <- file.path(caminho_dados, "ipeadataPI.csv")
arquivo_env   <- file.path(caminho_dados, ".env")

# Carrega chave FRED se existir
if (file.exists(arquivo_env)) {
  dotenv::load_dot_env(file = arquivo_env)
}
if (Sys.getenv("FRED_API_KEY") != "") {
  fredr_set_key(Sys.getenv("FRED_API_KEY"))
}


# ==============================================================================
# PARTE 1: Análise Exploratória e Decomposição STL (PIM-PF / IPEADATA)
# ==============================================================================

# ---- 1.1 Carga e Conversão da Série Temporal ----
dados_pim <- read.csv(arquivo_pim, fileEncoding = "Latin1")
y <- dados_pim[, 2]
yts <- ts(y, frequency = 12, start = c(2002, 1))

# Gráfico da série com marcação dos choques econômicos candidatos
ts.plot(yts, xlab = "Ano", ylab = "Produção Física (PIM-PF)", 
        main = "Produção Industrial Brasileira (2002–Presente)")
abline(v = 2008 + 11/12, col = "red", lty = 2, lwd = 2)   # Dez/2008: Subprime
abline(v = 2014 +  3/12, col = "blue", lty = 2, lwd = 2)  # Abr/2014: Recessão CODACE
abline(v = 2020 +  2/12, col = "green", lty = 2, lwd = 2) # Mar/2020: Pandemia COVID-19
legend("topleft", 
       legend = c("Dez/2008 (Subprime)", "Abr/2014 (Recessão CODACE)", "Mar/2020 (COVID-19)"),
       col = c("red", "blue", "green"), lty = 2, lwd = 2, bty = "n", cex = 0.8)

# ---- 1.2 Decomposição Não-Paramétrica STL (LOESS) ----
# Sazonalidade fixa e periódica
stl_periodico <- stl(yts, s.window = "periodic")
plot(stl_periodico, main = "Decomposição STL (Sazonalidade Periódica)")

# Sazonalidade suave e janela t adaptativa
stl_suave <- stl(yts, s.window = 7, t.window = 50, t.jump = 1)
plot(stl_suave, main = "Decomposição STL (Janela Móvel: s.window=7, t.window=50)")


# ---- 1.3 Comparação de Modelos Determinísticos de Tendência ----
t <- 1:length(y)
t2 <- t^2
ln_t <- log(t)
ln_y <- log(y)

# Ajuste de modelos preliminares
mod_lin  <- lm(y ~ t)
mod_pol2 <- lm(y ~ t + t2)
mod_log  <- lm(y ~ ln_t)
mod_pot  <- lm(ln_y ~ ln_t)
mod_exp  <- lm(ln_y ~ t)

predicoes <- list(
  Linear      = predict(mod_lin),
  Polinomial2 = predict(mod_pol2),
  Logaritmica = exp(predict(mod_log)),
  Potencia    = exp(predict(mod_pot)),
  Exponencial = exp(predict(mod_exp))
)

# Métricas de acurácia
calc_metricas <- function(real, previsto) {
  erro <- real - previsto
  c(
    EAM  = mean(abs(erro)),
    EQM  = mean(erro^2),
    EPAM = mean(abs(erro / real)) * 100
  )
}

tabela_tendencias <- sapply(predicoes, function(p) calc_metricas(y, p))
cat("\n=== Medidas de Acurácia dos Modelos de Tendência ===\n")
print(round(t(tabela_tendencias), 3))

# Comparação gráfica das tendências ajustadas
plot(t, y, type = "l", col = "black", lwd = 1.8,
     ylab = "Produção Industrial", xlab = "Meses (t)", 
     main = "Série Observada vs. Ajustes de Tendência Determinística")
lines(t, predicoes$Linear, col = "blue", lty = 2, lwd = 1.5)
lines(t, predicoes$Polinomial2, col = "red", lty = 2, lwd = 1.5)
lines(t, predicoes$Logaritmica, col = "darkgreen", lty = 2, lwd = 1.5)
lines(t, predicoes$Potencia, col = "purple", lty = 2, lwd = 1.5)
lines(t, predicoes$Exponencial, col = "orange", lty = 2, lwd = 1.5)
legend("bottomright", 
       legend = c("Série", "Linear", "Polinomial 2º", "Logarítmica", "Potência", "Exponencial"),
       col = c("black", "blue", "red", "darkgreen", "purple", "orange"), 
       lty = c(1, 2, 2, 2, 2, 2), lwd = 1.5, cex = 0.75, bty = "n")


# ==============================================================================
# PARTE 2: Avaliação Causal da Crise de 2014 via Controle Sintético
# ==============================================================================

# Executa apenas se houver chave FRED configurada
if (Sys.getenv("FRED_API_KEY") != "") {
  
  # ---- 2.1 Parâmetros Temporais e Amostrais ----
  data_ini         <- as.Date("2002-01-01")
  data_fim         <- as.Date("2019-12-01")
  data_intervencao <- as.Date("2014-04-01") # Início 2º Tri/2014 (CODACE/FGV)
  
  id_mes <- function(d) {
    d <- as.Date(d)
    (year(d) - year(data_ini)) * 12 + month(d) - month(data_ini) + 1
  }
  
  t_tratamento <- id_mes(data_intervencao) # Abr/2014 = 148
  t_pre        <- t_tratamento - 1         # Mar/2014 = 147
  
  # ---- 2.2 Donor Pool e Extração FRED/OCDE ----
  paises_ids <- c(
    "Brasil"        = "BRAPRINTO01GPSAM",
    # América Latina e emergentes de recursos
    "Chile"         = "CHLPRINTO01GPSAM",
    "Mexico"        = "MEXPRINTO01GPSAM",
    "Africa_do_Sul" = "ZAFPRMNTO01GPSAM",
    # Emergentes industriais (Ásia e Leste Europeu)
    "India"         = "INDPRINTO01GPSAM",
    "Coreia_do_Sul" = "KORPRINTO01GPSAM",
    "Turquia"       = "TURPRINTO01GPSAM",
    "Polonia"       = "POLPRINTO01GPSAM",
    "Hungria"       = "HUNPRINTO01GPSAM",
    "Rep_Tcheca"    = "CZEPRINTO01GPSAM",
    # Economias desenvolvidas (sem crise soberana aguda em 2011-13)
    "EUA"           = "USAPRINTO01GPSAM",
    "Alemanha"      = "DEUPRINTO01GPSAM",
    "Austria"       = "AUTPRINTO01GPSAM",
    "Belgica"       = "BELPRINTO01GPSAM",
    "Franca"        = "FRAPRINTO01GPSAM",
    "Reino_Unido"   = "GBRPRINTO01GPSAM",
    "Finlandia"     = "FINPRMNTO01GPSAM",
    "Japao"         = "JPNPRINTO01GPSAM"
  )
  
  cat("\nBaixando séries da OCDE/FRED...\n")
  painel_bruto <- map_dfr(
    paises_ids,
    ~ fredr(series_id = .x, observation_start = data_ini, observation_end = data_fim),
    .id = "pais"
  ) %>% filter(!is.na(value))
  
  # Reconstrução do índice e normalização pré-tratamento (Abadie, 2021)
  datas_seq <- seq(data_ini, data_fim, by = "month")
  cobertura <- painel_bruto %>% 
    group_by(pais) %>% 
    summarise(n_obs = n_distinct(date), .groups = "drop")
  
  paises_gap <- cobertura %>% filter(n_obs < length(datas_seq)) %>% pull(pais)
  
  painel_preparado <- painel_bruto %>%
    filter(!pais %in% paises_gap) %>%
    arrange(pais, date) %>%
    group_by(pais) %>%
    mutate(
      mes_id       = id_mes(date),
      indice_bruto = 100 * cumprod(1 + value / 100),
      base_pre     = mean(indice_bruto[mes_id <= t_pre], na.rm = TRUE),
      value_norm   = 100 * indice_bruto / base_pre
    ) %>%
    ungroup() %>%
    drop_na(value_norm)
  
  # ---- 2.3 Estimação do Modelo Principal (tidysynth) ----
  j_2002_2004 <- id_mes("2002-01-01"):id_mes("2004-12-01")
  j_2005_2007 <- id_mes("2005-01-01"):id_mes("2007-12-01")
  j_2008_2009 <- id_mes("2008-01-01"):id_mes("2009-12-01")
  j_2010_2011 <- id_mes("2010-01-01"):id_mes("2011-12-01")
  j_2012      <- id_mes("2012-01-01"):id_mes("2012-12-01")
  j_2013_14T1 <- id_mes("2013-01-01"):t_pre
  
  cat("Otimizando pesos do Controle Sintético (W* e V*)...\n")
  modelo_sintetico <- painel_preparado %>%
    synthetic_control(
      outcome           = value_norm,
      unit              = pais,
      time              = mes_id,
      i_unit            = "Brasil",
      i_time            = t_tratamento,
      generate_placebos = TRUE
    ) %>%
    generate_predictor(time_window = j_2002_2004, media_2002_2004 = mean(value_norm, na.rm = TRUE)) %>%
    generate_predictor(time_window = j_2005_2007, media_2005_2007 = mean(value_norm, na.rm = TRUE)) %>%
    generate_predictor(time_window = j_2008_2009, media_2008_2009 = mean(value_norm, na.rm = TRUE)) %>%
    generate_predictor(time_window = j_2010_2011, media_2010_2011 = mean(value_norm, na.rm = TRUE)) %>%
    generate_predictor(time_window = j_2012,      media_2012      = mean(value_norm, na.rm = TRUE)) %>%
    generate_predictor(time_window = j_2013_14T1, media_2013_14T1 = mean(value_norm, na.rm = TRUE)) %>%
    generate_weights(optimization_window = 1:t_pre, margin_ipop = 0.01, sigf_ipop = 5, bound_ipop = 6) %>%
    generate_control()
  
  # ---- 2.4 Diagnósticos: Balanço, Pesos e Efeito Estimado ----
  cat("\n=== Balanço dos Preditores ===\n")
  print(modelo_sintetico %>% grab_balance_table())
  
  cat("\n=== Pesos Atribuídos aos Doadores (W*) ===\n")
  print(modelo_sintetico %>% grab_unit_weights() %>% filter(weight > 0.001) %>% arrange(desc(weight)))
  
  # Resumo do Efeito Médio e Perda Acumulada
  impacto_resumo <- modelo_sintetico %>%
    grab_synthetic_control() %>%
    filter(time_unit >= t_tratamento) %>%
    mutate(gap = real_y - synth_y, gap_pct = 100 * (real_y / synth_y - 1)) %>%
    summarise(
      Meses_Pos          = n(),
      Gap_Medio_Pontos   = mean(gap),
      Perda_Relativa_Pct = mean(gap_pct),
      Gap_Minimo_Vale    = min(gap),
      Perda_Acumulada    = sum(gap)
    )
  cat("\n=== Resumo do Efeito Causal Estimado (2014-2019) ===\n")
  print(round(impacto_resumo, 2))
  
  # Gráficos de Trajetória e Placebos
  print(modelo_sintetico %>% plot_trends() + labs(title = "Brasil Real vs. Brasil Sintético (Abr/2014)"))
  print(modelo_sintetico %>% plot_placebos() + labs(title = "Placebos no Espaço (Teste de Permutação)"))
  print(modelo_sintetico %>% plot_mspe_ratio() + labs(title = "Razão MSPE (Pós / Pré)"))
  
  # ---- 2.5 Placebo no Tempo (Backdating para Jan/2012) ----
  cat("\nEstimando Placebo no Tempo (Backdating: Jan/2012)...\n")
  t_pl_tempo <- id_mes("2012-01-01")
  t_pl_pre   <- t_pl_tempo - 1
  
  modelo_pl_tempo <- painel_preparado %>%
    synthetic_control(
      outcome = value_norm, unit = pais, time = mes_id,
      i_unit = "Brasil", i_time = t_pl_tempo, generate_placebos = FALSE
    ) %>%
    generate_predictor(time_window = j_2002_2004, media_2002_2004 = mean(value_norm, na.rm = TRUE)) %>%
    generate_predictor(time_window = j_2005_2007, media_2005_2007 = mean(value_norm, na.rm = TRUE)) %>%
    generate_predictor(time_window = j_2008_2009, media_2008_2009 = mean(value_norm, na.rm = TRUE)) %>%
    generate_predictor(time_window = id_mes("2010-01-01"):t_pl_pre, media_2010_2011 = mean(value_norm, na.rm = TRUE)) %>%
    generate_weights(optimization_window = 1:t_pl_pre) %>%
    generate_control()
  
  g_pl_tempo <- modelo_pl_tempo %>%
    grab_synthetic_control() %>%
    mutate(data = data_ini %m+% months(time_unit - 1)) %>%
    pivot_longer(cols = c(real_y, synth_y), names_to = "serie", values_to = "valor") %>%
    ggplot(aes(x = data, y = valor, color = serie, linetype = serie)) +
    geom_line(linewidth = 0.9) +
    geom_vline(xintercept = as.Date("2012-01-01"), linetype = "dotted", color = "darkgreen") +
    geom_vline(xintercept = data_intervencao, linetype = "dashed", color = "black") +
    scale_color_manual(values = c("real_y" = "red3", "synth_y" = "steelblue"),
                       labels = c("Brasil Real", "Sintético (Treinado até 2011)")) +
    labs(title = "Placebo no Tempo: Intervenção Falsa em Jan/2012",
         subtitle = "Ausência de descolamento pré-2014 valida que o choque de 2014 é genuíno",
         x = "Ano", y = "Índice (base pré = 100)") +
    theme_minimal()
  print(g_pl_tempo)
  
} else {
  warning("Chave FRED_API_KEY não localizada em dados/.env. A Parte 2 (Controle Sintético) foi ignorada.")
}

cat("\nAnálise concluída com sucesso.\n")