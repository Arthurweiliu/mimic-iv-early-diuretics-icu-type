.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table); library(MatchIt)})
X <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_cohort_uf.csv")
X[, male := as.integer(gender=="M")]; X[, age := as.numeric(anchor_age)]
covs <- c("age","male","weight","charlson_comorbidity_index","sofa_first","apsiii","sapsii","wbc_max","sepsis","input_48","v_dopa","v_epi","v_norepi","v_phenyl","v_vaso","v_dobu")
D <- X[complete.cases(X[, ..covs]) & !is.na(X$hospital_expire_flag)]
cat("D=", nrow(D), "\n")
get_or <- function(m, term="diuretic_any") { b <- summary(m)$coefficients[term,]; c(OR=exp(b[1]), lo=exp(b[1]-1.96*b[2]), hi=exp(b[1]+1.96*b[2]), p=b[4]) }
# 28-day main models
if ("death28" %in% names(D)) {
  cat("death28 events=", sum(D$death28), "\n")
  m <- glm(death28 ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + input_48 + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu, data=D, family=binomial)
  print(round(get_or(m),3))
  D2 <- D[!is.na(fb48_uf_mlkg) & !is.na(fb_positive_uf)]
  mi <- glm(death28 ~ diuretic_any * fb_positive_uf + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + input_48 + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu, data=D2, family=binomial)
  print(round(summary(mi)$coefficients[grep("diuretic_any|fb_positive_uf", rownames(summary(mi)$coefficients)),],4))
  for (fb in c(0,1)) {
    dd <- D2[fb_positive_uf==fb]
    mm <- glm(death28 ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + input_48 + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu, data=dd, family=binomial)
    cat(sprintf("death28 FB_uf=%d n=%d deaths=%d OR=%.3f p=%.3g\n", fb, nrow(dd), sum(dd$death28), get_or(mm)[1], get_or(mm)[4]))
  }
}
# IV-only exposure sensitivity
D$diuretic_iv2 <- as.integer(D$diuretic_iv == 1)
m <- glm(hospital_expire_flag ~ diuretic_iv2 + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + input_48 + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu, data=D, family=binomial)
cat("IV-only main OR:"); print(round(get_or(m, "diuretic_iv2"),3))
D2 <- D[!is.na(fb48_uf_mlkg) & !is.na(fb_positive_uf)]
mi <- glm(hospital_expire_flag ~ diuretic_iv2 * fb_positive_uf + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + input_48 + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu, data=D2, family=binomial)
print(round(summary(mi)$coefficients[grep("diuretic_iv2|fb_positive_uf", rownames(summary(mi)$coefficients)),],4))
# MatchIt balance
ps_form <- diuretic_any ~ age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + input_48 + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu
set.seed(20261215)
mm <- matchit(ps_form, data=D, method="nearest", ratio=1, caliper=0.05, distance="logit")
sm <- summary(mm)
cat("names(summary):", paste(names(sm), collapse=", "), "\n")
cat("names(sum.matched):", paste(names(sm$sum.matched), collapse=", "), "\n")
print(head(sm$sum.matched, 20))
