# ---- 1. Configurações e Pacotes ----
set.seed(23)

suppressPackageStartupMessages({
  library(tidyverse)
  library(strucchange)
})

caminho_dados <- if (dir.exists("dados")) "dados" else if (dir.exists("../dados")) "../dados" else "."
arquivo_pim   <- file.path(caminho_dados, "ipeadataPI.csv")

stopifnot("Arquivo ipeadataPI.csv não encontrado!" = file.exists(arquivo_pim))


dados_pim <- read.csv(arquivo_pim, fileEncoding = "Latin1")
y <- dados_pim[, 2]
yts <- ts(y, frequency = 12, start = c(2002, 1))

plot(yts, xlab = "Ano", ylab = "Produção Física (PIM-PF / IBGE)", 
     lwd = 1.5, main = "Produção Industrial Brasileira (2002–Presente)")
abline(v = 2008 + 11/12, col = "red",   lty = 2, lwd = 2) # Dez/2008: Subprime
abline(v = 2014 +  3/12, col = "blue",  lty = 2, lwd = 2) # Abr/2014: Recessão CODACE
abline(v = 2020 +  2/12, col = "green", lty = 2, lwd = 2) # Mar/2020: Pandemia COVID-19

legend("topleft", 
       legend = c("Dez/2008 (Subprime)", "Abr/2014 (Recessão CODACE)", "Mar/2020 (COVID-19)"),
       col    = c("red", "blue", "green"), 
       lty = 2, lwd = 2, bty = "n", cex = 0.85)


stl_per <- stl(yts, s.window = "periodic")
plot(stl_per, main = "Decomposição STL — Sazonalidade Periódica Estrita")

stl_loess <- stl(yts, s.window = 7, t.window = 50, t.jump = 1)
plot(stl_loess, main = "Decomposição STL — LOESS Suave (s.window = 7, t.window = 50)")


t    <- 1:length(y)
t2   <- t^2
ln_t <- log(t)
ln_y <- log(y)

# Estimativas lineares e não-lineares
mod_lin  <- lm(y ~ t)
mod_pol2 <- lm(y ~ t + t2)
mod_log  <- lm(y ~ ln_t)
mod_pot  <- lm(ln_y ~ ln_t)
mod_exp  <- lm(ln_y ~ t)

pred_tendencias <- list(
  Linear      = predict(mod_lin),
  Polinomial2 = predict(mod_pol2),
  Logaritmica = exp(predict(mod_log)),
  Potencia    = exp(predict(mod_pot)),
  Exponencial = exp(predict(mod_exp))
)

# Métricas de acurácia: EAM, EQM e EPAM (MAPE)
calc_metricas <- function(real, previsto) {
  erro <- real - previsto
  c(
    EAM  = mean(abs(erro)),
    EQM  = mean(erro^2),
    EPAM = mean(abs(erro / real)) * 100
  )
}

tabela_metricas <- sapply(pred_tendencias, function(p) calc_metricas(y, p))
cat("\n=== Medidas de Acurácia dos Modelos de Tendência Determinística ===\n")
print(round(t(tabela_metricas), 3))

# Gráfico comparativo de ajuste
plot(t, y, type = "l", col = "black", lwd = 2, 
     ylab = "Produção Industrial", xlab = "Meses (t = 1 em Jan/2002)", 
     main = "Série Original vs. Tendências Determinísticas")
lines(t, pred_tendencias$Linear,      col = "blue",      lty = 2, lwd = 1.5)
lines(t, pred_tendencias$Polinomial2, col = "red",       lty = 2, lwd = 1.8)
lines(t, pred_tendencias$Logaritmica, col = "darkgreen", lty = 2, lwd = 1.5)
lines(t, pred_tendencias$Potencia,    col = "purple",    lty = 2, lwd = 1.5)
lines(t, pred_tendencias$Exponencial, col = "orange",    lty = 2, lwd = 1.5)

legend("bottomright", 
       legend = c("Série Real", "Linear", "Polinomial 2º Grau", "Logarítmica", "Potência", "Exponencial"),
       col    = c("black", "blue", "red", "darkgreen", "purple", "orange"), 
       lty    = c(1, 2, 2, 2, 2, 2), lwd = c(2, 1.5, 1.8, 1.5, 1.5, 1.5), 
       bty    = "n", cex = 0.8)


# Quebras 

quebras <- breakpoints(yts ~ 1)
cat("\n=== Quebras Estruturais Identificadas na Média ===\n")
print(summary(quebras))
print(breakdates(quebras))

plot(yts, main = "Detecção de Quebras Estruturais (strucchange)", ylab = "Produção Física")
lines(quebras, col = "red", lwd = 2)
