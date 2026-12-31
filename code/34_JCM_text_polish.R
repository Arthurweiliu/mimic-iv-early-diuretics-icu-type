p <- "F:/openclaw_workspace/FB_DW_v31/MANUSCRIPT_diuretic_JCM_v1.md"
t <- paste(readLines(p, warn=FALSE, encoding="UTF-8"), collapse="\n")
# abstract: define CRRT
t <- gsub("including CRRT ultrafiltration, and normalised to body weight", "including continuous renal replacement therapy (CRRT) ultrafiltration, and normalised to body weight", t, fixed=TRUE)
# Methods: define CRRT in body (first occurrence)
t <- gsub("with CRRT net ultrafiltration subtracted as an additional output", "with continuous renal replacement therapy (CRRT) net ultrafiltration subtracted as an additional output", t, fixed=TRUE)
# Outcomes redundancy
t <- gsub("The primary outcome was in-hospital mortality. The key secondary outcome was 28-day all-cause mortality. All outcomes were assessed after the 48-h landmark. In secondary analyses, we also examined 28-day mortality and the effect of excluding patients receiving CRRT.",
         "The primary outcome was in-hospital mortality. The key secondary outcome was 28-day all-cause mortality. All outcomes were assessed after the 48-h landmark. Secondary analyses examined the effect of excluding patients with recorded CRRT ultrafiltration and alternative fluid-balance definitions.", t, fixed=TRUE)
# Covariates acronym spelling
t <- gsub("first-day SOFA score, APS-III, SAPS-II, maximum white blood cell count", "first-day Sequential Organ Failure Assessment (SOFA) score, Acute Physiology Score III (APS-III), Simplified Acute Physiology Score II (SAPS-II), and maximum white blood cell (WBC) count", t, fixed=TRUE)
writeLines(t, p, useBytes=TRUE)
cat("polished\n")
