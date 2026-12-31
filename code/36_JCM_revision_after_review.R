p <- "F:/openclaw_workspace/FB_DW_v31/MANUSCRIPT_diuretic_JCM_v1.md"
t <- paste(readLines(p, warn=FALSE, encoding="UTF-8"), collapse="\n")
# Title
t <- gsub("# Reassessing the positive-fluid-balance–specific benefit of early loop diuretics: a cohort study from MIMIC-IV",
         "# Reassessing the positive-fluid-balance–specific association of early loop diuretics: a cohort study from MIMIC-IV", t, fixed=TRUE)
# Abstract replace
i <- regexpr("## Abstract", t, fixed=TRUE); j <- regexpr("## 1. Introduction", t, fixed=TRUE)
new_abs <- paste0(
"## Abstract\n\n",
"**Background/Objectives:** A MIMIC-III study reported that early loop diuretic use was associated with lower in-hospital mortality among vasopressor-supported intensive care unit (ICU) patients, but only in those with positive fluid balance. We tested whether this positive-fluid-balance–specific association replicates in MIMIC-IV v3.1.\n\n",
"**Methods:** Retrospective cohort study of 11,495 adults with a first ICU stay of at least 48 h and vasoactive therapy within 48 h. Early loop diuretics were defined as any loop diuretic within 48 h. In-hospital mortality was the primary outcome; 28-day mortality was a co-primary outcome. Fluid balance over 48 h was calculated as intake minus output, including continuous renal replacement therapy (CRRT) ultrafiltration, and normalized to body weight. Multivariable logistic regression, propensity-score matching (PSM), inverse probability of treatment weighting (IPTW), doubly robust analysis, and interaction tests were used. Because exposure and 48-h fluid balance overlap in time, a temporally ordered co-primary analysis used baseline 0–24 h fluid balance and new diuretic use during 24–48 h.\n\n",
"**Results:** Early loop diuretics were used in 5,967 patients (51.9%); in-hospital mortality was 14.6% with diuretics and 22.5% without. The adjusted odds ratio (OR) was 0.762 (95% confidence interval [CI] 0.681–0.852); PSM OR 0.820; IPTW OR 0.800; doubly robust OR 0.773. The diuretic × fluid-balance interaction was significant but opposite to the original report: negative fluid balance OR 0.586 (95% CI 0.427–0.805) versus positive fluid balance OR 0.810 (95% CI 0.717–0.917); interaction p=0.0033. The result persisted after excluding CRRT (p=0.0059). In the temporally ordered analysis (n=7,217), the main OR was 0.713 (0.605–0.841) with no interaction (p=0.37). The 28-day mortality OR was 0.748 (0.672–0.833), but its interaction was not significant (p=0.25).\n\n",
"**Conclusions:** The baseline-adjusted main association replicated, but the positive-fluid-balance–specific association did not; in a temporally ordered analysis, baseline fluid balance did not modify the association. Positive fluid balance should not be used alone to select patients for early diuretic therapy.\n\n",
"**Keywords:** loop diuretics; fluid balance; vasopressors; in-hospital mortality; MIMIC-IV\n\n")
t <- paste0(substr(t,1,i-1), new_abs, substr(t,j,nchar(t)))
# Exposure breakdown
t <- gsub("The primary exposure was any such exposure; intravenous-only and prescription-only definitions were used as sensitivity analyses.",
         "The primary exposure was any such exposure; intravenous-only and prescription-only definitions were used as sensitivity analyses. Among the 5,967 exposed patients, 5,132 had both prescription and intravenous records, 688 had prescription records only, and 147 had intravenous records only.", t, fixed=TRUE)
# Outcomes
t <- gsub("The primary outcome was in-hospital mortality. The key secondary outcome was 28-day all-cause mortality.",
         "The primary outcome was in-hospital mortality; 28-day all-cause mortality was a co-primary outcome.", t, fixed=TRUE)
# Statistical: IPTW ESS
t <- gsub("We also estimated inverse probability of treatment weights (IPTW) using stabilized weights (truncated at the 1st and 99th percentiles) and a doubly robust analysis combining IPTW with covariate adjustment.",
         "We also estimated inverse probability of treatment weights (IPTW) using stabilized weights (truncated at the 1st and 99th percentiles); the effective sample size was 9,196. A doubly robust analysis combined IPTW with covariate adjustment.", t, fixed=TRUE)
# If British spelling 'stabilised' still present, handle both
t <- gsub("We also estimated inverse probability of treatment weights (IPTW) using stabilised weights (truncated at the 1st and 99th percentiles) and a doubly robust analysis combining IPTW with covariate adjustment.",
         "We also estimated inverse probability of treatment weights (IPTW) using stabilised weights (truncated at the 1st and 99th percentiles); the effective sample size was 9,196. A doubly robust analysis combined IPTW with covariate adjustment.", t, fixed=TRUE)
