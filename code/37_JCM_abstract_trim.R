p <- "F:/openclaw_workspace/FB_DW_v31/MANUSCRIPT_diuretic_JCM_v1.md"
t <- paste(readLines(p, warn=FALSE, encoding="UTF-8"), collapse="\n")
i <- regexpr("## Abstract", t, fixed=TRUE); j <- regexpr("## 1. Introduction", t, fixed=TRUE)
new_abs <- paste0(
"## Abstract\n\n",
"**Background/Objectives:** A MIMIC-III study reported that early loop diuretic use was associated with lower in-hospital mortality among vasopressor-supported ICU patients only in those with positive fluid balance. We tested whether this association replicates in MIMIC-IV v3.1.\n\n",
"**Methods:** Retrospective cohort study of 11,495 adults with a first ICU stay ≥48 h and vasoactive therapy within 48 h. In-hospital mortality was the primary outcome; 28-day mortality was co-primary. The 48-h fluid balance included continuous renal replacement therapy (CRRT) ultrafiltration and was normalized to body weight. We used multivariable logistic regression, propensity-score matching (PSM), inverse probability of treatment weighting (IPTW), doubly robust analysis, and interaction tests. A temporally ordered co-primary analysis used baseline 0–24 h fluid balance and new diuretic use during 24–48 h.\n\n",
"**Results:** Early loop diuretics were used in 5,967 patients (51.9%); in-hospital mortality was 14.6% with diuretics and 22.5% without. The adjusted odds ratio (OR) was 0.762 (95% confidence interval [CI] 0.681–0.852); PSM OR 0.820; IPTW OR 0.800; doubly robust OR 0.773. The diuretic × fluid-balance interaction was significant but opposite to the original report: negative fluid balance OR 0.586 (95% CI 0.427–0.805) versus positive fluid balance OR 0.810 (95% CI 0.717–0.917); interaction p=0.0033. In the temporally ordered analysis (n=7,217), the main OR was 0.713 (0.605–0.841) with no interaction (p=0.37). The 28-day mortality OR was 0.748 (0.672–0.833), but its interaction was not significant (p=0.25).\n\n",
"**Conclusions:** The baseline-adjusted main association replicated, but the positive-fluid-balance–specific association did not; in a temporally ordered analysis, baseline fluid balance did not modify the association.\n\n",
"**Keywords:** loop diuretics; fluid balance; vasopressors; in-hospital mortality; MIMIC-IV\n\n")
t <- paste0(substr(t,1,i-1), new_abs, substr(t,j,nchar(t)))
writeLines(t, p, useBytes=TRUE)
i <- regexpr("## Abstract", t, fixed=TRUE); j <- regexpr("## 1. Introduction", t, fixed=TRUE)
cat("abstract words:", length(strsplit(gsub("\\s+"," ",substr(t,i,j-1)), " ")[[1]]), "\n")
