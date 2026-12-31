p <- "F:/openclaw_workspace/FB_DW_v31/MANUSCRIPT_diuretic_JCM_v1.md"
t <- paste(readLines(p, warn=FALSE, encoding="UTF-8"), collapse="\n")
# Fix table 1 SD parentheses
t <- gsub("10,758 [6,984]", "10,758 (6,984)", t, fixed=TRUE)
t <- gsub("8,791 [5,013]", "8,791 (5,013)", t, fixed=TRUE)
# Fix reference issue parentheses only in References section
i <- regexpr("## References", t, fixed=TRUE)
head <- substr(t, 1, i-1); refs <- substr(t, i, nchar(t))
refs <- gsub(";(\\d+)\\[([0-9A-Za-z]+)\\]:", ";\\1(\\2):", refs, perl=TRUE)
# MDPI-style back matter labels
head <- gsub("**Ethics approval and consent to participate:**", "**Institutional Review Board Statement:**", head, fixed=TRUE)
head <- gsub("**Consent for publication:**", "**Informed Consent Statement:**", head, fixed=TRUE)
head <- gsub("**Data availability:**", "**Data Availability Statement:**", head, fixed=TRUE)
head <- gsub("**Competing interests:**", "**Conflicts of Interest:**", head, fixed=TRUE)
head <- gsub("**Authors' contributions:**", "**Author Contributions:**", head, fixed=TRUE)
head <- gsub("**Acknowledgements:**", "**Acknowledgments:**", head, fixed=TRUE)
head <- gsub("\n\n**Authors' information:** W.L. and B.Z. are the corresponding authors.", "", head, fixed=TRUE)
writeLines(paste0(head, refs), p, useBytes=TRUE)
cat("fixed\n")
