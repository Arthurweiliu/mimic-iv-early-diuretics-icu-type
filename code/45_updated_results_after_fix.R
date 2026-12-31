# Final results after must-fix revisions: new-start exposure, baseline covariates (Model 3),
# conditional-logistic PSM, baseline-covariate IPTW/DR, secondary temporally ordered analysis.
.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table); library(MatchIt); library(survey); library(survival)})
X <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_cohort_uf.csv")
X[, male := as.integer(gender=="M")]; X[, age := as.numeric(anchor_age)]
covs <- c("age","male","weight","charlson_comorbidity_index","sofa_first","apsiii","sapsii","wbc_max","sepsis")
D <- X[complete.cases(X[, ..covs]) & !is.na(X$hospital_expire_flag)]
getor <- function(m, term="diuretic_any") { b <- summary(m)$coefficients[term,]; c(OR=exp(b[1]), lo=exp(b[1]-1.96*b[2]), hi=exp(b[1]+1.96*b[2]), p=b[4]) }
cat("D N=", nrow(D), " deaths=", sum(D$hospital_expire_flag), "\n")
fmls <- list(
  "Model 1" = hospital_expire_flag ~ diuretic_any,
  "Model 2" = hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index,
  "Model 3" = hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis,
  "Model 4" = hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + input_48,
  "Model 5" = hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + input_48 + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu)
