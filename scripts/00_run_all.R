# 00_run_all.R
# Runs the whole analysis, from the raw files to the numbers of the article.
#
# How to use: open R with the working directory set to the project root
# (the folder that contains "scripts/"), then run:
#   source("scripts/00_run_all.R")
#
# Steps:
#   01 read the two raw files and save clean copies in data/processed/
#   02 build the annual series and the table behind Figure 1
#   03 check every number of the article against the results
# Outputs: outputs/ (tables and checks). Log: outputs/run_log.txt.
# Software versions: outputs/sessionInfo.txt.
# No step has a random component.

rm(list = ls())

steps <- c("01_read_data.R", "02_build_series.R", "03_check_numbers.R")
missing_files <- steps[!file.exists(file.path("scripts", steps))]
if (length(missing_files)) stop("Missing in scripts/: ", paste(missing_files, collapse = ", "))
if (!dir.exists("outputs")) dir.create("outputs")

sink("outputs/run_log.txt", split = TRUE)
tryCatch({
  for (f in steps) {
    cat("\n#### ", f, " (", format(Sys.time(), "%H:%M:%S"), ")\n", sep = "")
    source(file.path("scripts", f))
  }
  cat("\nAll steps ran.\n")
}, finally = sink())

writeLines(capture.output(sessionInfo()), "outputs/sessionInfo.txt")
