p <- "F:/openclaw_workspace/FB_DW_v31/MANUSCRIPT_diuretic_JCM_v1.md"
t <- paste(readLines(p, warn=FALSE, encoding="UTF-8"), collapse="\n")
# Abstract
i <- regexpr("## Abstract", t, fixed=TRUE); j <- regexpr("## 1. Introduction", t, fixed=TRUE)
new_abs <- paste0(
"## Abstract\n\n",
"**Background/Objectives:** A MIMIC-III study reported that early loop diuretic use was associated with lower in-hospital mortality among vasopressor-supported ICU patients only in those with positive fluid balance. We tested whether this association replicates in MIMIC-IV v3.1.\n\n",
"**Methods:** Retrospective cohort study of 11,495 adults with a first ICU stay ≥48 h and vasoactive therapy within 48 h. In-hospital mortality was the primary outcome; 28-day mortality was co-primary. The 48-h fluid balance included continuous renal replacement therapy (CRRT) ultrafiltration and was normalized to body weight. We used multivariable logistic regression, propensity-score matching (PSM), inverse probability of treatment weighting (IPTW), doubly robust analysis, and interaction tests. A temporally ordered co-primary analysis used baseline 0–24 h fluid balance and new diuretic use during 24–48 h.\n\n",
"**Results:** Early loop diuretics were used in 5,967 patients (51.9%); in-hospital mortality was 14.6% with diuretics and 22.5% without. The adjusted odds ratio (OR) was 0.761 (95% confidence interval [CI] 0.681–0.851); PSM OR 0.805; IPTW OR 0.801; doubly robust OR 0.774. The diuretic × fluid-balance interaction was significant but opposite to the original report: negative fluid balance OR 0.573 (95% CI 0.418–0.785) versus positive fluid balance OR 0.812 (95% CI 0.718–0.918); interaction p=0.0022. In the temporally ordered analysis (n=7,226), the main OR was 0.712 (0.604–0.840) with no interaction (p=0.32). The 28-day mortality OR was 0.747 (0.671–0.832), but its interaction was not significant (p=0.19).\n\n",
"**Conclusions:** The baseline-adjusted main association replicated, but the positive-fluid-balance–specific association did not; in a temporally ordered analysis, baseline fluid balance did not modify the association.\n\n",
"**Keywords:** loop diuretics; fluid balance; vasopressors; in-hospital mortality; MIMIC-IV\n\n")
t <- paste0(substr(t,1,i-1), new_abs, substr(t,j,nchar(t)))
# Results 3.2-3.4
i <- regexpr("### 3.2. Main association", t, fixed=TRUE); j <- regexpr("## 4. Discussion", t, fixed=TRUE)
new_res <- paste0(
"### 3.2. Main association\n\n",
"In progressively adjusted models, early diuretic use was consistently associated with lower in-hospital mortality (Table 2; Figure 2A). The unadjusted OR was 0.582 (95% CI 0.529–0.641); after full adjustment (Model 5), the OR was 0.761 (0.681–0.851). PSM yielded 3,814 matched pairs with acceptable balance (maximum standardized mean difference 0.066); the matched OR was 0.805 (0.720–0.901). IPTW (OR 0.801, 0.720–0.891; effective sample size 9,204) and doubly robust analysis (OR 0.774, 0.690–0.867) were consistent. For 28-day mortality, the fully adjusted OR was 0.747 (0.671–0.832).\n\n",
"### 3.3. Original-definition fluid-balance interaction\n\n",
"Among 11,353 patients with available fluid-balance data, the diuretic × fluid-balance interaction was statistically significant (p=0.0022; likelihood-ratio p=0.0024) but in the direction opposite to the original report (Table 3; Figure 2B). The adjusted OR for in-hospital mortality associated with early diuretics was 0.573 (0.418–0.785) in patients with negative fluid balance and 0.812 (0.718–0.918) in patients with positive fluid balance. The multiplicative interaction OR was 1.63 (95% CI 1.19–2.22); the additive interaction RERI was 0.373 (0.189–0.556).\n\n",
"The interaction persisted after excluding patients with recorded CRRT ultrafiltration (n=10,777; negative FB OR 0.528, 0.374–0.745; positive FB OR 0.814, 0.716–0.926; interaction p=0.0039) and when fluid balance was calculated without CRRT ultrafiltration (negative FB OR 0.529, 0.375–0.746; positive FB OR 0.816, 0.723–0.921; interaction p=0.0030). With the IV-only exposure definition, the main association was OR 0.699 (0.623–0.784) and the interaction p=0.036. In the subgroup with fluid balance >5% of body weight (n=5,367), the OR was 0.813 (0.691–0.955).\n\n",
"### 3.4. Temporally ordered co-primary analysis and time-split sensitivity analysis\n\n",
"In the temporally ordered co-primary analysis (baseline fluid balance 0–24 h; new diuretic use 24–48 h among patients not receiving diuretics in the first 24 h; n=7,226; 1,462 deaths), new diuretic use was associated with lower in-hospital mortality (OR 0.712, 95% CI 0.604–0.840), with no significant interaction (p=0.32): OR 0.594 (0.324–1.088) in negative fluid balance and 0.734 (0.618–0.873) in positive fluid balance. In the alternative time-split analysis (exposure 0–24 h; fluid balance 24–48 h), the interaction was statistically significant (p=0.0157), with OR 0.799 (0.635–1.005) in negative fluid balance and 1.085 (0.935–1.260) in positive fluid balance. The 28-day mortality interaction was not statistically significant (p=0.19), although the direction was similar to that for in-hospital mortality.\n\n")
t <- paste0(substr(t,1,i-1), new_res, substr(t,j,nchar(t)))
# Discussion updates
t <- gsub("p for interaction 0.37", "p for interaction 0.32", t, fixed=TRUE)
t <- gsub("E-value for the main association was 1.95 (CI bound 1.63)", "E-value for the main association was 1.96 (CI bound 1.63)", t, fixed=TRUE)
# Table 2 and Table 3 replace
t2 <- paste0(
"## Table 2. Association between early loop diuretic use and in-hospital mortality\n\n",
"| Analysis | n | OR (95% CI) | p |\n|---|---:|---:|---:|\n",
"| Model 1: unadjusted | 11,425 | 0.582 (0.529–0.641) | <0.001 |\n",
"| Model 2: demographics + Charlson | 11,425 | 0.568 (0.514–0.627) | <0.001 |\n",
"| Model 3: + SOFA/APS-III/SAPS-II/WBC/sepsis | 11,425 | 0.704 (0.634–0.783) | <0.001 |\n",
"| Model 4: + 48-h fluid intake | 11,425 | 0.678 (0.610–0.755) | <0.001 |\n",
"| Model 5: + vasopressor type | 11,425 | 0.761 (0.681–0.851) | <0.001 |\n",
"| PSM (matched) | 7,628 | 0.805 (0.720–0.901) | <0.001 |\n",
"| IPTW | 11,425 | 0.801 (0.720–0.891) | <0.001 |\n",
"| IPTW + covariates (doubly robust) | 11,425 | 0.774 (0.690–0.867) | <0.001 |\n\n")
i <- regexpr("## Table 2.", t, fixed=TRUE); j <- regexpr("## Table 3.", t, fixed=TRUE)
t <- paste0(substr(t,1,i-1), t2, substr(t,j,nchar(t)))
t3 <- paste0(
"## Table 3. Association by 48-h fluid-balance status (in-hospital mortality)\n\n",
"| Stratum | n | Deaths | OR (95% CI) | p |\n|---|---:|---:|---:|---:|\n",
"| Negative fluid balance | 1,736 | 296 | 0.573 (0.418–0.785) | <0.001 |\n",
"| Positive fluid balance | 9,617 | 1,787 | 0.812 (0.718–0.918) | <0.001 |\n",
"| Interaction | — | — | OR 1.63 (1.19–2.22) | 0.0022 |\n\n",
"Fluid balance includes CRRT ultrafiltration. Model adjusted for age, sex, weight, Charlson index, SOFA, APS-III, SAPS-II, WBC, sepsis, 48-h fluid intake, and vasopressor type. Stratum-specific ORs are from separate models; the interaction OR is from a model including a multiplicative interaction term.\n\n")
i <- regexpr("## Table 3.", t, fixed=TRUE); j <- regexpr("## Figure legends", t, fixed=TRUE)
t <- paste0(substr(t,1,i-1), t3, substr(t,j,nchar(t)))
writeLines(t, p, useBytes=TRUE)
i <- regexpr("## Abstract", t, fixed=TRUE); j <- regexpr("## 1. Introduction", t, fixed=TRUE)
cat("abstract words:", length(strsplit(gsub("\\s+"," ",substr(t,i,j-1)), " ")[[1]]), "\n")
i <- regexpr("## 1. Introduction", t, fixed=TRUE); j <- regexpr("## Declarations", t, fixed=TRUE)
cat("main text words:", length(strsplit(gsub("\\s+"," ",substr(t,i,j-1)), " ")[[1]]), "\n")
