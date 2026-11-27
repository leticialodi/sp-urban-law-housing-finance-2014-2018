# 03_check_numbers.R
# Compares every number written in the article with the value computed here.
# The article value is typed in the column "article"; the computed value is
# read from outputs/. A number matches when it agrees after rounding to the
# precision used in the text.

library(dplyr)
library(readr)

s <- read_csv("outputs/series_2014_2018.csv", show_col_types = FALSE)
chg_tbl <- read_csv("outputs/changes_first_last_year.csv", show_col_types = FALSE)
at <- function(var, yr) s[[var]][s$year == yr]
ch <- function(ind) chg_tbl$change_pct[chg_tbl$indicator == ind]
ra <- function(ind) chg_tbl$ratio[chg_tbl$indicator == ind]

checks <- tribble(
  ~item,                                      ~article,  ~computed,                                   ~digits,
  # Federal series (FGTS)
  "FGTS Brazil 2014",                          445526,    at("fgts_brazil", 2014),                     0,
  "FGTS Brazil 2015",                          457532,    at("fgts_brazil", 2015),                     0,
  "FGTS Brazil 2016",                          426052,    at("fgts_brazil", 2016),                     0,
  "FGTS Brazil 2017",                          441873,    at("fgts_brazil", 2017),                     0,
  "FGTS Brazil 2018",                          442831,    at("fgts_brazil", 2018),                     0,
  "FGTS Brazil change (%)",                    -0.6,      ch("FGTS Brazil"),                           1,
  "FGTS São Paulo 2014",                       7697,      at("fgts_sp", 2014),                         0,
  "FGTS São Paulo 2015",                       10124,     at("fgts_sp", 2015),                         0,
  "FGTS São Paulo 2016",                       13284,     at("fgts_sp", 2016),                         0,
  "FGTS São Paulo 2017",                       18273,     at("fgts_sp", 2017),                         0,
  "FGTS São Paulo 2018",                       19731,     at("fgts_sp", 2018),                         0,
  "FGTS São Paulo change (%)",                 156,       ch("FGTS São Paulo city"),                   0,
  "São Paulo share 2014 (%)",                  1.7,       at("sp_share_pct", 2014),                    1,
  "São Paulo share 2018 (%)",                  4.5,       at("sp_share_pct", 2018),                    1,
  "Brazil without São Paulo 2014",             437829,    at("fgts_brazil_without_sp", 2014),          0,
  "Brazil without São Paulo 2018",             423100,    at("fgts_brazil_without_sp", 2018),          0,
  "Brazil without São Paulo change (%)",       -3.4,      ch("FGTS Brazil without São Paulo city"),    1,
  # Municipal series (SISACOE)
  "HIS 2014",                                  11217,     at("units_his", 2014),                       0,
  "HIS 2015",                                  11423,     at("units_his", 2015),                       0,
  "HIS 2016",                                  14488,     at("units_his", 2016),                       0,
  "HIS 2017",                                  21785,     at("units_his", 2017),                       0,
  "HIS 2018",                                  41827,     at("units_his", 2018),                       0,
  "HIS ratio 2018/2014 (times)",               3.7,       ra("HIS units"),                             1,
  "HMP 2014",                                  8536,      at("units_hmp", 2014),                       0,
  "HMP 2015",                                  5481,      at("units_hmp", 2015),                       0,
  "HMP 2016",                                  8157,      at("units_hmp", 2016),                       0,
  "HMP 2017",                                  12605,     at("units_hmp", 2017),                       0,
  "HMP 2018",                                  14373,     at("units_hmp", 2018),                       0,
  "HIS + HMP 2014",                            19753,     at("units_his_hmp", 2014),                   0,
  "HIS + HMP 2018",                            56200,     at("units_his_hmp", 2018),                   0,
  "HIS + HMP change (%)",                      185,       ch("HIS + HMP units"),                       0,
  "Permits 2014",                              1025,      at("permits", 2014),                         0,
  "Permits 2018",                              682,       at("permits", 2018),                         0,
  "Permits change (%)",                        -33,       ch("Permits"),                               0,
  "Residential units 2014",                    59561,     at("units_total", 2014),                     0,
  "Residential units 2018",                    72616,     at("units_total", 2018),                     0,
  "Residential units change (%)",              22,        ch("Residential units"),                     0
) %>%
  mutate(match = round(computed, digits) == round(article, digits))

print(as.data.frame(checks), row.names = FALSE)
write_csv(checks, "outputs/check_numbers.csv")

n_ok <- sum(checks$match); n <- nrow(checks)
cat(sprintf("\nNUMBERS OF THE ARTICLE: %d of %d match\n", n_ok, n))
stopifnot(n_ok == n)
