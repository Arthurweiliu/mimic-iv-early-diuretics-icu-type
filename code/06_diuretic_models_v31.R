# ============================================================
# MIMIC-IV v3.1: early loop diuretic use & hospital mortality in vasopressor-supported ICU patients
# Main analysis script (fast replication + fluid-balance interaction)
# ============================================================
.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table); library(MatchIt); library(survival)})
X <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_cohort.csv")
X[, male := as.integer(gender == "M")]
X[, age := as.numeric(anchor_age)]
cat("N=", nrow(X), " diuretic_any=", sum(X$diuretic_any), " hospital deaths=", sum(X$hospital_expire_flag), "\n")
cat("missingness:\n")
for (v in c("age","male","weight","apsiii","sapsii","sofa_first","charlson_comorbidity_index","wbc_max","input_48","output_48","fb48_mlkg","sepsis","v_dopa","v_epi","v_norepi","v_phenyl","v_vaso","v_dobu")) {
  cat(sprintf("%-30s %d\n", v, sum(is.na(X[[v]]))))
}
cat("gender table:\n"); print(table(X$gender, useNA="ifany"))
cat("hospital mortality by diuretic_any:\n"); print(table(X$diuretic_any, X$hospital_expire_flag))

# common covariates set
covs <- c("age","male","weight","charlson_comorbidity_index","sofa_first","apsiii","sapsii","wbc_max","sepsis","input_48","v_dopa","v_epi","v_norepi","v_phenyl","v_vaso","v_dobu")
D <- X[complete.cases(X[, ..covs]) & !is.na(X$hospital_expire_flag)]
cat("complete-case N=", nrow(D), " deaths=", sum(D$hospital_expire_flag), "\n")

fmt <- function(m, lab) {
  s <- summary(m)$coefficients
  b <- s["diuretic_any", ]
  data.table(model=lab, n=nobs(m), OR=exp(b[1]), lo=exp(b[1]-1.96*b[2]), hi=exp(b[1]+1.96*b[2]), p=b[4])
}
m1 <- glm(hospital_expire_flag ~ diuretic_any, data=D, family=binomial)
m2 <- glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index, data=D, family=binomial)
m3 <- glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D, family=binomial)
m4 <- glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + input_48, data=D, family=binomial)
m5 <- glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + input_48 + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu, data=D, family=binomial)
res <- rbind(fmt(m1,"Model 1 unadjusted"), fmt(m2,"Model 2 demographics+comorbidity"),
             fmt(m3,"Model 3 + severity/labs"), fmt(m4,"Model 4 + fluid intake"), fmt(m5,"Model 5 + vasopressor type"))
print(res); fwrite(res, "F:/openclaw_workspace/FB_DW_v31/diuretic_results_models_v31.csv")

# ---- fluid balance interaction (Shen's key finding) ----
D2 <- D[!is.na(fb48_mlkg) & !is.na(fb_positive)]
cat("\nFB interaction dataset N=", nrow(D2), "\n")
mi <- glm(hospital_expire_flag ~ diuretic_any * fb_positive + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + input_48 + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu, data=D2, family=binomial)
print(round(exp(cbind(OR=coef(mi), confint.default(mi))), 3))
for (fb in c(0,1)) {
  dd <- D2[fb_positive == fb]
  mm <- glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + input_48 + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu, data=dd, family=binomial)
  b <- summary(mm)$coefficients["diuretic_any", ]
  cat(sprintf("FB=%d n=%d deaths=%d OR=%.3f (%.3f-%.3f) p=%.3g\n", fb, nrow(dd), sum(dd$hospital_expire_flag), exp(b[1]), exp(b[1]-1.96*b[2]), exp(b[1]+1.96*b[2]), b[4]))
}

# ---- propensity score matching ----
ps_form <- diuretic_any ~ age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis
set.seed(20261215)
mm <- matchit(ps_form, data=D, method="nearest", ratio=1, caliper=0.05, distance="logit")
cat("\nPSM matched n=", sum(!is.na(mm$weights)), " pairs=", sum(mm$weights>0)/2, "\n")
md <- match.data(mm)
m_psm <- clogit(hospital_expire_flag ~ diuretic_any + strata(subclass), data=md)
b <- summary(m_psm)$coefficients["diuretic_any", ]
cat(sprintf("PSM conditional OR=%.3f (%.3f-%.3f) p=%.3g; deaths diu=%d/%d vs nodiu=%d/%d\n",
    exp(b[1]), exp(b[1]-1.96*b[3]), exp(b[1]+1.96*b[3]), b[5],
    sum(md$hospital_expire_flag[md$diuretic_any==1]), sum(md$diuretic_any==1),
    sum(md$hospital_expire_flag[md$diuretic_any==0]), sum(md$diuretic_any==0)))
cat("balance summary (matched):\n")
print(summary(mm)$sum.matched)
