p <- "F:/openclaw_workspace/FB_DW_v31/MANUSCRIPT_diuretic_JCM_v1.md"
t <- paste(readLines(p, warn=FALSE, encoding="UTF-8"), collapse="\n")
# split before References for language edits only (leave reference titles untouched)
i <- regexpr("## References", t, fixed=TRUE)
head <- substr(t, 1, i-1); refs <- substr(t, i, nchar(t))
# targeted wording fixes
head <- gsub("Additional context from related literatures supports caution.", "Additional context from related literature supports caution.", head, fixed=TRUE)
head <- gsub("do not suggest that diuretics should be precipitated in such patients solely on the basis of this analysis", "do not suggest that diuretics should be initiated in such patients solely on the basis of this analysis", head, fixed=TRUE)
head <- gsub("after excluding patients who received CRRT in the first 48 h (n=10,764", "after excluding patients with recorded CRRT ultrafiltration (n=10,764", head, fixed=TRUE)
# US spelling in body only
sp <- c("analysed"="analyzed", "analyse"="analyze", "randomised"="randomized", "haemoglobin"="hemoglobin",
        "normalised"="normalized", "summarised"="summarized", "standardised"="standardized",
        "characterised"="characterized", "prioritised"="prioritized", "randomisation"="randomization",
        "single-centre"="single-center", "centre"="center", "modelled"="modeled", "labelled"="labeled")
for (a in names(sp)) head <- gsub(a, sp[a], head, fixed=TRUE)
# Figure legends replace
old_leg <- paste0("**Figure 1.** Flow chart of cohort selection in MIMIC-IV v3.1.\n\n",
"**Figure 2.** Association between early loop diuretic use and in-hospital mortality across analytic approaches (unadjusted, progressively adjusted models, PSM, IPTW, doubly robust). ORs are shown on a log scale with 95% CIs.")
new_leg <- paste0("**Figure 1.** Flow chart of cohort selection in MIMIC-IV v3.1. Exclusions are shown on the right. The analytic cohort is split into early loop diuretic and no early diuretic groups. ICU, intensive care unit; LOS, length of stay.\n\n",
"**Figure 2.** Odds ratios for in-hospital mortality. (A) Main analyses: unadjusted and progressively adjusted models, propensity-score matching, inverse probability of treatment weighting, and doubly robust analysis. (B) Associations within 48-h fluid-balance strata (negative vs positive) with the P value for interaction from the fully adjusted model. Odds ratios are shown on a log scale with 95% confidence intervals. PSM, propensity-score matching; IPTW, inverse probability of treatment weighting; DR, doubly robust; FB, fluid balance.")
head <- gsub(old_leg, new_leg, head, fixed=TRUE)
writeLines(paste0(head, refs), p, useBytes=TRUE)
cat("language/legends updated\n")
