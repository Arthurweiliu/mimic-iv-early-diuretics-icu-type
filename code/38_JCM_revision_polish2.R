p <- "F:/openclaw_workspace/FB_DW_v31/MANUSCRIPT_diuretic_JCM_v1.md"
t <- paste(readLines(p, warn=FALSE, encoding="UTF-8"), collapse="\n")
# Methods wording
t <- gsub("The primary interaction analysis tested whether the association between early diuretic use and in-hospital mortality differed between patients with negative versus positive fluid balance",
         "For the original-definition replication analysis, we tested whether the association between early diuretic use and in-hospital mortality differed between patients with negative versus positive fluid balance", t, fixed=TRUE)
# Results heading
t <- gsub("### 3.3. Fluid-balance interaction", "### 3.3. Original-definition fluid-balance interaction", t, fixed=TRUE)
# Discussion wording
t <- gsub("early loop diuretic use was associated with lower in-hospital mortality in multiple adjusted and propensity-based analyses.",
         "early loop diuretic use was associated with lower in-hospital mortality in baseline-adjusted and propensity-based analyses.", t, fixed=TRUE)
t <- gsub("Strengths of this study include the large contemporary cohort, the prespecified replication of a published interaction,",
         "Strengths of this study include the large contemporary cohort, the replication of a published interaction,", t, fixed=TRUE)
t <- gsub("Residual confounding by indication, severity, and unmeasured time-varying factors may persist; the E-value for the main association was 1.95 (CI bound 1.63), indicating that a moderate unmeasured confounder could explain the association.",
         "Residual confounding by indication, severity, and unmeasured time-varying factors may persist; we did not perform a time-varying or target-trial analysis, and the E-value for the main association was 1.95 (CI bound 1.63), indicating that a moderate unmeasured confounder could explain the association.", t, fixed=TRUE)
# Conclusion
t <- gsub("In MIMIC-IV v3.1, early loop diuretic use was associated with lower in-hospital mortality in vasopressor-supported intensive care unit (ICU) patients, replicating the main association reported in MIMIC-III. However, the previously reported positive-fluid-balance–specific association was not reproduced; the association was observed in both fluid-balance strata and was stronger in negative fluid balance. These findings caution against using positive fluid balance as a sole criterion for diuretic therapy and highlight the need for prospective or target-trial studies.",
         "In MIMIC-IV v3.1, early loop diuretic use was associated with lower in-hospital mortality in vasopressor-supported intensive care unit (ICU) patients in baseline-adjusted analyses, replicating the main association reported in MIMIC-III. However, the previously reported positive-fluid-balance–specific association was not reproduced; in the original-definition analysis the association was present in both strata, and in a temporally ordered co-primary analysis baseline fluid balance did not modify the association. These findings caution against using positive fluid balance as a sole criterion for diuretic therapy and highlight the need for prospective or target-trial studies.", t, fixed=TRUE)
writeLines(t, p, useBytes=TRUE)
cat("polish2 done\n")
