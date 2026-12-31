.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table)})
X <- readRDS("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_extra_2026-12-18.rds")
X[, male := as.integer(gender=="M")]; X[, age := as.numeric(anchor_age)]
covs <- c("age","male","weight","charlson_comorbidity_index","sofa_first","apsiii","sapsii","wbc_max","sepsis")
D <- X[complete.cases(X[, ..covs]) & !is.na(X$hospital_expire_flag)]
D2 <- D[!is.na(D$fb_positive_uf)]
ORCI <- function(m, term) { s <- summary(m)$coefficients[term,]; sprintf("OR %.3f (%.3f-%.3f) p=%.4g", exp(s[1]), exp(s[1]-1.96*s[2]), exp(s[1]+1.96*s[2]), s[4]) }
mi <- glm(hospital_expire_flag ~ diuretic_any * fb_positive_uf + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + icu_type, data=D2, family=binomial)
cat("interaction + icu_type: ", ORCI(mi, "diuretic_any:fb_positive_uf"), "\n")
Y <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_time_split.csv")
Y[, male := as.integer(gender=="M")]; Y[, age := as.numeric(anchor_age)]
ii <- merge(Y, X[, .(stay_id, icu_type)], by="stay_id", all.x=TRUE)
D2t <- ii[diu_pre==0 & complete.cases(ii[, ..covs]) & !is.na(ii$icu_type) & !is.na(ii$fb019_kg) & !is.na(ii$fb0_24_pos)]
m2t <- glm(hospital_expire_flag ~ new_diu_post * fb0_24_pos + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + icu_type, data=D2t, family=binomial)
cat("S2 + icu_type: ", ORCI(m2t, "new_diu_post:fb0_24_pos"), " n=", nrow(D2t), "\n")
