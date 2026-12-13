source("renv/activate.R")

# Configuração para que os gráficos abram diretamente dentro do VS Code via httpgd
if (interactive() && Sys.getenv("RSTUDIO") == "") {
  if (requireNamespace("httpgd", quietly = TRUE)) {
    options(device = function(...) {
      httpgd::hgd(...)
    })
  }
}
