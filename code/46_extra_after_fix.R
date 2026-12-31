.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
library(data.table)
X <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_cohort_uf.csv")
X[, male := as.integer(gender=="M")]; X[, age := as.numeric(anchor_age)]
covs <- c("age","male","weight","charlson_comorbidity_index","sofa_first","apsiii","sapsii","wbc_max","sepsis")
D <- X[complete.cases(X[, ..covs]) & !is.na(X$hospital_expire_flag)]
getor <- function(m, term="diuretic_any") { b<-summary(m)$coefficients[term,]; c(OR=exp(b[1]),lo=exp(b[1]-1.96*b[2]),hi=exp(b[1]+1.96*b[2]),p=b[4]) }
D2 <- D[!is.na(fb_positive_uf)]
m <- glm(hospital_expire_flag ~ diuretic_any * fb_positive_uf + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D2, family=binomial)
s <- summary(m)$coefficients; b<-s["diuretic_any:fb_positive_uf",]
cat(sprintf("interaction OR=%.3f (%.3f-%.3f), p=%.4g\n", exp(b[1]), exp(b[1]-1.96*b[2]), exp(b[1]+1.96*b[2]), b[4]))
m0 <- glm(hospital_expire_flag ~ diuretic_any + fb_positive_uf + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D2, family=binomial)
cat("LR p=", signif(anova(m0,m,test="LRT")$`Pr(>Chi)`[2],4), "\n")
# no-UF
D2n <- D[!is.na(fb_positive)]
mn <- glm(hospital_expire_flag ~ diuretic_any * fb_positive + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D2n, family=binomial)
for(fb in c(0,1)){dd<-D2n[fb_positive==fb]; mm<-glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=dd, family=binomial); z<-getor(mm); cat(sprintf("noUF FB=%d n=%d deaths=%d OR=%.3f (%.3f-%.3f)\n",fb,nrow(dd),sum(dd$hospital_expire_flag),z[1],z[2],z[3]))}
# FB >5%
D5 <- D[!is.na(fb48_uf_mlkg) & fb48_uf_mlkg>50]
m5 <- glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D5, family=binomial)
z<-getor(m5); cat(sprintf("FB>5%% n=%d OR=%.3f (%.3f-%.3f)\n", nrow(D5), z[1],z[2],z[3]))
# 28-day interaction (secondary)
m28 <- glm(death28 ~ diuretic_any * fb_positive_uf + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D2, family=binomial)
cat(sprintf("28d interaction p=%.4g\n", summary(m28)$coefficients["diuretic_any:fb_positive_uf",4]))
