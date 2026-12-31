# Create Critical Care Explorations version from MANUSCRIPT_diuretic_v1.md
p_in <- "F:/openclaw_workspace/FB_DW_v31/MANUSCRIPT_diuretic_v1.md"
p_out <- "F:/openclaw_workspace/FB_DW_v31/MANUSCRIPT_diuretic_CCE_v1.md"
t <- paste(readLines(p_in, warn=FALSE, encoding="UTF-8"), collapse="\n")
# citations [] -> ()
t <- gsub("\\[([0-9][0-9,–-]*)\\]", "(\\1)", t, perl=TRUE)
# replace abstract block up to Introduction
i <- regexpr("## Abstract", t, fixed=TRUE)
j <- regexpr("## Introduction", t, fixed=TRUE)
new_block <- paste0(
"## Abstract\n\n",
"**IMPORTANCE:** A MIMIC-III cohort reported that early loop diuretic use was associated with lower in-hospital mortality in vasopressor-supported ICU patients, but only among those with positive fluid balance. Whether this association replicates in MIMIC-IV is unknown.\n\n",
"**OBJECTIVES:** To test whether the positive-fluid-balance–specific association of early loop diuretics with in-hospital mortality replicates in MIMIC-IV v3.1.\n\n",
"**DESIGN, SETTING AND PARTICIPANTS:** Retrospective cohort study in MIMIC-IV v3.1; 11,495 adults with a first ICU stay of at least 48 h and vasoactive therapy within 48 h.\n\n",
"**MAIN OUTCOMES AND MEASURES:** Early loop diuretic use (within 48 h), 48-h fluid balance including CRRT ultrafiltration, and in-hospital mortality (primary); 28-day mortality (secondary). Multivariable logistic regression, propensity-score matching (PSM), inverse probability of treatment weighting (IPTW), doubly robust analysis, and interaction tests were used.\n\n",
"**RESULTS:** Early loop diuretics were used in 5,967 patients (51.9%); in-hospital mortality was 14.6% versus 22.5%. The adjusted OR was 0.762 (95% CI 0.681–0.852); PSM OR 0.820; IPTW OR 0.800; doubly robust OR 0.773. The diuretic × fluid-balance interaction was significant but opposite to the original report: negative fluid balance OR 0.586 (0.427–0.805) versus positive fluid balance OR 0.810 (0.717–0.917); interaction p=0.0033. The result persisted after excluding CRRT (p=0.0059). For 28-day mortality, the main OR was 0.748 (0.672–0.833), but the interaction was not significant (p=0.25).\n\n",
"**CONCLUSIONS AND RELEVANCE:** The main association replicated, but the positive-fluid-balance–specific association did not. Positive fluid balance should not be used alone to select patients for early diuretic therapy.\n\n",
"**KEY WORDS:** loop diuretics; fluid balance; vasopressors; in-hospital mortality; MIMIC-IV\n\n",
"## Key Points\n\n",
"**Question:** In vasopressor-supported ICU patients, is the association between early loop diuretics and in-hospital mortality restricted to patients with a positive fluid balance, as previously reported?\n\n",
"**Findings:** In 11,495 adults in MIMIC-IV v3.1, early loop diuretic use was associated with lower in-hospital mortality (adjusted OR 0.762; PSM OR 0.820). The diuretic × fluid-balance interaction was significant but opposite to the original report: negative fluid balance OR 0.586 versus positive fluid balance OR 0.810 (interaction p=0.0033).\n\n",
"**Meaning:** The main association replicated, but the positive-fluid-balance–specific association did not; positive fluid balance should not be used alone to select patients for early diuretic therapy.\n\n",
"## Social Media Summary (280 characters)\n\n",
"In 11,495 vasopressor-supported ICU patients, early loop diuretics were associated with lower in-hospital mortality (OR 0.762), but the previously reported positive-fluid-balance–specific association did not replicate.\n\n"
)
t <- paste0(substr(t,1,i-1), new_block, substr(t,j,nchar(t)))
# Add Title Page heading after title if not present
if (!grepl("^## Title Page", t)) {
  t <- sub("\n\n", "\n\n## Title Page\n\n", t, fixed=TRUE)
}
writeLines(t, p_out, useBytes=TRUE)
cat("written", p_out, "\n")
# abstract word count
a <- sub(".*## Abstract", "## Abstract", t); a <- sub("## Key Points.*", "", a)
cat("abstract words:", length(strsplit(gsub("\\s+"," ",a), " ")[[1]]), " total words:", length(strsplit(gsub("\\s+"," ",t), " ")[[1]]), "\n")
