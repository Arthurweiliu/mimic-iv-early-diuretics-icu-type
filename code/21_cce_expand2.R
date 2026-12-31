p <- "F:/openclaw_workspace/FB_DW_v31/MANUSCRIPT_diuretic_CCE_v1.md"
t <- paste(readLines(p, warn=FALSE, encoding="UTF-8"), collapse="\n")
a1 <- "That subgroup finding has been widely cited as a rationale for fluid-balance–guided diuretic therapy."
add1 <- paste0(a1, "\n\n",
"Charted cumulative fluid balance remains the most widely used bedside measure because it is recorded daily, is available for nearly every ICU patient, and directly reflects the balance of documented inputs and outputs. However, it depends on complete documentation and excludes unmeasured losses such as insensible water loss and catabolic tissue loss. Body-weight change is an alternative, but it too is affected by measurement error and by non-fluid changes in body mass. These limitations mean that agreement and effect modification may differ across cohorts, databases, and analytic definitions; replication in a larger and more contemporary database is therefore informative.")
t <- sub(a1, add1, t, fixed=TRUE)
a2 <- "Charlson components (congestive heart failure, myocardial infarction, diabetes with or without complications, renal disease) were also examined in baseline comparisons."
add2 <- paste0(a2, "\n\n",
"All laboratory and severity variables were extracted from the first 24 h of the ICU stay. We did not adjust for post-exposure variables such as urine output or diuretic response because these may mediate the association. Vasoactive-agent exposure was defined as any recorded infusion of the six agents within 48 h; we did not model cumulative dose in the primary analysis but recorded agent type for adjustment. Sepsis variables were derived from the database Sepsis-3 table. Where multiple records were present at the same time point, the highest value was used for WBC, consistent with common practice in MIMIC analyses.")
t <- sub(a2, add2, t, fixed=TRUE)
a3 <- "Strengths of this study include the large contemporary cohort"
add3 <- paste0(
"Several caveats apply to the interaction result. Negative fluid balance is not a single biological state: it may reflect successful de-resuscitation, low maintenance fluid administration, high urine output, or CRRT ultrafiltration. Patients who achieve negative fluid balance early may differ in illness severity, response to therapy, and clinician preference; residual confounding by indication is therefore likely. The interaction was significant for in-hospital mortality but not for 28-day mortality, and the absolute difference in subgroup ORs corresponds to modest absolute differences in a common outcome. We therefore regard the negative-balance subgroup finding as exploratory and do not suggest that diuretics should be precipitated in such patients solely on the basis of this analysis.\n\n", a3)
t <- sub(a3, add3, t, fixed=TRUE)
writeLines(t, p, useBytes=TRUE)
i <- regexpr("## Introduction", t, fixed=TRUE); j <- regexpr("## Declarations", t, fixed=TRUE)
cat("main text words:", length(strsplit(gsub("\\s+"," ",substr(t,i,j-1)), " ")[[1]]), "\n")
cat("total words:", length(strsplit(gsub("\\s+"," ",t), " ")[[1]]), "\n")
