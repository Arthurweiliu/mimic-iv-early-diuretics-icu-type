# Format Current Science version: abstract <=100 words, 5 keywords, superscript citations, CS reference style
p <- "F:/openclaw_workspace/FB_DW_v31/MANUSCRIPT_diuretic_CurrentScience_v1.md"
t <- paste(readLines(p, warn=FALSE, encoding="UTF-8"), collapse="\n")
# abstract
i <- regexpr("## Abstract", t, fixed=TRUE); j <- regexpr("**Keywords:**", t, fixed=TRUE)
abs_new <- paste0("## Abstract\n\n",
"Early loop diuretics were associated with lower in-hospital mortality in vasopressor-supported ICU patients in MIMIC-III, but only with positive fluid balance. We tested this in 11,495 adults in MIMIC-IV v3.1. Early loop diuretics (within 48 h) were associated with lower in-hospital mortality after adjustment (OR 0.762, 95% CI 0.681–0.852; propensity-score matching OR 0.820). The fluid-balance interaction was significant but opposite: negative fluid balance OR 0.586 (0.427–0.805) versus positive fluid balance OR 0.810 (0.717–0.917); interaction p=0.0033. The main association replicated, but the positive-fluid-balance–specific association did not.\n\n")
t <- paste0(substr(t,1,i-1), abs_new, substr(t,j,nchar(t)))
# keywords
t <- sub("\\*\\*Keywords:\\*\\*.*", "**Keywords:** diuretics; fluid balance; vasopressors; mortality; MIMIC-IV", t, perl=TRUE)
# superscript citations: [1-3], [4,5], [6]
t <- gsub("\\[([0-9][0-9,–-]*)\\]", "<sup>\\1</sup>", t, perl=TRUE)
# replace references section
ri <- regexpr("## References", t, fixed=TRUE)
refs <- paste0("## References\n\n",
"1. Silversides, J. A., Fitzgerald, E., Manickavasagam, U. S. et al., Deresuscitation of patients with iatrogenic fluid overload is associated with reduced mortality in critical illness. Crit. Care Med., 2018, 46, 1600–1607.\n",
"2. Shen, Y., Huang, X. and Zhang, W., Association between fluid intake and mortality in critically ill patients with negative fluid balance: a retrospective cohort study. Crit. Care, 2017, 21, 104.\n",
"3. Cinotti, R., Lascarrou, J. B., Azais, M. A. et al., Diuretics decrease fluid balance in patients on invasive mechanical ventilation: the randomized-controlled single blind, IRIHS study. Crit. Care, 2021, 25, 98.\n",
"4. McCoy, I. E., Montez-Rath, M. E. and Chertow, G. M., Estimated effects of early diuretic use in critical illness. Crit. Care Explor., 2019, 1, e0021.\n",
"5. Zhao, G. J., Xu, C., Ying, J. C. et al., Association between furosemide administration and outcomes in critically ill patients with acute kidney injury. Crit. Care, 2020, 24, 75.\n",
"6. Shen, Y., Zhang, W. and Shen, Y., Early diuretic use and mortality in critically ill patients with vasopressor support: a propensity score-matching analysis. Crit. Care, 2019, 23, 9.\n",
"7. Libório, A. B., Barbosa, M. L., Sá, V. B. and Leite, T. T., Impact of loop diuretics on critically ill patients with a positive fluid balance. Anaesthesia, 2020, 75, e134–e142.\n",
"8. Shahn, Z., Lehman, L. H., Mark, R. G., Talmor, D. and Bose, S., Delaying initiation of diuretics in critically ill patients with recent vasopressor use and high positive fluid balance. Br. J. Anaesth., 2021, 127, 569–576.\n",
"9. Xiao, H., Liu, K., Meng, H. H. et al., Association between the use of loop diuretics and prognosis in critically ill patients with acute kidney injury: a retrospective propensity score-matched cohort study. Int. Urol. Nephrol., 2025, 57, 999–1008.\n",
"10. Wang, Y., Wu, J., Shao, T., Ding, X., Tian, Y. and Li, N., Prognostic impact of early versus delayed loop diuretic administration in sepsis: a propensity score-matched analysis using the MIMIC-IV database. Transl. Androl. Urol., 2025, 14, 779–790.\n",
"11. Shao, L., Li, Y., Xu, C. et al., Timing of loop diuretic initiation for de-resuscitation in sepsis-associated acute kidney injury: a landmark analysis with external validation. J. Intensive Care Med., 2026, doi:10.1177/08850666261493365.\n",
"12. Nøsted, S. B., Falkvist, F. S., Schønemann-Lund, M. et al., The impact of diuretics on mortality in acute kidney injury with or without fluid accumulation in intensive care—a retrospective cohort study. Acta Anaesthesiol. Scand., 2026, 70, e70298.\n")
t <- paste0(substr(t,1,ri-1), refs)
writeLines(t, p, useBytes=TRUE)
# count
a <- sub(".*## Abstract", "## Abstract", t); a <- sub("\\*\\*Keywords:\\*\\*.*", "", a)
cat("abstract words:", length(strsplit(gsub("\\s+"," ",a), " ")[[1]]), " total words:", length(strsplit(gsub("\\s+"," ",t), " ")[[1]]), "\n")
