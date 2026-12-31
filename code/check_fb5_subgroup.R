.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
library(data.table)
X <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_cohort_uf.csv")
X[, male := as.integer(gender=="M")]; X[, age := as.numeric(anchor_age)]
covs <- c("age","male","weight","charlson_comorbidity_index","sofa_first","apsiii","sapsii","wbc_max","sepsis","input_48","v_dopa","v_epi","v_norepi","v_phenyl","v_vaso","v_dobu")
D <- X[complete.cases(X[, ..covs]) & !is.na(X$fb48_uf_mlkg)]
D[, fb5 := as.integer(fb48_uf_mlkg > 50)]
cat("FB>5% body weight n=", sum(D$fb5==1), " deaths=", sum(D$hospital_expire_flag[D$fb5==1]), "\n")
m <- glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + input_48 + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu, data=D[fb5==1], family=binomial)
b <- summary(m)$coefficients["diuretic_any",]
cat(sprintf("FB>5%% OR=%.3f (%.3f-%.3f) p=%.3g\n", exp(b[1]), exp(b[1]-1.96*b[2]), exp(b[1]+1.96*b[2]), b[4]))
cat("FB>5% mortality diuretic:", sum(D$hospital_expire_flag[D$fb5==1 & D$diuretic_any==1]), "/", sum(D$fb5==1 & D$diuretic_any==1),
    " no:", sum(D$hospital_expire_flag[D$fb5==1 & D$diuretic_any==0]), "/", sum(D$fb5==1 & D$diuretic_any==0), "\n")
