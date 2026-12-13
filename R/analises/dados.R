library(ipeadatar)
library(dplyr)

# Baixa a série da PIM-PF (Geral) diretamente do IPEA
dados_ipea <- ipeadatar::ipeadata(code = "PIMPFN12_QIIGNN12")

# Cria a série temporal ts compatível com Morettin & Toloi
y <- dados_ipea$value
yts <- ts(y, start = c(2002, 1), frequency = 12)
plot(yts, main = "Série PIM-PF (Geral)", ylab = "Valor", xlab = "Ano", col = "#00ff00", lwd = 2)

# Verificando as últimas observações
tail(dados_ipea[, c("date", "value")])

