.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table); library(survival)})
X <- readRDS("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_extra_2026-12-18.rds")
X[, male := as.integer(gender=="M")]; X[, age := as.numeric(anchor_age)]
X[is.na(vent24), vent24 := 0]
covs <- c("age","male","weight","charlson_comorbidity_index","sofa_first","apsiii","sapsii","wbc_max","sepsis")
D <- X[complete.cases(X[, ..covs]) & !is.na(X$hospital_expire_flag)]
D2 <- D[!is.na(D$fb_positive_uf)]
f0 <- hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis
getor <- function(m) { b<-summary(m)$coefficients["diuretic_any",]; c(exp(b[1]), exp(b[1]-1.96*b[2]), exp(b[1]+1.96*b[2])) }

cat("=== ICU type ===\n")
print(D[, .(n=.N, diuretic_pct=round(100*mean(diuretic_any),1), mort=round(100*mean(hospital_expire_flag),1)), by=icu_type][order(-n)])
m_icu <- glm(update(f0, . ~ . + icu_type), data=D, family=binomial)
cat("base + icu_type only: OR", sprintf("%.3f (%.3f-%.3f)", getor(m_icu)[1], getor(m_icu)[2], getor(m_icu)[3]), "\n")
print(round(exp(coef(summary(m_icu))[grep("^icu_type", rownames(summary(m_icu)$coefficients)),,drop=FALSE][,1,drop=FALSE]),2))
print(round(summary(m_icu)$coefficients[grep("^icu_type", rownames(summary(m_icu)$coefficients)), 4, drop=FALSE], 4))

# without 'Other'/'Neuro' small categories
Dsmall <- D[!icu_type %in% c("Other","Neuro")]
m_icu2 <- glm(update(f0, . ~ . + icu_type), data=Dsmall, family=binomial)
cat("base + icu_type (excl Other/Neuro): OR", sprintf("%.3f (%.3f-%.3f)", getor(m_icu2)[1], getor(m_icu2)[2], getor(m_icu2)[3]), " n=", nrow(Dsmall), "\n")

cat("\n=== competing risk with dischtime ===\n")
S <- copy(D)
S[, t_death := as.numeric(difftime(deathtime, intime + 48*3600, units="days"))]
S[, t_disch := as.numeric(difftime(dischtime, intime + 48*3600, units="days"))]
cat("t_disch < 0: ", sum(S$t_disch < 0, na.rm=TRUE), "  t_death<0:", sum(S$t_death<0,na.rm=TRUE), "\n")
S[, t_event := pmax(0.01, fifelse(hospital_expire_flag==1, fifelse(is.na(t_death), t_disch, t_death), t_disch))]
S[, status := fifelse(hospital_expire_flag==1, 1L, 2L)]  # 1 death, 2 discharge
cat("summary t_event:\n"); print(summary(S$t_event))
cs <- coxph(Surv(t_event, status==1) ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=S)
s <- summary(cs)$coefficients["diuretic_any",]; cat(sprintf("Cox cause-specific HR %.3f (%.3f-%.3f) p=%.3g\n", exp(s[1]), exp(s[1]-1.96*s[3]), exp(s[1]+1.96*s[3]), s[5]))
if (requireNamespace("cmprsk", quietly=TRUE)) {
  library(cmprsk)
  Xcov <- model.matrix(~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=S)[,-1]
  fg <- crr(ftime=S$t_event, fstatus=S$status, cov1=Xcov, failcode=1, cencode=0)
  ss <- summary(fg)$coef["diuretic_any",]
  cat(sprintf("Fine-Gray sHR %.3f (%.3f-%.3f) p=%.3g\n", exp(ss[1]), exp(ss[1]-1.96*ss[3]), exp(ss[1]+1.96*ss[3]), ss[5]))
}
cat("Cox interaction:\n")
cs_int <- coxph(Surv(t_event, status==1) ~ diuretic_any * fb_positive_uf + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=S)
s <- summary(cs_int)$coefficients["diuretic_any:fb_positive_uf",]; cat(sprintf("  HR %.3f (%.3f-%.3f) p=%.3g\n", exp(s[1]), exp(s[1]-1.96*s[3]), exp(s[1]+1.96*s[3]), s[5]))

cat("\n=== standardized risks bootstrap (B=500) ===\n")
m_int <- glm(hospital_expire_flag ~ diuretic_any * fb_positive_uf + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D2, family=binomial)
gcomp <- function(dd, fit) {
  base <- dd[, .(age, male, weight, charlson_comorbidity_index, sofa_first, apsiii, sapsii, wbc_max, sepsis)]
  r <- function(d, f) { nd <- cbind(base, data.table(diuretic_any=d, fb_positive_uf=f)); mean(predict(fit, newdata=nd, type="response")) }
  c(r00=r(0,0), r10=r(1,0), r01=r(0,1), r11=r(1,1))
}
g <- gcomp(D2, m_int)
rr10 <- g["r10"]/g["r00"]; rr01 <- g["r01"]/g["r00"]; rr11 <- g["r11"]/g["r00"]
cat(sprintf("R00=%.4f R10=%.4f R01=%.4f R11=%.4f\n", g[1],g[2],g[3],g[4]))
cat(sprintf("RD_neg=%.4f RD_pos=%.4f RR_neg=%.3f RR_pos=%.3f RERI=%.3f AP=%.3f\n", g[2]-g[1], g[4]-g[3], rr10, rr01, rr11-rr10-rr01+1, (rr11-rr10-rr01+1)/rr11))
set.seed(20261218); B <- 500
bs <- matrix(NA_real_, B, 6)
for (b in 1:B) {
  db <- D2[sample(.N, .N, replace=TRUE)]
  fb <- tryCatch(glm(hospital_expire_flag ~ diuretic_any * fb_positive_uf + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=db, family=binomial), error=function(e) NULL)
  if (is.null(fb)) next
  gg <- tryCatch(gcomp(db, fb), error=function(e) NULL); if (is.null(gg)) next
  r10 <- gg["r10"]/gg["r00"]; r01 <- gg["r01"]/gg["r00"]; r11 <- gg["r11"]/gg["r00"]
  bs[b,] <- c(gg["r10"]-gg["r00"], gg["r11"]-gg["r01"], r10, r01, r11-r10-r01+1, (r11-r10-r01+1)/r11)
}
bs <- bs[complete.cases(bs),,drop=FALSE]
cat("valid boot:", nrow(bs), "\n")
nm <- c("RD_neg","RD_pos","RR_neg","RR_pos","RERI","AP")
for (i in 1:6) cat(sprintf("%s 95%% CI %.4f to %.4f\n", nm[i], quantile(bs[,i], .025), quantile(bs[,i], .975)))
