set.seed(23)

suppressPackageStartupMessages({
  library(fredr)
  library(tidyverse)
  library(lubridate)
  library(tidysynth)
  library(dotenv)
})

caminho_dados <- if (dir.exists("dados")) "dados" else if (dir.exists("../dados")) "../dados" else "."
arquivo_env   <- file.path(caminho_dados, ".env")

if (file.exists(arquivo_env)) {
  dotenv::load_dot_env(file = arquivo_env)
}

chave_fred <- Sys.getenv("FRED_API_KEY")
if (chave_fred == "") {
  stop("FRED_API_KEY não encontrada! Verifique o arquivo dados/.env")
}
fredr_set_key(chave_fred)


data_ini         <- as.Date("2002-01-01")
data_fim         <- as.Date("2019-12-01")
data_intervencao <- as.Date("2014-04-01") 
id_mes <- function(d) {
  d <- as.Date(d)
  (year(d) - year(data_ini)) * 12 + month(d) - month(data_ini) + 1
}

t_tratamento <- id_mes(data_intervencao)
t_pre        <- t_tratamento - 1         


paises_ids <- c(
  "Brasil"        = "BRAPRINTO01GPSAM", # Unidade tratada (Indústria Geral, dessazonalizada)
  
  # América Latina e emergentes de recursos naturais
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
  
  # Países avançados (sem crise bancária/soberana aguda em 2011-13)
  "EUA"           = "USAPRINTO01GPSAM",
  "Alemanha"      = "DEUPRINTO01GPSAM",
  "Austria"       = "AUTPRINTO01GPSAM",
  "Belgica"       = "BELPRINTO01GPSAM",
  "Franca"        = "FRAPRINTO01GPSAM",
  "Reino_Unido"   = "GBRPRINTO01GPSAM",
  "Finlandia"     = "FINPRMNTO01GPSAM",
  "Japao"         = "JPNPRINTO01GPSAM"
)

cat("Baixando séries da OCDE via FRED API...\n")
painel_bruto <- map_dfr(
  paises_ids,
  ~ fredr(series_id = .x, observation_start = data_ini, observation_end = data_fim),
  .id = "pais"
) %>% filter(!is.na(value))

datas_esperadas <- seq(data_ini, data_fim, by = "month")
cobertura <- painel_bruto %>% 
  group_by(pais) %>% 
  summarise(n = n_distinct(date), .groups = "drop")

paises_gap <- cobertura %>% filter(n < length(datas_esperadas)) %>% pull(pais)
if (length(paises_gap) > 0) {
  cat("Países descartados por lacunas temporais:", paste(paises_gap, collapse = ", "), "\n")
}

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


g_painel <- ggplot(painel_preparado, aes(x = date, y = value_norm, group = pais)) +
  geom_line(data = filter(painel_preparado, pais != "Brasil"), 
            aes(color = "Donor Pool"), alpha = 0.4, linewidth = 0.6) +
  geom_line(data = filter(painel_preparado, pais == "Brasil"), 
            aes(color = "Brasil"), linewidth = 1.1) +
  geom_vline(xintercept = data_intervencao, linetype = "dashed", color = "black") +
  geom_hline(yintercept = 100, linetype = "dotted", color = "gray50") +
  scale_color_manual(values = c("Brasil" = "#b22222", "Donor Pool" = "steelblue")) +
  labs(title = "Produção Industrial: Brasil vs. Donor Pool Internacional",
       subtitle = "Índice normalizado: média pré-intervenção (Jan/2002–Mar/2014) = 100",
       x = "Ano", y = "Índice (Média Pré = 100)", color = NULL) +
  theme_minimal() +
  theme(legend.position = "top")

print(g_painel)


j_2002_2004 <- id_mes("2002-01-01"):id_mes("2004-12-01")
j_2005_2007 <- id_mes("2005-01-01"):id_mes("2007-12-01")
j_2008_2009 <- id_mes("2008-01-01"):id_mes("2009-12-01")
j_2010_2011 <- id_mes("2010-01-01"):id_mes("2011-12-01")
j_2012      <- id_mes("2012-01-01"):id_mes("2012-12-01")
j_2013_14T1 <- id_mes("2013-01-01"):t_pre

cat("Otimizando pesos W* e V* (com geração de placebos espaciais)...\n")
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
  generate_weights(
    optimization_window = 1:t_pre,
    margin_ipop = 0.01, sigf_ipop = 5, bound_ipop = 6
  ) %>%
  generate_control()


cat("\n=== Balanço dos Preditores Pré-Tratamento ===\n")
print(modelo_sintetico %>% grab_balance_table())

cat("\n=== Pesos dos Doadores (W*) ===\n")
pesos_w <- modelo_sintetico %>% 
  grab_unit_weights() %>% 
  filter(weight > 0.001) %>% 
  arrange(desc(weight))
print(pesos_w)

cat("\n=== Importância Relativa dos Preditores (Matriz V) ===\n")
print(modelo_sintetico %>% grab_predictor_weights() %>% arrange(desc(weight)))

g_trends <- modelo_sintetico %>%
  plot_trends() +
  labs(title = "Produção Industrial: Brasil Real vs. Brasil Sintético",
       subtitle = "Intervenção em Abr/2014 (Início da Recessão CODACE = mês 148)",
       x = "Meses desde Jan/2002", y = "Índice (Média Pré = 100)") +
  theme_minimal()
