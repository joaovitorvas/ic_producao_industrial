library(fredr)
library(tidyverse)
library(lubridate)
library(tidysynth)
library(dotenv)

load_dot_env(file = ".env")

fredr_set_key(Sys.getenv("FRED_API_KEY"))

paises_ids <- c(
  "Brasil"        = "BRAPROINDMISMEI",
  "India"         = "INDPROINDMISMEI",
  "Africa_do_Sul" = "ZAFPROMANMISMEI",
  "Chile"         = "CHLPROINDMISMEI",
  "Colombia"      = "COLPRINTO01IXOBSAM",
  "Polonia"       = "POLPROINDMISMEI",
  "Turquia"       = "TURPROINDMISMEI",
  "Indonesia"     = "IDNPROMANMISMEI",
  "Russia"        = "RUSPROINDMISMEI",
  "Coreia_do_Sul" = "KORPROINDMISMEI",
  "Hungria"       = "HUNPROINDMISMEI",
  "Rep_Tcheca"    = "CZEPROINDMISMEI",
  "Grecia"        = "GRCPROINDMISMEI",
  "Finlandia"     = "FINPROINDMISMEI"
)

painel_bruto <- map_dfr(
  paises_ids,
  ~ fredr(series_id = .x, observation_start = as.Date("2002-01-01")),
  .id = "pais"
)

datas_esperadas <- seq(as.Date("2002-01-01"), as.Date("2019-12-01"), by = "month")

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

checagem_mes_id <- painel_preparado %>%
  filter(date == as.Date("2014-12-01")) %>%
  distinct(pais, mes_id)

if (any(checagem_mes_id$mes_id != 156)) {
  stop("mes_id de dez/2014 não é 156 para todos os países. Corrija o alinhamento.")
}

# ---------------------------------------------------------------------------
# Gráfico descritivo
# ---------------------------------------------------------------------------
ggplot(painel_preparado, aes(x = date, y = value_norm, color = pais)) +
  geom_line(alpha = 0.7, linewidth = 0.8) +
  geom_vline(xintercept = as.Date("2014-12-01"), linetype = "dashed", color = "black") +
  geom_hline(yintercept = 100, linetype = "dotted", color = "gray50") +
  labs(
    title = "Trajetória da Produção Industrial (Países Emergentes)",
    subtitle = "Índice normalizado: Dezembro de 2014 = 100",
    x = "Ano", y = "Índice (Dez/2014 = 100)", color = "País"
  ) +
  theme_minimal()

# ---------------------------------------------------------------------------
# Controle sintético
# ---------------------------------------------------------------------------
modelo_sintetico <- painel_preparado %>%
  synthetic_control(
    outcome = value_norm,
    unit = pais,
    time = mes_id,
    i_unit = "Brasil",
    i_time = 156,
    generate_placebos = TRUE
  ) %>%
  generate_predictor(time_window = 1:80,   media_boom_pre_08 = mean(value_norm, na.rm = TRUE)) %>%
  generate_predictor(time_window = 81:92,  media_choque_08   = mean(value_norm, na.rm = TRUE)) %>%
  generate_predictor(time_window = 93:156, media_recuperacao = mean(value_norm, na.rm = TRUE)) %>%
  generate_weights(optimization_window = 1:156) %>%
  generate_control()

grafico_trajetoria <- modelo_sintetico %>%
  plot_trends() +
  labs(
    title = "Produção Industrial: Brasil Real vs. Brasil Sintético",
    subtitle = "Intervenção estrutural em Dezembro de 2014",
    x = "Meses desde Jan/2002", y = "Índice (Dez 2014 = 100)"
  ) +
  theme_minimal()

print(grafico_trajetoria)

# ---------------------------------------------------------------------------
# Pesos do Brasil sintético
# CORREÇÃO: grab_synthetic_control() devolve a trajetória (real_y/synth_y),
# não os pesos. Quem tem a coluna `weight` é grab_unit_weights().
# ---------------------------------------------------------------------------

pesos_doadores <- modelo_sintetico %>%
  grab_unit_weights() %>%
  arrange(desc(weight)) %>%
  filter(weight > 0.001) %>%
  select(País = unit, Peso = weight) %>%
  mutate(Peso = round(Peso, 4))

cat("\n--- Pesos do Brasil Sintético ---\n")
print(pesos_doadores)

# ---------------------------------------------------------------------------
# Efeito estimado
# ---------------------------------------------------------------------------

tabela_impacto <- modelo_sintetico %>%
  grab_synthetic_control() %>%
  filter(time_unit > 156) %>%
  summarise(
    Meses_Avaliados = n(),
    Perda_Media_Mensal_Pontos = mean(real_y - synth_y),
    Perda_Acumulada_Pontos = sum(real_y - synth_y)
  )

cat("\n--- Estimativa do Efeito (bruto) na Indústria (2015-2019) ---\n")
print(tabela_impacto)
