# 02_build_series.R
# Builds the annual series used in the article (2014 to 2018).
#   - SISACOE: building permits, residential units, HIS units, HMP units,
#     by year of issue of the permit. All permits in the file are summed.
#   - FGTS: units financed in the city of São Paulo (IBGE code 3550308,
#     6 digits in the file: 355030) and in Brazil, by year of contract.

library(dplyr)
library(readr)

sisacoe <- readRDS("data/processed/sisacoe.rds")
fgts    <- readRDS("data/processed/fgts.rds")

years <- 2014:2018
SP_IBGE <- "355030"   # São Paulo (capital), 6-digit IBGE code as in the file

# ---- Municipal series ----
muni <- sisacoe %>%
  filter(year_issue %in% years) %>%
  group_by(year = year_issue) %>%
  summarise(permits     = n(),
            units_total = sum(units_total, na.rm = TRUE),
            units_his   = sum(units_his,   na.rm = TRUE),
            units_hmp   = sum(units_hmp,   na.rm = TRUE),
            .groups = "drop") %>%
  mutate(units_his_hmp = units_his + units_hmp)

# ---- Federal series ----
fed <- fgts %>%
  filter(year %in% years) %>%
  group_by(year) %>%
  summarise(fgts_brazil = sum(units),
            fgts_sp     = sum(units[ibge_code == SP_IBGE]),
            .groups = "drop") %>%
  mutate(fgts_brazil_without_sp = fgts_brazil - fgts_sp,
         sp_share_pct = 100 * fgts_sp / fgts_brazil)

stopifnot(all(fed$fgts_sp > 0))   # the São Paulo code must be found in every year

series <- muni %>% left_join(fed, by = "year")

# ---- Changes between the first and the last year ----
chg <- function(x) 100 * (x[length(x)] / x[1] - 1)
changes <- tibble(
  indicator = c("Permits", "Residential units", "HIS units", "HMP units",
                "HIS + HMP units", "FGTS São Paulo city", "FGTS Brazil",
                "FGTS Brazil without São Paulo city"),
  first_year = c(series$permits[1], series$units_total[1], series$units_his[1],
                 series$units_hmp[1], series$units_his_hmp[1], series$fgts_sp[1],
                 series$fgts_brazil[1], series$fgts_brazil_without_sp[1]),
  last_year  = c(series$permits[5], series$units_total[5], series$units_his[5],
                 series$units_hmp[5], series$units_his_hmp[5], series$fgts_sp[5],
                 series$fgts_brazil[5], series$fgts_brazil_without_sp[5])
) %>%
  mutate(change_pct = 100 * (last_year / first_year - 1),
         ratio = last_year / first_year)

# ---- Table behind Figure 1 (long format, as in the figure table) ----
fig1 <- series %>%
  transmute(year,
            `Municipal: HIS licensed (SISACOE)` = units_his,
            `Municipal: HMP licensed (SISACOE)` = units_hmp,
            `Federal: São Paulo city (FGTS)`     = fgts_sp,
            `Federal: Brazil, total (FGTS)`      = fgts_brazil)

if (!dir.exists("outputs")) dir.create("outputs")
write_csv(series,  "outputs/series_2014_2018.csv")
write_csv(changes, "outputs/changes_first_last_year.csv")
write_csv(fig1,    "outputs/figure1_table.csv")

print(as.data.frame(series), row.names = FALSE)
print(as.data.frame(changes), row.names = FALSE)