print(g_trends)


resumo_impacto <- modelo_sintetico %>%
  grab_synthetic_control() %>%
  filter(time_unit >= t_tratamento) %>%
  mutate(gap = real_y - synth_y, gap_pct = 100 * (real_y / synth_y - 1)) %>%
  summarise(
    Meses_Avaliados    = n(),
    Perda_Media_Pontos = round(mean(gap), 2),
    Perda_Media_Pct    = round(mean(gap_pct), 2),
    Perda_Maxima_Vale  = round(min(gap), 2),
    Perda_Acumulada    = round(sum(gap), 2)
  )

cat("\n=== Resumo do Efeito Causal Estimado (Abr/2014 – Dez/2019) ===\n")
print(resumo_impacto)


g_placebos <- modelo_sintetico %>%
  plot_placebos() +
  labs(title = "Placebos no Espaço: Gap (Real - Sintético) nos Doadores",
       x = "Meses desde Jan/2002", y = "Hiato") +
  theme_minimal()
print(g_placebos)

g_mspe <- modelo_sintetico %>%
  plot_mspe_ratio() +
  labs(title = "Razão MSPE (Pós-Intervenção / Pré-Intervenção)") +
  theme_minimal()
print(g_mspe)

cat("\n=== Teste Exato de Permutação (Ranking de Razão de MSPE) ===\n")
tabela_sig <- modelo_sintetico %>% grab_significance()
print(tabela_sig)


cat("\nRodando Placebo no Tempo (Jan/2012)...\n")
t_pl_tempo <- id_mes("2012-01-01")
t_pl_pre   <- t_pl_tempo - 1

mod_pl_tempo <- painel_preparado %>%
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

g_backdating <- mod_pl_tempo %>%
  grab_synthetic_control() %>%
  mutate(data = data_ini %m+% months(time_unit - 1)) %>%
  pivot_longer(cols = c(real_y, synth_y), names_to = "serie", values_to = "valor") %>%
  ggplot(aes(x = data, y = valor, color = serie, linetype = serie)) +
  geom_line(linewidth = 0.9) +
  geom_vline(xintercept = as.Date("2012-01-01"), linetype = "dotted", color = "darkgreen") +
  geom_vline(xintercept = data_intervencao, linetype = "dashed", color = "black") +
  scale_color_manual(values = c("real_y" = "red3", "synth_y" = "steelblue"),
                     labels = c("Brasil Real", "Brasil Sintético (Treinado até 2011)")) +
  labs(title = "Placebo no Tempo: Intervenção Falsa em Jan/2012",
       subtitle = "Sem descolamento entre 2012 e início de 2014, validando o choque de Abr/2014",
       x = "Ano", y = "Índice (Média Pré = 100)", color = NULL, linetype = NULL) +
  theme_minimal() +
  theme(legend.position = "top")

print(g_backdating)


cat("\nRodando Sensibilidade Leave-One-Out (exclusão iterativa de doadores)...\n")
doadores_ativos <- pesos_w %>% filter(weight > 0.01) %>% pull(unit)

res_loo <- map_dfr(doadores_ativos, function(pais_excluido) {
  painel_preparado %>%
    filter(pais != pais_excluido) %>%
    synthetic_control(
      outcome = value_norm, unit = pais, time = mes_id,
      i_unit = "Brasil", i_time = t_tratamento, generate_placebos = FALSE
    ) %>%
    generate_predictor(time_window = j_2002_2004, media_2002_2004 = mean(value_norm, na.rm = TRUE)) %>%
    generate_predictor(time_window = j_2005_2007, media_2005_2007 = mean(value_norm, na.rm = TRUE)) %>%
    generate_predictor(time_window = j_2008_2009, media_2008_2009 = mean(value_norm, na.rm = TRUE)) %>%
    generate_predictor(time_window = j_2010_2011, media_2010_2011 = mean(value_norm, na.rm = TRUE)) %>%
    generate_predictor(time_window = j_2012,      media_2012      = mean(value_norm, na.rm = TRUE)) %>%
    generate_predictor(time_window = j_2013_14T1, media_2013_14T1 = mean(value_norm, na.rm = TRUE)) %>%
    generate_weights(optimization_window = 1:t_pre) %>%
    generate_control() %>%
    grab_synthetic_control() %>%
    mutate(doador_removido = paste0("Sem ", pais_excluido))
})

cat("\n=== Estabilidade das Estimativas sob Leave-One-Out ===\n")
tabela_loo <- res_loo %>%
  group_by(Modelo = doador_removido) %>%
  summarise(
    RMSPE_Pre      = round(sqrt(mean((real_y[time_unit <= t_pre] - synth_y[time_unit <= t_pre])^2)), 2),
    Perda_Media    = round(mean(real_y[time_unit >= t_tratamento] - synth_y[time_unit >= t_tratamento]), 2),
    Perda_Acumulada = round(sum(real_y[time_unit >= t_tratamento] - synth_y[time_unit >= t_tratamento]), 2)
  )
print(tabela_loo)

cat("\nExecução de ambas as análises concluída com sucesso.\n")