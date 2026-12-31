.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
library(data.table)
X <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_time_split.csv")
X[, male := as.integer(gender=="M")]; X[, age := as.numeric(anchor_age)]
cat("N=", nrow(X), " diu_pre=", sum(X$diu_pre), " diu_post=", sum(X$diu_post),
    " new_diu_post=", sum(X$new_diu_post), "\n")
cat("missing fb019_kg=", sum(is.na(X$fb019_kg)), " missing fb2448_kg=", sum(is.na(X$fb2448_kg)), "\n")
covs <- c("age","male","weight","charlson_comorbidity_index","sofa_first","apsiii","sapsii","wbc_max","sepsis",
          "v_dopa","v_epi","v_norepi","v_phenyl","v_vaso","v_dobu")
# S1: exposure 0-24h, modifier FB 24-48h
D1 <- X[complete.cases(X[, ..covs]) & !is.na(X$fb2448_kg) & !is.na(X$fb24_48_pos) & !is.na(X$diu_pre)]
cat("\nS1 N=", nrow(D1), " deaths=", sum(D1$hospital_expire_flag), "\n")
m1 <- glm(hospital_expire_flag ~ diu_pre * fb24_48_pos + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + input_0_24 + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu, data=D1, family=binomial)
print(round(summary(m1)$coefficients[grep("diu_pre|fb24_48_pos", rownames(summary(m1)$coefficients)),],4))
for (fb in c(0,1)) {
  dd <- D1[fb24_48_pos==fb]
  mm <- glm(hospital_expire_flag ~ diu_pre + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + input_0_24 + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu, data=dd, family=binomial)
  b <- summary(mm)$coefficients["diu_pre",]
  cat(sprintf("S1 FB24-48=%d n=%d deaths=%d OR=%.3f (%.3f-%.3f) p=%.3g\n", fb, nrow(dd), sum(dd$hospital_expire_flag), exp(b[1]), exp(b[1]-1.96*b[2]), exp(b[1]+1.96*b[2]), b[4]))
}
# S2: baseline FB 0-24h, exposure 24-48h new user
D2 <- X[diu_pre==0 & complete.cases(X[, ..covs]) & !is.na(X$fb019_kg) & !is.na(X$fb0_24_pos)]
cat("\nS2 N=", nrow(D2), " deaths=", sum(D2$hospital_expire_flag), " new_post=", sum(D2$new_diu_post), "\n")
m2 <- glm(hospital_expire_flag ~ new_diu_post * fb0_24_pos + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + input_0_24 + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu, data=D2, family=binomial)
print(round(summary(m2)$coefficients[grep("new_diu_post|fb0_24_pos", rownames(summary(m2)$coefficients)),],4))
for (fb in c(0,1)) {
  dd <- D2[fb0_24_pos==fb]
  if (nrow(dd) > 10) {
    mm <- glm(hospital_expire_flag ~ new_diu_post + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + input_0_24 + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu, data=dd, family=binomial)
    b <- summary(mm)$coefficients["new_diu_post",]
    cat(sprintf("S2 FB0-24=%d n=%d deaths=%d OR=%.3f (%.3f-%.3f) p=%.3g\n", fb, nrow(dd), sum(dd$hospital_expire_flag), exp(b[1]), exp(b[1]-1.96*b[2]), exp(b[1]+1.96*b[2]), b[4]))
  }
}