for(nm in names(fmls)){ m <- glm(fmls[[nm]], data=D, family=binomial); z<-getor(m); cat(nm, sprintf("OR %.3f (%.3f-%.3f) p %.3g n=%d\n", z[1],z[2],z[3],z[4],nobs(m))) }
# PSM conditional
set.seed(20261215)
mm <- matchit(diuretic_any ~ age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D, method="nearest", ratio=1, caliper=0.05, distance="logit")
md <- match.data(mm); fit <- clogit(hospital_expire_flag ~ diuretic_any + strata(subclass), data=md); b <- summary(fit)$coefficients["diuretic_any",]
cat(sprintf("PSM n=%d pairs=%d unmatched_treated=%d OR=%.3f (%.3f-%.3f) p=%.3g\n", nrow(md), nrow(md)/2, sum(D$diuretic_any==1)-sum(md$diuretic_any==1), exp(b[1]), exp(b[1]-1.96*b[3]), exp(b[1]+1.96*b[3]), b[5]))
sm <- summary(mm)$sum.matched; cat("PSM max abs SMD=", round(max(abs(sm[,"Std. Mean Diff."]),na.rm=TRUE),3), "\n")
# IPTW
psi <- glm(diuretic_any ~ age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D, family=binomial)
D[, ps := fitted(psi)]; p1 <- mean(D$diuretic_any); D[, sw := fifelse(diuretic_any==1, p1/ps, (1-p1)/(1-ps))]; D[, sw := pmin(pmax(sw, quantile(sw,.01)), quantile(sw,.99))]
cat("IPTW ESS=", round(sum(D$sw)^2/sum(D$sw^2),1), " max weight=", round(max(D$sw),2), "\n")
des <- svydesign(ids=~1, weights=~sw, data=D)
m1 <- svyglm(hospital_expire_flag ~ diuretic_any, design=des, family=quasibinomial()); b<-summary(m1)$coefficients["diuretic_any",]; cat(sprintf("IPTW OR=%.3f (%.3f-%.3f) p=%.3g\n",exp(b[1]),exp(b[1]-1.96*b[2]),exp(b[1]+1.96*b[2]),b[4]))
m2 <- svyglm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, design=des, family=quasibinomial()); b<-summary(m2)$coefficients["diuretic_any",]; cat(sprintf("DR OR=%.3f (%.3f-%.3f) p=%.3g\n",exp(b[1]),exp(b[1]-1.96*b[2]),exp(b[1]+1.96*b[2]),b[4]))
# interaction (original 48h definition, baseline covariates)
D2 <- D[!is.na(fb_positive_uf)]
mi <- glm(hospital_expire_flag ~ diuretic_any * fb_positive_uf + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D2, family=binomial)
s<-summary(mi)$coefficients; print(round(s[grep("diuretic_any|fb_positive_uf", rownames(s)),],4))
b<-s["diuretic_any:fb_positive_uf",]; cat(sprintf("interaction OR=%.3f (%.3f-%.3f) p=%.4g\n", exp(b[1]), exp(b[1]-1.96*b[2]), exp(b[1]+1.96*b[2]), b[4]))
m0 <- glm(hospital_expire_flag ~ diuretic_any + fb_positive_uf + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D2, family=binomial)
cat("LR p=", signif(anova(m0,mi,test="LRT")$`Pr(>Chi)`[2],4), "\n")
for (fb in c(0,1)) { dd<-D2[fb_positive_uf==fb]; m<-glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=dd, family=binomial); z<-getor(m); cat(sprintf("FB=%d n=%d deaths=%d OR=%.3f (%.3f-%.3f)\n",fb,nrow(dd),sum(dd$hospital_expire_flag),z[1],z[2],z[3])) }
# CRRT exclude
mcr <- glm(hospital_expire_flag ~ diuretic_any * fb_positive_uf + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D2[uf48==0], family=binomial); scr<-summary(mcr)$coefficients
cat(sprintf("CRRT-excl n=%d inter_p=%.4g\n", nrow(D2[uf48==0]), scr["diuretic_any:fb_positive_uf",4]))
for (fb in c(0,1)) { dd<-D2[uf48==0 & fb_positive_uf==fb]; m<-glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=dd, family=binomial); z<-getor(m); cat(sprintf("CRRT-excl FB=%d n=%d OR=%.3f (%.3f-%.3f)\n",fb,nrow(dd),z[1],z[2],z[3])) }
# no UF
D2n <- D[!is.na(fb_positive)]
mn <- glm(hospital_expire_flag ~ diuretic_any * fb_positive + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D2n, family=binomial); sn<-summary(mn)$coefficients; cat(sprintf("noUF n=%d inter_p=%.4g\n", nrow(D2n), sn["diuretic_any:fb_positive",4]))
for (fb in c(0,1)) { dd<-D2n[fb_positive==fb]; m<-glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=dd, family=binomial); z<-getor(m); cat(sprintf("noUF FB=%d n=%d OR=%.3f (%.3f-%.3f)\n",fb,nrow(dd),z[1],z[2],z[3])) }
# 28d
m28main <- glm(death28 ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D, family=binomial); z<-getor(m28main); cat(sprintf("28d main OR=%.3f (%.3f-%.3f)\n",z[1],z[2],z[3]))
m28 <- glm(death28 ~ diuretic_any * fb_positive_uf + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D2, family=binomial); s28<-summary(m28)$coefficients; cat(sprintf("28d inter p=%.4g\n", s28["diuretic_any:fb_positive_uf",4]))
# IV only
D$diuretic_iv2 <- as.integer(D$diuretic_iv==1)
miv <- glm(hospital_expire_flag ~ diuretic_iv2 + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D, family=binomial); z<-getor(miv,"diuretic_iv2"); cat(sprintf("IV-only main OR=%.3f (%.3f-%.3f)\n",z[1],z[2],z[3]))
D2[, diuretic_iv2 := as.integer(diuretic_iv==1)]
mivi <- glm(hospital_expire_flag ~ diuretic_iv2 * fb_positive_uf + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D2, family=binomial); cat(sprintf("IV-only inter p=%.4g\n", summary(mivi)$coefficients["diuretic_iv2:fb_positive_uf",4]))
# S1/S2 (baseline covariates only)
Y <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_time_split.csv")
Y[, male := as.integer(gender=="M")]; Y[, age := as.numeric(anchor_age)]
D1 <- Y[complete.cases(Y[, ..covs]) & !is.na(Y$fb2448_kg) & !is.na(Y$fb24_48_pos)]
m1t <- glm(hospital_expire_flag ~ diu_pre * fb24_48_pos + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D1, family=binomial)
s1<-summary(m1t)$coefficients["diu_pre:fb24_48_pos",]; cat(sprintf("S1 n=%d inter p=%.4g\n",nrow(D1),s1[4]))
for (fb in c(0,1)) { dd<-D1[fb24_48_pos==fb]; m<-glm(hospital_expire_flag ~ diu_pre + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=dd, family=binomial); z<-getor(m,"diu_pre"); cat(sprintf("S1 FB24-48=%d n=%d OR=%.3f (%.3f-%.3f)\n",fb,nrow(dd),z[1],z[2],z[3])) }
D2t <- Y[diu_pre==0 & complete.cases(Y[, ..covs]) & !is.na(Y$fb019_kg) & !is.na(Y$fb0_24_pos)]
m2t <- glm(hospital_expire_flag ~ new_diu_post * fb0_24_pos + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D2t, family=binomial)
s2<-summary(m2t)$coefficients["new_diu_post:fb0_24_pos",]; cat(sprintf("S2 n=%d deaths=%d inter p=%.4g\n",nrow(D2t),sum(D2t$hospital_expire_flag),s2[4]))
m2main <- glm(hospital_expire_flag ~ new_diu_post + fb0_24_pos + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D2t, family=binomial); b<-summary(m2main)$coefficients["new_diu_post",]; cat(sprintf("S2 main OR=%.3f (%.3f-%.3f)\n", exp(b[1]), exp(b[1]-1.96*b[2]), exp(b[1]+1.96*b[2])))
for (fb in c(0,1)) { dd<-D2t[fb0_24_pos==fb]; m<-glm(hospital_expire_flag ~ new_diu_post + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=dd, family=binomial); z<-getor(m,"new_diu_post"); cat(sprintf("S2 FB0-24=%d n=%d OR=%.3f (%.3f-%.3f)\n",fb,nrow(dd),z[1],z[2],z[3])) }
# FB >5%
D5 <- D[!is.na(fb48_uf_mlkg) & fb48_uf_mlkg>50]
m5 <- glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D5, family=binomial)
z<-getor(m5); cat(sprintf("FB>5%% n=%d OR=%.3f (%.3f-%.3f)\n", nrow(D5), z[1],z[2],z[3]))
