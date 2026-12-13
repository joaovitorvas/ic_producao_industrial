# Ativa o ambiente renv da raiz do projeto sem alterar o diretório de trabalho de relatorio/
local({
  owd <- setwd("..")
  on.exit(setwd(owd), add = TRUE)
  if (file.exists("renv/activate.R")) {
    source("renv/activate.R")
  }
})
