.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
library(data.table)
X <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_cohort.csv")
X[, male := as.integer(gender == "M")]
X[, age := as.numeric(anchor_age)]
covs <- c("age","male","weight","charlson_comorbidity_index","sofa_first","apsiii","sapsii","wbc_max","sepsis","input_48","v_dopa","v_epi","v_norepi","v_phenyl","v_vaso","v_dobu")
D <- X[complete.cases(X[, ..covs]) & !is.na(X$fb48_mlkg) & !is.na(X$fb_positive)]
cat("D N=", nrow(D), " deaths=", sum(D$hospital_expire_flag), "\n")
f <- hospital_expire_flag ~ diuretic_any * fb_positive + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + input_48 + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu
m <- glm(f, data=D, family=binomial)
s <- summary(m)$coefficients
print(round(s[grep("diuretic_any|fb_positive", rownames(s)), ], 4))
# LR test for interaction
m0 <- glm(hospital_expire_flag ~ diuretic_any + fb_positive + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + input_48 + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu, data=D, family=binomial)
a <- anova(m0, m, test="LRT"); print(a)
# diuretic prescriptions only (not IV) sensitivity
f2 <- hospital_expire_flag ~ diuretic * fb_positive + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + input_48 + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu
m2 <- glm(f2, data=D, family=binomial); print(round(summary(m2)$coefficients[grep("diuretic|fb_positive", rownames(summary(m2)$coefficients)), ], 4))
