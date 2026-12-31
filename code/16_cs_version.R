# Create Current Science version with short abstract
p_in <- "F:/openclaw_workspace/FB_DW_v31/MANUSCRIPT_diuretic_v1.md"
p_out <- "F:/openclaw_workspace/FB_DW_v31/MANUSCRIPT_diuretic_CurrentScience_v1.md"
t <- paste(readLines(p_in, warn=FALSE, encoding="UTF-8"), collapse="\n")
i <- regexpr("## Abstract", t, fixed=TRUE)
j <- regexpr("**Keywords:**", t, fixed=TRUE)
new_abs <- paste0(
"## Abstract\n\n",
"Early loop diuretic use was associated with lower in-hospital mortality in a MIMIC-III cohort of vasopressor-supported patients, but only among those with a positive fluid balance. We attempted to replicate this association in MIMIC-IV v3.1. We included 11,495 adults with a first ICU stay of at least 48 h and vasoactive therapy within 48 h. Early loop diuretics (within 48 h) were related to in-hospital mortality using multivariable models, propensity-score matching, inverse probability weighting, and interaction tests; 48-h fluid balance included CRRT ultrafiltration. Overall, 5,967 patients (51.9%) received diuretics, and in-hospital mortality was 14.6% versus 22.5%. The adjusted OR was 0.762 (95% CI 0.681–0.852; PSM OR 0.820; IPTW OR 0.800). The diuretic × fluid-balance interaction was significant but opposite to the original report: negative fluid balance OR 0.586 (0.427–0.805) versus positive fluid balance OR 0.810 (0.717–0.917); interaction p=0.0033. The 28-day mortality interaction was not significant (p=0.25). The main association replicated, but the positive-fluid-balance–specific association did not; positive fluid balance should not be used alone to select patients for diuretic therapy.\n\n"
)
t2 <- paste0(substr(t,1,i-1), new_abs, substr(t,j,nchar(t)))
# Add note at top after title line
t2 <- sub("# Reassessing the positive-fluid-balance–specific benefit of early loop diuretics: a cohort study from MIMIC-IV",
          "# Reassessing the positive-fluid-balance–specific benefit of early loop diuretics: a cohort study from MIMIC-IV\n\n*Prepared for Current Science (Research Article).*", t2, fixed=TRUE)
writeLines(t2, p_out, useBytes=TRUE)
cat("written", p_out, "\n")
# count abstract words
a <- sub(".*## Abstract", "## Abstract", t2); a <- sub("\\*\\*Keywords:\\*\\*.*", "", a)
cat("abstract words:", length(strsplit(gsub("\\s+"," ",a), " ")[[1]]), "\n")
