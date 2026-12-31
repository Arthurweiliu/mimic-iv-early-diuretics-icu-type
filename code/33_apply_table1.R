p <- "F:/openclaw_workspace/FB_DW_v31/MANUSCRIPT_diuretic_JCM_v1.md"
t <- paste(readLines(p, warn=FALSE, encoding="UTF-8"), collapse="\n")
t1 <- paste(readLines("F:/openclaw_workspace/FB_DW_v31/Table1_JCM.md", warn=FALSE, encoding="UTF-8"), collapse="\n")
i <- regexpr("## Table 1.", t, fixed=TRUE); j <- regexpr("## Table 2.", t, fixed=TRUE)
t <- paste0(substr(t,1,i-1), t1, "\n\n", substr(t,j,nchar(t)))
t <- gsub("had a higher prevalence of congestive heart failure (50% vs 20%)", "had a higher prevalence of congestive heart failure (45.9% vs 22.9%)", t, fixed=TRUE)
writeLines(t, p, useBytes=TRUE)
cat("table1 replaced\n")
