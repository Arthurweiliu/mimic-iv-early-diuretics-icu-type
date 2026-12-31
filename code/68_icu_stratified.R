.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages(library(data.table))
X <- readRDS("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_extra_2026-12-18.rds")
X[, male := as.integer(gender=="M")]; X[, age := as.numeric(anchor_age)]
covs <- c("age","male","weight","charlson_comorbidity_index","sofa_first","apsiii","sapsii","wbc_max","sepsis")
D <- X[complete.cases(X[, ..covs]) & !is.na(X$hospital_expire_flag)]
cat("overall CVICU/MICU descriptive:\n"); print(D[icu_type %in% c("CVICU","MICU"), .(n=.N, diu_pct=round(100*mean(diuretic_any),1), mort_pct=round(100*mean(hospital_expire_flag),1)), by=icu_type])
cat("by icu type Model 3 OR (diuretic_any):\n")
for (k in c("CVICU","MICU","CCU","SICU","TSICU","MICU/SICU","Neuro","Other")) {
  d <- D[icu_type==k];
  if (nrow(d) < 100) next
  fit <- tryCatch(glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=d, family=binomial), error=function(e) NULL)
  if (is.null(fit)) next
  b <- summary(fit)$coefficients["diuretic_any",]
  cat(sprintf("%-9s n=%5d deaths=%4d OR=%.3f (%.3f-%.3f)\n", k, nrow(d), sum(d$hospital_expire_flag), exp(b[1]), exp(b[1]-1.96*b[2]), exp(b[1]+1.96*b[2])))
}
