# ============================================================
# End-to-end rebuild of the diuretic replication cohort and results
# from the local PostgreSQL database `mimiciv_v3`.
#
# Usage (from FB_DW_v31):
#   Rscript 00_run_all_from_raw.R
#
# Order:
#   05_diuretic_cohort_v31.R   raw extras -> diuretic_v31_cohort.csv (N=11,424)
#   07_diuretic_uf_v31.R       add CRRT ultrafiltration -> diuretic_v31_cohort_uf.csv
#   11_time_split_v31.R        add 0-24h/24-48h windows -> diuretic_v31_time_split.csv
#   06_diuretic_models_v31.R   main models + PSM
#   13_iptw_reri_evalue.R      IPTW/DR, RERI, E-value
#   14_make_tables.R           Table 2 and Table 3 CSVs
#   32_make_table1_JCM.R       Table 1
#   45_updated_results_after_fix.R  final sensitivity summary
#   46_extra_after_fix.R       interaction CI/LR, no-UF, FB>5%
#
# Note: 42_fix_vaso_flags.R and 51_filter_raw_los.R are superseded:
# exact-time vaso flags and the raw icustays.los >= 2 filter are now
# applied directly in 05_diuretic_cohort_v31.R.
# ============================================================

DIR <- "F:/openclaw_workspace/FB_DW_v31"
steps <- c(
  "05_diuretic_cohort_v31.R",
  "07_diuretic_uf_v31.R",
  "11_time_split_v31.R",
  "06_diuretic_models_v31.R",
  "13_iptw_reri_evalue.R",
  "14_make_tables.R",
  "32_make_table1_JCM.R",
  "45_updated_results_after_fix.R",
  "46_extra_after_fix.R"
)
rscript <- file.path(R.home("bin"), "Rscript")
setwd(DIR)
log <- file.path(DIR, "run_all_from_raw_log.txt")
writeLines(c(
  paste0("run started: ", format(Sys.time(), "%Y-%m-%d %H:%M:%S")),
  paste0("R: ", R.version.string),
  paste0("wd: ", DIR)
), log)

for (s in steps) {
  cat("\n================ ", s, " ================\n", sep = "")
  out <- system2(rscript, s, stdout = TRUE, stderr = TRUE)
  status <- attr(out, "status")
  if (is.null(status)) status <- 0L
  cat(c(paste0("==== ", s, " (exit=", status, ") ===="), out),
      file = log, append = TRUE, sep = "\n")
  if (status != 0L) stop("Step failed: ", s, " (exit ", status, ")")
}
cat(c("", "run finished OK", capture.output(sessionInfo())),
    file = log, append = TRUE, sep = "\n")
cat("\nAll steps completed. Log:", log, "\n")