# temporal overlap methods paragraph
old_tm <- "To address the temporal overlap between exposure and fluid balance, we performed two time-split sensitivity analyses: (1) exposure during 0–24 h and fluid balance during 24–48 h; and (2) baseline fluid balance during 0–24 h with new diuretic use during 24–48 h among patients not receiving diuretics in the first 24 h."
new_tm <- "Because the original 0–48 h exposure and fluid-balance definitions overlap in time, we specified a temporally ordered co-primary analysis: patients not receiving diuretics in the first 24 h were classified by baseline fluid balance during 0–24 h and by new diuretic use during 24–48 h, with outcomes assessed after 48 h. We also performed an alternative time-split sensitivity analysis (exposure 0–24 h; fluid balance 24–48 h)."
t <- gsub(old_tm, new_tm, t, fixed=TRUE)
# Results: IPTW ESS
t <- gsub("IPTW (OR 0.800, 0.720–0.890) and doubly robust analysis (OR 0.773, 0.690–0.867) were consistent. For 28-day mortality, the fully adjusted OR was 0.748 (0.672–0.833).",
         "IPTW (OR 0.800, 0.720–0.890; effective sample size 9,196) and doubly robust analysis (OR 0.773, 0.690–0.867) were consistent. For 28-day mortality, the fully adjusted OR was 0.748 (0.672–0.833).", t, fixed=TRUE)
# Results 3.4 reorder
t <- gsub("### 3.4. Temporal-order sensitivity analyses",
         "### 3.4. Temporally ordered co-primary analysis and time-split sensitivity analysis", t, fixed=TRUE)
old_r34 <- "In the first time-split analysis (exposure 0–24 h; fluid balance 24–48 h), the interaction remained statistically significant (p=0.0185), with an OR of 0.804 (0.639–1.012) in negative fluid balance and 1.080 (0.930–1.255) in positive fluid balance. In the second analysis (baseline fluid balance 0–24 h; new diuretic use 24–48 h among patients not receiving diuretics in the first 24 h), there was no significant interaction (p=0.37): OR 0.615 (0.335–1.128) in negative fluid balance and 0.733 (0.616–0.871) in positive fluid balance. The 28-day mortality interaction was not statistically significant (p=0.25), although the direction was similar to that for in-hospital mortality."
new_r34 <- "In the temporally ordered co-primary analysis (baseline fluid balance 0–24 h; new diuretic use 24–48 h among patients not receiving diuretics in the first 24 h; n=7,217; 1,459 deaths), new diuretic use was associated with lower in-hospital mortality (OR 0.713, 95% CI 0.605–0.841), with no significant interaction (p=0.37): OR 0.615 (0.335–1.128) in negative fluid balance and 0.733 (0.616–0.871) in positive fluid balance. In the alternative time-split analysis (exposure 0–24 h; fluid balance 24–48 h), the interaction was statistically significant (p=0.0185), with OR 0.804 (0.639–1.012) in negative fluid balance and 1.080 (0.930–1.255) in positive fluid balance. The 28-day mortality interaction was not statistically significant (p=0.25), although the direction was similar to that for in-hospital mortality."
t <- gsub(old_r34, new_r34, t, fixed=TRUE)
# Remove AP phrase
t <- gsub(", with an attributable proportion of 0.639", "", t, fixed=TRUE)
# Discussion first paragraph modifications
t <- gsub("In this MIMIC-IV v3.1 cohort of 11,495 vasopressor-supported ICU patients, early loop diuretic use was associated with lower in-hospital mortality in multiple adjusted and propensity-based analyses.",
         "In this MIMIC-IV v3.1 cohort of 11,495 vasopressor-supported ICU patients, early loop diuretic use was associated with lower in-hospital mortality in baseline-adjusted and propensity-based analyses.", t, fixed=TRUE)
t <- gsub("In our data, the association was present in both fluid-balance strata and was, if anything, stronger in patients with negative fluid balance; the interaction was statistically significant in the opposite direction.",
         "In our original-definition analysis, the association was present in both fluid-balance strata and was, if anything, stronger in patients with negative fluid balance; the interaction was statistically significant in the opposite direction. In the temporally ordered co-primary analysis, baseline fluid balance did not modify the association (p for interaction 0.37).", t, fixed=TRUE)
# Table 3 footnote
t <- gsub("Fluid balance includes CRRT ultrafiltration. Model adjusted for age, sex, weight, Charlson index, SOFA, APS-III, SAPS-II, WBC, sepsis, 48-h fluid intake, and vasopressor type.",
         "Fluid balance includes CRRT ultrafiltration. Model adjusted for age, sex, weight, Charlson index, SOFA, APS-III, SAPS-II, WBC, sepsis, 48-h fluid intake, and vasopressor type. Stratum-specific ORs are from separate models; the interaction OR is from a model including a multiplicative interaction term.", t, fixed=TRUE)
# Limitations additions
t <- gsub("This study has several limitations. It is a retrospective analysis of a single-center database and cannot establish causality.",
         "This study has several limitations. It is a retrospective analysis of a single-center database and cannot establish causality. The analytic cohort represented 12.2% of ICU stays (11,495/94,458), so the estimates apply only to vasopressor-treated patients surviving at least 48 h. The analysis plan was written after an initial descriptive review of the data and was not publicly registered.", t, fixed=TRUE)
writeLines(t, p, useBytes=TRUE)
# counts
i <- regexpr("## Abstract", t, fixed=TRUE); j <- regexpr("## 1. Introduction", t, fixed=TRUE)
cat("abstract words:", length(strsplit(gsub("\\s+"," ",substr(t,i,j-1)), " ")[[1]]), "\n")
i <- regexpr("## 1. Introduction", t, fixed=TRUE); j <- regexpr("## Declarations", t, fixed=TRUE)
cat("main text words:", length(strsplit(gsub("\\s+"," ",substr(t,i,j-1)), " ")[[1]]), "\n")
