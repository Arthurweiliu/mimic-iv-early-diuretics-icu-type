.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
library(data.table)
X <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_cohort_uf.csv")
X[, male := as.integer(gender=="M")]; X[, age := as.numeric(anchor_age)]
covs <- c("age","male","weight","charlson_comorbidity_index","sofa_first","apsiii","sapsii","wbc_max","sepsis","input_48","v_dopa","v_epi","v_norepi","v_phenyl","v_vaso","v_dobu")
D <- X[complete.cases(X[, ..covs]) & !is.na(X$hospital_expire_flag)]
# IPTW ESS
psi <- glm(diuretic_any ~ age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + input_48 + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu, data=D, family=binomial)
D[, ps := fitted(psi)]; p1 <- mean(D$diuretic_any)
D[, sw := fifelse(diuretic_any==1, p1/ps, (1-p1)/(1-ps))]
D[, sw := pmin(pmax(sw, quantile(sw,.01)), quantile(sw,.99))]
cat("IPTW ESS=", round(sum(D$sw)^2/sum(D$sw^2),1), " n=", nrow(D), "\n")
# S2 main effect
Y <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_time_split.csv")
Y[, male := as.integer(gender=="M")]; Y[, age := as.numeric(anchor_age)]
covs2 <- c("age","male","weight","charlson_comorbidity_index","sofa_first","apsiii","sapsii","wbc_max","sepsis","v_dopa","v_epi","v_norepi","v_phenyl","v_vaso","v_dobu")
D2 <- Y[diu_pre==0 & complete.cases(Y[, ..covs2]) & !is.na(Y$fb019_kg) & !is.na(Y$fb0_24_pos)]
m <- glm(hospital_expire_flag ~ new_diu_post + fb0_24_pos + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + input_0_24 + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu, data=D2, family=binomial)
b <- summary(m)$coefficients["new_diu_post",]
cat(sprintf("S2 main new_post OR=%.3f (%.3f-%.3f) p=%.3g; N=%d deaths=%d new=%d\n", exp(b[1]), exp(b[1]-1.96*b[2]), exp(b[1]+1.96*b[2]), b[4], nrow(D2), sum(D2$hospital_expire_flag), sum(D2$new_diu_post)))
