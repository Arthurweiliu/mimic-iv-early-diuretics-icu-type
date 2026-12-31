p <- "F:/openclaw_workspace/FB_DW_v31/MANUSCRIPT_diuretic_CCE_v1.md"
t <- paste(readLines(p, warn=FALSE, encoding="UTF-8"), collapse="\n")
a1 <- "Analyses were performed in R (version 4.x) using data.table, MatchIt and survey packages; p<0.05 was considered statistically significant."
add1 <- paste0(a1, "\n\n",
"Missingness was generally low: age, sex, severity scores, WBC and vasoactive-agent indicators were complete; body weight was missing in 37 patients and 48-h output in 74, leaving 11,412 patients for complete-case models and 11,340 for fluid-balance interaction models. We did not impute the primary analysis; complete-case and available-case analyses yielded the same direction and magnitude. The propensity-score model included all Model 5 covariates; overlap was adequate (propensity-score range 0.006–0.986), and the maximum absolute standardised mean difference after IPTW was 0.032. The E-value was calculated for the main association using the odds-ratio approximation; it quantifies how strong an unmeasured confounder would need to be, on the risk-ratio scale, to explain away the observed association. All tests were two-sided, and the primary interaction test was pre-specified; secondary analyses should be viewed as exploratory.")
t <- sub(a1, add1, t, fixed=TRUE)
a2 <- "These differences mean our study should be viewed as a replication and reappraisal rather than a direct refutation of the original cohort."
add2 <- paste0(a2, "\n\n",
"Additional context from related literatures supports caution. Analyses of loop-diuretic strategies have reported heterogeneous associations across populations and definitions (13–21). Meta-analyses of loop diuretics in fluid-overloaded ICU patients have found limited high-quality randomised evidence (22,23), while positive fluid balance remains a consistent marker of worse outcomes across ICU populations (24–29). Trials targeting fluid-balance control have not demonstrated a clear mortality benefit (30,31), and the relationship between fluid balance, readmission, and weight-based assessment remains incompletely characterised (32,33). Our findings do not imply that diuretics are harmful in negative fluid balance; rather, they show that the previously reported selective association is not a reproducible basis for patient selection.")
t <- sub(a2, add2, t, fixed=TRUE)
a3 <- "This study has several limitations."
add3 <- paste0("Strengths of this study include the large contemporary cohort, the prespecified replication of a published interaction, the integration of CRRT ultrafiltration into the fluid-balance measure, and the use of multiple analytical approaches (multivariable adjustment, PSM, IPTW, and doubly robust estimation) together with explicit time-split sensitivity analyses. The 48-h landmark reduces immortal-time bias, and the consistency of the main association across analytic approaches argues against a purely analytical artefact. Nevertheless, the observational design precludes causal interpretation; future studies should use target-trial emulation with time-varying treatment and confounder data and prospective measurement of fluid balance and weight.\n\n", a3)
t <- sub(a3, add3, t, fixed=TRUE)
writeLines(t, p, useBytes=TRUE)
# counts
i <- regexpr("## Introduction", t, fixed=TRUE); j <- regexpr("## Declarations", t, fixed=TRUE)
cat("main text words:", length(strsplit(gsub("\\s+"," ",substr(t,i,j-1)), " ")[[1]]), "\n")
cat("total words:", length(strsplit(gsub("\\s+"," ",t), " ")[[1]]), "\n")
