# Convert CCE manuscript to JCM (MDPI) format
p_in <- "F:/openclaw_workspace/FB_DW_v31/MANUSCRIPT_diuretic_CCE_v1.md"
p_out <- "F:/openclaw_workspace/FB_DW_v31/MANUSCRIPT_diuretic_JCM_v1.md"
t <- paste(readLines(p_in, warn=FALSE, encoding="UTF-8"), collapse="\n")
# Title block: replace from start up to ## Abstract
i <- regexpr("## Abstract", t, fixed=TRUE)
title_block <- paste0(
"# Reassessing the positive-fluid-balance–specific benefit of early loop diuretics: a cohort study from MIMIC-IV\n\n",
"Wei Liu 1,*, Jian Jiang 1, Xuefeng Xu 1, Rongjuan Zeng 1, Aoqiong Li 1, Bo Zhu 1,*\n\n",
"1 Department of General Intensive Care Unit, Beijing Anzhen Hospital, Capital Medical University, Beijing, China\n\n",
"* Correspondence: liuwei2153@126.com (W.L.); zhubo123123@sina.com (B.Z.)\n\n",
"---\n\n")
t <- paste0(title_block, substr(t, i, nchar(t)))
# Abstract and remove Key Points/Social Media up to Introduction
i <- regexpr("## Abstract", t, fixed=TRUE); j <- regexpr("## Introduction", t, fixed=TRUE)
new_abs <- paste0(
"## Abstract\n\n",
"**Background/Objectives:** A MIMIC-III study reported that early loop diuretic use was associated with lower in-hospital mortality among vasopressor-supported ICU patients, but only in those with positive fluid balance. We tested whether this positive-fluid-balance–specific association replicates in MIMIC-IV v3.1.\n\n",
"**Methods:** Retrospective cohort study of 11,495 adults with a first ICU stay of at least 48 h and vasoactive therapy within 48 h. Early loop diuretics were defined as any loop diuretic within 48 h. The primary outcome was in-hospital mortality. Fluid balance over 48 h was calculated as intake minus output, including CRRT ultrafiltration, and normalised to body weight. Multivariable logistic regression, propensity-score matching (PSM), inverse probability of treatment weighting (IPTW), doubly robust analysis, and interaction tests were used.\n\n",
"**Results:** Early loop diuretics were used in 5,967 patients (51.9%); in-hospital mortality was 14.6% with diuretics and 22.5% without. The adjusted odds ratio (OR) was 0.762 (95% confidence interval [CI] 0.681–0.852); PSM OR 0.820; IPTW OR 0.800; doubly robust OR 0.773. The diuretic × fluid-balance interaction was significant but opposite to the original report: negative fluid balance OR 0.586 (95% CI 0.427–0.805) versus positive fluid balance OR 0.810 (95% CI 0.717–0.917); interaction p=0.0033. The result persisted after excluding CRRT (p=0.0059). The 28-day mortality interaction was not significant (p=0.25).\n\n",
"**Conclusions:** The main association replicated, but the positive-fluid-balance–specific association did not. Positive fluid balance should not be used alone to select patients for early diuretic therapy.\n\n",
"**Keywords:** loop diuretics; fluid balance; vasopressors; in-hospital mortality; MIMIC-IV\n\n",
"## 1. Introduction\n")
t <- paste0(substr(t,1,i-1), new_abs, substr(t,j+nchar("## Introduction"), nchar(t)))
# Rename headings with numbering
repl <- c(
  "## Methods" = "## 2. Materials and Methods",
  "### Data source and study population" = "### 2.1. Study design and data source",
  "### Exposure" = "### 2.2. Exposure",
  "### Fluid balance" = "### 2.3. Fluid balance",
  "### Outcomes" = "### 2.4. Outcomes",
  "### Covariates" = "### 2.5. Covariates",
  "### Statistical analysis" = "### 2.6. Statistical analysis",
  "## Results" = "## 3. Results",
  "### Cohort characteristics" = "### 3.1. Cohort characteristics",
  "### Main association" = "### 3.2. Main association",
  "### Fluid-balance interaction" = "### 3.3. Fluid-balance interaction",
  "### Temporal-order sensitivity analyses" = "### 3.4. Temporal-order sensitivity analyses",
  "## Discussion" = "## 4. Discussion",
  "## Conclusions" = "## 5. Conclusions"
)
for (a in names(repl)) t <- sub(a, repl[a], t, fixed=TRUE)
# Citations: (1–3) -> [1–3]
t <- gsub("\\(([0-9][0-9,–-]*)\\)", "[\\1]", t, perl=TRUE)
# Remove stray spaces before periods after citations? okay
writeLines(t, p_out, useBytes=TRUE)
# counts
i <- regexpr("## Abstract", t, fixed=TRUE); j <- regexpr("## 1. Introduction", t, fixed=TRUE)
abs <- substr(t, i, j-1)
cat("abstract words:", length(strsplit(gsub("\\s+"," ",abs), " ")[[1]]), "\n")
i <- regexpr("## 1. Introduction", t, fixed=TRUE); j <- regexpr("## Declarations", t, fixed=TRUE)
cat("main text words:", length(strsplit(gsub("\\s+"," ",substr(t,i,j-1)), " ")[[1]]), "\n")
cat("total words:", length(strsplit(gsub("\\s+"," ",t), " ")[[1]]), "\n")
