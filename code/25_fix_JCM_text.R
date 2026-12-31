p <- "F:/openclaw_workspace/FB_DW_v31/MANUSCRIPT_diuretic_JCM_v1.md"
t <- paste(readLines(p, warn=FALSE, encoding="UTF-8"), collapse="\n")
t <- gsub("Beth Israel Deaconess Medical Center [2008–2022]", "Beth Israel Deaconess Medical Center covering 2008–2022", t, fixed=TRUE)
t <- gsub("A recent cohort of patients with acute kidney injury reported no clear survival benefit of early diuretics [12]. Two 2026 MIMIC-IV studies examined diuretic timing in sepsis-associated acute kidney injury or sepsis [10,11], but neither tested the fluid-balance interaction reported by Shen et al. [6].",
         "Two 2026 MIMIC-IV studies examined diuretic timing in sepsis-associated acute kidney injury or sepsis [10,11], but neither tested the fluid-balance interaction reported by Shen et al. [6]. A recent cohort of patients with acute kidney injury reported no clear survival benefit of early diuretics [12].", t, fixed=TRUE)
t <- gsub("time-split sensitivity analyses: [1] exposure during 0–24 h and fluid balance during 24–48 h; and [2] baseline fluid balance during 0–24 h with new diuretic use during 24–48 h",
         "time-split sensitivity analyses: (1) exposure during 0–24 h and fluid balance during 24–48 h; and (2) baseline fluid balance during 0–24 h with new diuretic use during 24–48 h", t, fixed=TRUE)
writeLines(t, p, useBytes=TRUE)
cat("done\n")
