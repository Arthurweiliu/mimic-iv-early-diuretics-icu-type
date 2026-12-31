.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages(library(data.table))
X <- readRDS("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_extra_2026-12-18.rds")
X[, male := as.integer(gender=="M")]; X[, age := as.numeric(anchor_age)]
covs <- c("age","male","weight","charlson_comorbidity_index","sofa_first","apsiii","sapsii","wbc_max","sepsis")
D <- X[complete.cases(X[, ..covs]) & !is.na(X$hospital_expire_flag)]
D[, icu_type := factor(icu_type)]
m0 <- glm(hospital_expire_flag ~ diuretic_any + icu_type + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D, family=binomial)
m1 <- glm(hospital_expire_flag ~ diuretic_any * icu_type + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D, family=binomial)
cat("LRT p for diuretic x icu_type interaction: ", signif(anova(m0, m1, test="LRT")$`Pr(>Chi)`[2], 4), "\n")
cat("n=", nrow(D), " events=", sum(D$hospital_expire_flag), "\n")
# Also within CVICU adjusted: model 3
for (k in c("CVICU","MICU","CCU","SICU","TSICU","MICU/SICU")) { d<-D[icu_type==k]; f<-glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=d, family=binomial); b<-summary(f)$coefficients["diuretic_any",]; cat(sprintf("%s n=%d deaths=%d OR %.3f (%.3f-%.3f)\n", k, nrow(d), sum(d$hospital_expire_flag), exp(b[1]), exp(b[1]-1.96*b[2]), exp(b[1]+1.96*b[2]))) }
# also S2 within ICU? skip
