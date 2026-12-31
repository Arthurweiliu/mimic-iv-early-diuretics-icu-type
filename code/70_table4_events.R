.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table)})
X <- readRDS("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_extra_2026-12-18.rds")
V <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_variants_2026-12-18.csv")
X <- merge(X, V[, .(stay_id, diuretic_orig, late_diu)], by="stay_id", all.x=TRUE)
X[, male := as.integer(gender=="M")]; X[, age := as.numeric(anchor_age)]
X[is.na(vent24), vent24 := 0]
X[, aki24 := as.integer(aki_stage_24h >= 1)]
X[, diabetes_any := as.integer(diabetes_without_cc == 1 | diabetes_with_cc == 1)]
X[, era_0812 := as.integer(approx_year <= 2012)]
covs <- c("age","male","weight","charlson_comorbidity_index","sofa_first","apsiii","sapsii","wbc_max","sepsis")
D <- X[complete.cases(X[, ..covs]) & !is.na(X$hospital_expire_flag)]
D2 <- D[!is.na(D$fb_positive_uf)]
cat("D", nrow(D), sum(D$hospital_expire_flag), "\n")
cat("D2", nrow(D2), sum(D2$hospital_expire_flag), "\n")
Dx <- D[complete.cases(D[, .(creatinine_max, mbp_mean, aki_stage_24h, vent24, icu_type, admission_type, pdx_cat, anchor_year_group)])]
cat("Dx", nrow(Dx), sum(Dx$hospital_expire_flag), "\n")
Dxl <- Dx[!is.na(lactate_max)]
cat("Dxl", nrow(Dxl), sum(Dxl$hospital_expire_flag), "\n")
cat("Dn excl late", nrow(D[!(diuretic_any==0 & late_diu==1)]), sum(D[!(diuretic_any==0 & late_diu==1)]$hospital_expire_flag), "\n")
Do <- X[complete.cases(X[, .(age, male, wbc_max, sofa_first, aki24, ich, htn, cad, diabetes_any, input_48, fb48_uf_mlkg, v_dopa, v_epi, v_norepi, v_phenyl, v_vaso, v_dobu)]) & !is.na(X$diuretic_orig) & !is.na(X$fb_positive_uf) & !is.na(X$hospital_expire_flag)]
cat("Do", nrow(Do), sum(Do$hospital_expire_flag), "\n")
D2012 <- D[era_0812==1]
cat("D2012", nrow(D2012), sum(D2012$hospital_expire_flag), "\n")
