p <- "F:/openclaw_workspace/FB_DW_v31/MANUSCRIPT_diuretic_JCM_v1.md"
t <- paste(readLines(p, warn=FALSE, encoding="UTF-8"), collapse="\n")
# Abstract
i <- regexpr("## Abstract", t, fixed=TRUE); j <- regexpr("## 1. Introduction", t, fixed=TRUE)
new_abs <- paste0(
"## Abstract\n\n",
"**Background/Objectives:** A MIMIC-III study reported that early loop diuretic use was associated with lower in-hospital mortality among vasopressor-supported ICU patients only in those with positive fluid balance. We tested whether this association replicates in MIMIC-IV v3.1.\n\n",
"**Methods:** Retrospective cohort study of 11,424 adults with a first ICU stay ≥48 h and vasoactive therapy within 48 h. In-hospital mortality was the primary outcome; 28-day mortality was co-primary. The 48-h fluid balance included continuous renal replacement therapy (CRRT) ultrafiltration and was normalized to body weight. We used multivariable logistic regression, propensity-score matching (PSM), inverse probability of treatment weighting (IPTW), doubly robust analysis, and interaction tests. A temporally ordered co-primary analysis used baseline 0–24 h fluid balance and new diuretic use during 24–48 h.\n\n",
"**Results:** Early loop diuretics were used in 5,924 patients (51.9%); in-hospital mortality was 14.6% with diuretics and 22.6% without. The adjusted odds ratio (OR) was 0.762 (95% confidence interval [CI] 0.681–0.852); PSM OR 0.798; IPTW OR 0.800; doubly robust OR 0.774. The diuretic × fluid-balance interaction was significant but opposite to the original report: negative fluid balance OR 0.571 (95% CI 0.417–0.783) versus positive fluid balance OR 0.813 (95% CI 0.719–0.920); interaction p=0.0024. In the temporally ordered analysis (n=7,188), the main OR was 0.714 (0.606–0.842) with no interaction (p=0.34). The 28-day mortality OR was 0.746 (0.669–0.831), but its interaction was not significant (p=0.17).\n\n",
"**Conclusions:** The baseline-adjusted main association replicated, but the positive-fluid-balance–specific association did not; in a temporally ordered analysis, baseline fluid balance did not modify the association.\n\n",
"**Keywords:** loop diuretics; fluid balance; vasopressors; in-hospital mortality; MIMIC-IV\n\n")
t <- paste0(substr(t,1,i-1), new_abs, substr(t,j,nchar(t)))
# Results 3.2-3.4
i <- regexpr("### 3.2. Main association", t, fixed=TRUE); j <- regexpr("## 4. Discussion", t, fixed=TRUE)
new_res <- paste0(
"### 3.2. Main association\n\n",
"In progressively adjusted models, early diuretic use was consistently associated with lower in-hospital mortality (Table 2; Figure 2A). The unadjusted OR was 0.583 (95% CI 0.530–0.642); after full adjustment (Model 5), the OR was 0.762 (0.681–0.852). PSM yielded 3,796 matched pairs with good balance (maximum standardized mean difference 0.037); the matched OR was 0.798 (0.713–0.892). IPTW (OR 0.800, 0.719–0.890; effective sample size 9,152) and doubly robust analysis (OR 0.774, 0.690–0.868) were consistent. For 28-day mortality, the fully adjusted OR was 0.746 (0.669–0.831).\n\n",
"### 3.3. Original-definition fluid-balance interaction\n\n",
"Among 11,282 patients with available fluid-balance data, the diuretic × fluid-balance interaction was statistically significant (p=0.0024; likelihood-ratio p=0.0026) but in the direction opposite to the original report (Table 3; Figure 2B). The adjusted OR for in-hospital mortality associated with early diuretics was 0.571 (0.417–0.783) in patients with negative fluid balance and 0.813 (0.719–0.920) in patients with positive fluid balance. The multiplicative interaction OR was 1.62 (95% CI 1.19–2.22); the additive interaction RERI was 0.371 (0.186–0.556).\n\n",
"The interaction persisted after excluding patients with recorded CRRT ultrafiltration (n=10,706; negative FB OR 0.526, 0.372–0.743; positive FB OR 0.816, 0.717–0.928; interaction p=0.0042) and when fluid balance was calculated without CRRT ultrafiltration (negative FB OR 0.527, 0.373–0.745; positive FB OR 0.817, 0.724–0.923; interaction p=0.0033). With the IV-only exposure definition, the main association was OR 0.701 (0.624–0.786) and the interaction p=0.036. In the subgroup with fluid balance >5% of body weight (n=5,347), the OR was 0.812 (0.691–0.955).\n\n",
"### 3.4. Temporally ordered co-primary analysis and time-split sensitivity analysis\n\n",
"In the temporally ordered co-primary analysis (baseline fluid balance 0–24 h; new diuretic use 24–48 h among patients not receiving diuretics in the first 24 h; n=7,188; 1,457 deaths), new diuretic use was associated with lower in-hospital mortality (OR 0.714, 95% CI 0.606–0.842), with no significant interaction (p=0.34): OR 0.602 (0.328–1.102) in negative fluid balance and 0.735 (0.619–0.874) in positive fluid balance. In the alternative time-split analysis (exposure 0–24 h; fluid balance 24–48 h), the interaction was statistically significant (p=0.0156), with OR 0.797 (0.633–1.002) in negative fluid balance and 1.082 (0.932–1.257) in positive fluid balance. The 28-day mortality interaction was not statistically significant (p=0.17), although the direction was similar to that for in-hospital mortality.\n\n")
t <- paste0(substr(t,1,i-1), new_res, substr(t,j,nchar(t)))
# Global number updates (after replacing abstract and results)
t <- gsub("11,495", "11,424", t, fixed=TRUE)
t <- gsub("5,967", "5,924", t, fixed=TRUE)
t <- gsub("5,528", "5,500", t, fixed=TRUE)
t <- gsub("2,115", "2,106", t, fixed=TRUE)
t <- gsub("869/5,924", "865/5,924", t, fixed=TRUE)
t <- gsub("1,246/5,500", "1,241/5,500", t, fixed=TRUE)
t <- gsub("22.5%", "22.6%", t, fixed=TRUE)
t <- gsub("869/5,967", "865/5,924", t, fixed=TRUE) # in case old survived
t <- gsub("1,246/5,528", "1,241/5,500", t, fixed=TRUE)
t <- gsub("45.9% vs 22.9%", "46.0% vs 22.9%", t, fixed=TRUE)
t <- gsub("8,791 vs 10,758 mL", "8,794 vs 10,772 mL", t, fixed=TRUE)
t <- gsub("12.2% of ICU stays (11,424/94,458)", "12.1% of ICU stays (11,424/94,458)", t, fixed=TRUE)
t <- gsub("11,412 patients for complete-case models and 11,340 for fluid-balance interaction models", "11,354 patients for complete-case models and 11,282 for fluid-balance interaction models", t, fixed=TRUE)
t <- gsub("effective sample size was 9,196", "effective sample size was 9,152", t, fixed=TRUE)
t <- gsub("effective sample size 9,196", "effective sample size 9,152", t, fixed=TRUE)
t <- gsub("p for interaction 0.32", "p for interaction 0.34", t, fixed=TRUE)
t <- gsub("E-value for the main association was 1.96 (CI bound 1.63)", "E-value for the main association was 1.95 (CI bound 1.63)", t, fixed=TRUE)
t <- gsub("maximum standardized mean difference 0.066", "maximum standardized mean difference 0.037", t, fixed=TRUE)
# Table 2
t2 <- paste0(
"## Table 2. Association between early loop diuretic use and in-hospital mortality\n\n",
"| Analysis | n | OR (95% CI) | p |\n|---|---:|---:|---:|\n",
"| Model 1: unadjusted | 11,354 | 0.583 (0.530–0.642) | <0.001 |\n",
"| Model 2: demographics + Charlson | 11,354 | 0.568 (0.514–0.628) | <0.001 |\n",
"| Model 3: + SOFA/APS-III/SAPS-II/WBC/sepsis | 11,354 | 0.704 (0.633–0.782) | <0.001 |\n",
"| Model 4: + 48-h fluid intake | 11,354 | 0.678 (0.610–0.755) | <0.001 |\n",
"| Model 5: + vasopressor type | 11,354 | 0.762 (0.681–0.852) | <0.001 |\n",
"| PSM (matched) | 7,592 | 0.798 (0.713–0.892) | <0.001 |\n",
"| IPTW | 11,354 | 0.800 (0.719–0.890) | <0.001 |\n",
"| IPTW + covariates (doubly robust) | 11,354 | 0.774 (0.690–0.868) | <0.001 |\n\n")
i <- regexpr("## Table 2.", t, fixed=TRUE); j <- regexpr("## Table 3.", t, fixed=TRUE)
t <- paste0(substr(t,1,i-1), t2, substr(t,j,nchar(t)))
# Table 3
t3 <- paste0(
"## Table 3. Association by 48-h fluid-balance status (in-hospital mortality)\n\n",
"| Stratum | n | Deaths | OR (95% CI) | p |\n|---|---:|---:|---:|---:|\n",
"| Negative fluid balance | 1,726 | 294 | 0.571 (0.417–0.783) | <0.001 |\n",
"| Positive fluid balance | 9,556 | 1,780 | 0.813 (0.719–0.920) | <0.001 |\n",
"| Interaction | — | — | OR 1.62 (1.19–2.22) | 0.0024 |\n\n",
"Fluid balance includes CRRT ultrafiltration. Model adjusted for age, sex, weight, Charlson index, SOFA, APS-III, SAPS-II, WBC, sepsis, 48-h fluid intake, and vasopressor type. Stratum-specific ORs are from separate models; the interaction OR is from a model including a multiplicative interaction term.\n\n")
i <- regexpr("## Table 3.", t, fixed=TRUE); j <- regexpr("## Figure legends", t, fixed=TRUE)
t <- paste0(substr(t,1,i-1), t3, substr(t,j,nchar(t)))
writeLines(t, p, useBytes=TRUE)
i <- regexpr("## Abstract", t, fixed=TRUE); j <- regexpr("## 1. Introduction", t, fixed=TRUE)
cat("abstract words:", length(strsplit(gsub("\\s+"," ",substr(t,i,j-1)), " ")[[1]]), "\n")
i <- regexpr("## 1. Introduction", t, fixed=TRUE); j <- regexpr("## Declarations", t, fixed=TRUE)
cat("main text words:", length(strsplit(gsub("\\s+"," ",substr(t,i,j-1)), " ")[[1]]), "\n")
