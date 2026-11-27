# 01_read_data.R
# Reads the two raw files and saves clean copies in data/processed/.
#
# Raw files (not redistributed; see README, section "Data sources"):
#   data/raw/msp_empreendimentos_sisacoe_1.xlsx
#   data/raw/mcmv_financ_sintetico_20260724_v2.csv

library(readxl)
library(readr)
library(dplyr)

f_sisacoe <- "data/raw/msp_empreendimentos_sisacoe_1.xlsx"
f_fgts    <- "data/raw/mcmv_financ_sintetico_20260724_v2.csv"
stopifnot(file.exists(f_sisacoe), file.exists(f_fgts))

if (!dir.exists("data/processed")) dir.create("data/processed", recursive = TRUE)

# ---- SISACOE: licensed developments (São Paulo City Hall) ----
# All columns are read as text. Numbers are written with a decimal comma and a
# thousands point, so they are converted with parse_number().
sis_raw <- read_excel(f_sisacoe, col_types = "text")
sis_raw <- sis_raw[, !is.na(names(sis_raw)) & !grepl("^\\.\\.\\.", names(sis_raw))]

num <- function(x) parse_number(x, locale = locale(decimal_mark = ",", grouping_mark = "."))

sisacoe <- sis_raw %>%
  transmute(
    id,
    alvara_tipo,
    year_issue   = as.integer(alvara_ano_emissao),
    units_total  = num(unidades_residenciais),
    units_his    = num(unidades_his),
    units_hmp    = num(unidades_hmp)
  )

cat("SISACOE rows:", nrow(sisacoe), "\n")
cat("Years of issue:", paste(range(sisacoe$year_issue, na.rm = TRUE), collapse = " to "), "\n")
saveRDS(sisacoe, "data/processed/sisacoe.rds")

# ---- MCMV Financed (FGTS), synthetic data (Ministry of Cities) ----
fgts <- read_delim(f_fgts, delim = ";", col_types = cols(.default = "c"),
                   locale = locale(encoding = "UTF-8")) %>%
  transmute(
    ibge_code   = cod_ibge,
    municipality = txt_municipio,
    year        = as.integer(num_ano),
    units       = as.numeric(qtd_uh_financiadas)
  )

cat("FGTS rows:", nrow(fgts), "\n")
cat("Years in the file:", paste(range(fgts$year, na.rm = TRUE), collapse = " to "), "\n")
stopifnot(!anyNA(fgts$units))
saveRDS(fgts, "data/processed/fgts.rds")
