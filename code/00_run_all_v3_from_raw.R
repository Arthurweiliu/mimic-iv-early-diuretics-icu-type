# ============================================================
# Cold-start end-to-end reproducibility run (v3 deliverables)
# Runs the original pipeline and all revision analyses from the
# local PostgreSQL database `mimiciv_v3` and saves a full log.
#
# Usage (from FB_DW_v31):
#   Rscript 00_run_all_v3_from_raw.R
# ============================================================
DIR <- "F:/openclaw_workspace/FB_DW_v31"
setwd(DIR)
steps <- c(
  "05_diuretic_cohort_v31.R",
  "07_diuretic_uf_v31.R",
  "11_time_split_v31.R",
  "06_diuretic_models_v31.R",
  "13_iptw_reri_evalue.R",
  "14_make_tables.R",
  "32_make_table1_JCM.R",
  "45_updated_results_after_fix.R",
  "46_extra_after_fix.R",
  "60_extra_v2.R",
  "61_diuretic_exposure_variants.R",
  "62_revision_analyses_2026-12-18.R",
  "63_ext_diagnostics.R",
  "64_followup_analyses.R",
  "65_icu_adjust_sensitivity.R",
  "67_fig_spline.R",
  "68_icu_stratified.R",
  "68b_icu_heterogeneity.R",
  "69_fig3_icu.R"
)
rscript <- file.path(R.home("bin"), "Rscript")
log <- file.path(DIR, "run_all_v3_from_raw_log.txt")
writeLines(c(
  paste0("run started: ", format(Sys.time(), "%Y-%m-%d %H:%M:%S")),
  paste0("R: ", R.version.string),
  paste0("working dir: ", DIR)
), log)
overall <- 0L
for (s in steps) {
  t0 <- Sys.time()
  out <- system2(rscript, s, stdout = TRUE, stderr = TRUE)
  dt <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  status <- attr(out, "status"); if (is.null(status)) status <- 0L
  cat(c(paste0("==== ", s, " (exit=", status, ", ", round(dt, 1), " s) ===="), out),
      file = log, append = TRUE, sep = "\n")
  cat(sprintf("%-40s exit=%d  %.1fs\n", s, status, dt))
  if (status != 0L) { overall <- status; break }
}
if (overall == 0L) {
  cat(c("", "run finished OK", paste0("finished: ", format(Sys.time(), "%Y-%m-%d %H:%M:%S")),
            capture.output(sessionInfo())), file = log, append = TRUE, sep = "\n")
  cat("\nAll steps completed. Log:", log, "\n")
} else {
  cat(c("", "RUN FAILED", paste0("failed: ", format(Sys.time(), "%Y-%m-%d %H:%M:%S"))),
      file = log, append = TRUE, sep = "\n")
  cat("\nRUN FAILED. See log:", log, "\n")
  quit(status = overall)
}
