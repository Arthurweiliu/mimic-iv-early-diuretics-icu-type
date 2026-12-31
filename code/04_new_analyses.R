# 04_new_analyses.R — verify reviewer claims + run the analyses requested by adjudication
# (1) common OR, ICU-type interaction, standardised g-computation over ICU-type distribution
# (2) PS/IPTW/DR with ICU type included
# (4) included vs excluded comparisons; (5) lactate same-sample
.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table); library(survival); library(survey); library(MatchIt)})

OUT <- "F:/openclaw_workspace/Diuretic_ICUtype_v4/03_reanalysis"
dir.create(OUT, showWarnings=FALSE, recursive=TRUE)

X <- readRDS("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_extra_2026-12-18.rds")
setDT(X)
X[, male := as.integer(gender == "M")]
X[, age := as.numeric(anchor_age)]
X[is.na(vent24), vent24 := 0]
X[, aki24 := as.integer(aki_stage_24h >= 1)]

covs <- c("age","male","weight","charlson_comorbidity_index","sofa_first","apsiii","sapsii","wbc_max","sepsis")
D  <- X[complete.cases(X[, ..covs]) & !is.na(hospital_expire_flag)]
D2 <- D[!is.na(D$fb_positive_uf)]
cat("D n=", nrow(D), " deaths=", sum(D$hospital_expire_flag), " D2 n=", nrow(D2), "\n")

ORCI <- function(m, term) {
  s <- summary(m)$coefficients[term, ]
  sprintf("OR %.3f (%.3f-%.3f) p=%.4g", exp(s[1]), exp(s[1]-1.96*s[2]), exp(s[1]+1.96*s[2]), s[4])
}

cat("\n=== A1: Model 3, +ICU type, interaction ===\n")
m3 <- glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index +
            sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D, family=binomial)
cat("Model 3: ", ORCI(m3, "diuretic_any"), "\n")
m3i <- glm(hospital_expire_flag ~ diuretic_any + factor(icu_type) + age + male + weight + charlson_comorbidity_index +
             sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D, family=binomial)
cat("Model 3 + ICU type (common effect): ", ORCI(m3i, "diuretic_any"), "\n")
mint <- glm(hospital_expire_flag ~ diuretic_any * factor(icu_type) + age + male + weight + charlson_comorbidity_index +
              sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D, family=binomial)
cat("LRT interaction p: "); print(anova(m3i, mint, test="Chisq")$`Pr(>Chi)`[2])
print(anova(m3i, mint, test="Chisq"))
cat("\nStratum ORs (Model 3 with interaction):\n")
cf <- summary(mint)$coefficients
for (lvl in levels(factor(D$icu_type))) {
  if (lvl == levels(factor(D$icu_type))[1]) {
    cat(sprintf("  %-12s OR %.2f (%.2f-%.2f)\n", lvl, exp(cf["diuretic_any",1]),
                exp(cf["diuretic_any",1]-1.96*cf["diuretic_any",2]), exp(cf["diuretic_any",1]+1.96*cf["diuretic_any",2])))
  } else {
    k <- paste0("diuretic_any:factor(icu_type)", lvl)
    if (k %in% rownames(cf)) {
      b <- cf["diuretic_any",1] + cf[k,1]
      se <- sqrt(cf["diuretic_any",2]^2 + cf[k,2]^2 + 2*vcov(mint)["diuretic_any",k])
      cat(sprintf("  %-12s OR %.2f (%.2f-%.2f)\n", lvl, exp(b), exp(b-1.96*se), exp(b+1.96*se)))
    }
  }
}

cat("\n=== A1: g-computation standardised risks over ICU-type distribution ===\n")
D1 <- copy(D); D1[, diuretic_any := 1L]
D0 <- copy(D); D0[, diuretic_any := 0L]
p1 <- predict(mint, newdata=D1, type="response")
p0 <- predict(mint, newdata=D0, type="response")
r1 <- mean(p1); r0 <- mean(p0)
cat(sprintf("Standardised risk exposed %.4f, unexposed %.4f, RD %.4f, RR %.4f\n", r1, r0, r1-r0, r1/r0))
# bootstrap CI (cluster not needed; simple percentile)
set.seed(20261228)
B <- 200; rd <- rr <- numeric(B)
for (b in 1:B) {
  idx <- sample(nrow(D), replace=TRUE)
  db <- D[idx]
  mb <- glm(hospital_expire_flag ~ diuretic_any * factor(icu_type) + age + male + weight + charlson_comorbidity_index +
              sofa_first + apsiii + sapsii + wbc_max + sepsis, data=db, family=binomial)
  d1b <- copy(db); d1b[, diuretic_any := 1L]; d0b <- copy(db); d0b[, diuretic_any := 0L]
  pb1 <- mean(predict(mb, newdata=d1b, type="response")); pb0 <- mean(predict(mb, newdata=d0b, type="response"))
  rd[b] <- pb1-pb0; rr[b] <- pb1/pb0
}
cat(sprintf("Bootstrap 95%% CI RD %.4f to %.4f; RR %.4f to %.4f (valid %d)\n",
            quantile(rd,.025), quantile(rd,.975), quantile(rr,.025), quantile(rr,.975), sum(is.finite(rr))))

# E-value for RR (non-null = RR<1)
ev <- function(rr) { if (rr >= 1) rr + sqrt(rr*(rr-1)) else (1/rr) + sqrt((1/rr)*((1/rr)-1)) }
cat("E-value from standardised RR:", round(ev(r1/r0),3), "\n")

# 2x2 additive interaction: MICU or MICU/SICU vs CVICU, g-computation from a separate model restricted to those
sub <- D[icu_type %in% c("CVICU","MICU","MICU/SICU")]
sub[, medIcu := as.integer(icu_type != "CVICU")]
m2 <- glm(hospital_expire_flag ~ diuretic_any * medIcu + age + male + weight + charlson_comorbidity_index +
            sofa_first + apsiii + sapsii + wbc_max + sepsis, data=sub, family=binomial)
# standardised risks for 4 cells: mean covariate values
newd <- data.table(diuretic_any=c(0,1,0,1), medIcu=c(0,0,1,1))
for (v in c("age","male","weight","charlson_comorbidity_index","sofa_first","apsiii","sapsii","wbc_max","sepsis"))
  newd[[v]] <- mean(sub[[v]])
pr <- predict(m2, newdata=newd, type="response")
R00 <- pr[1]; R10 <- pr[2]; R01 <- pr[3]; R11 <- pr[4]
RERI <- (R11 - R10 - R01 + R00)
cat(sprintf("2x2 (medIcu=1) standardised risks %.4f %.4f %.4f %.4f; RERI %.4f\n", R00,R10,R01,R11,RERI))

cat("\n=== A2: PS/IPTW including ICU type ===\n")
psf <- diuretic_any ~ age + male + weight + charlson_comorbidity_index + sofa_first + apsiii +
         sapsii + wbc_max + sepsis + factor(icu_type)
ps <- glm(psf, data=D, family=binomial)
cat("PS model AUC:", round(as.numeric(pROC::auc(pROC::roc(D$diuretic_any, predict(ps, type="response"), silent=TRUE))), 3), "\n")
D[, ps := predict(ps, type="response")]
D[, logit_ps := qlogis(ps)]
set.seed(20261228)
mw <- matchit(psf, data=D, method="nearest", distance="glm", link="linear.logit",
              caliper=0.05, ratio=1, replace=FALSE)
md <- match.data(mw)
cat("MatchIt matched:", nrow(md), " patients; pairs:", nrow(md)/2, "\n")
summ <- summary(mw, un=FALSE)
cat("max SMD after matching (all vars):", round(max(abs(summ$sum.matched[,"Std. Mean Diff."])),3), "\n")
print(summ$sum.matched[, "Std. Mean Diff.", drop=FALSE])
cl <- clogit(hospital_expire_flag ~ diuretic_any + strata(subclass), data=md)
s <- summary(cl)$coefficients
cat(sprintf("PSM (ICU type in PS) OR %.3f (%.3f-%.3f) p=%.4g\n", exp(s[1]), exp(s[1]-1.96*s[3]), exp(s[1]+1.96*s[3]), s[5]))

# IPTW
ps0 <- glm(psf, data=D, family=binomial)$fitted.values
w <- ifelse(D$diuretic_any==1, ps0/(1-ps0), (1-ps0)/ps0)  # crude; better stabilised below
num <- lm(psf, data=D)  # not appropriate for binary
# use marginal prevalence for stabilised weights (standard)
pv <- mean(D$diuretic_any)
w_stab <- ifelse(D$diuretic_any==1, pv/ps0, (1-pv)/(1-ps0))
w_stab <- pmin(pmax(w_stab, quantile(w_stab,.01)), quantile(w_stab,.99))
D[, ipw := w_stab]
m_ipw <- glm(hospital_expire_flag ~ diuretic_any, data=D, family=binomial, weights=ipw)
s <- summary(m_ipw)$coefficients["diuretic_any", ]
cat(sprintf("IPTW (no covars) OR %.3f (%.3f-%.3f) p=%.4g ESS %.0f\n",
    exp(s[1]), exp(s[1]-1.96*s[2]), exp(s[1]+1.96*s[2]), s[4], sum(D$ipw)^2/sum(D$ipw^2)))
m_dr <- glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index +
              sofa_first + apsiii + sapsii + wbc_max + sepsis + factor(icu_type), data=D, family=binomial, weights=ipw)
s <- summary(m_dr)$coefficients; cat(sprintf("DR (IPTW + covars incl ICU type) OR %.3f (%.3f-%.3f) p=%.4g\n",
    exp(s["diuretic_any",1]), exp(s["diuretic_any",1]-1.96*s["diuretic_any",2]), exp(s["diuretic_any",1]+1.96*s["diuretic_any",2]), s["diuretic_any",4]))

cat("\n=== (4) included vs excluded from complete-case (D vs non-D) ===\n")
setDT(X); X[, inD := complete.cases(X[, ..covs]) & !is.na(hospital_expire_flag)]
cat("inD:", sum(X$inD), " excluded:", sum(!X$inD), "\n")
vars <- c("anchor_age","gender","weight","charlson_comorbidity_index","sofa_first","apsiii","sapsii","wbc_max","sepsis","hospital_expire_flag")
for (v in vars) {
  a <- X[inD == TRUE][[v]]; b <- X[inD == FALSE][[v]]
  num <- is.numeric(a) & is.numeric(b)
  if (num) cat(sprintf("%-28s incl %.2f  excl %.2f  (excl n=%d)\n", v, mean(a, na.rm=TRUE), mean(b, na.rm=TRUE), sum(!is.na(b))))
  else { cat(sprintf("%-28s incl M=%.2f  excl M=%.2f\n", v, mean(a=="M", na.rm=TRUE), mean(b=="M", na.rm=TRUE))) }
}

cat("\n=== (5) lactate same-sample ===\n")
Dl <- D[!is.na(lactate_max)]
cat("n=", nrow(Dl), " deaths=", sum(Dl$hospital_expire_flag), "\n")
mb <- glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index +
           sofa_first + apsiii + sapsii + wbc_max + sepsis, data=Dl, family=binomial)
cat("baseline Model3 on lactate sample: ", ORCI(mb, "diuretic_any"), "\n")
me <- glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index +
           sofa_first + apsiii + sapsii + wbc_max + sepsis + creatinine_max + factor(aki_stage_24h) + mbp_mean +
           vent24 + factor(icu_type) + factor(admission_type) + factor(pdx_cat) + anchor_year_group + lactate_max,
          data=Dl, family=binomial)
cat("extended with lactate: ", ORCI(me, "diuretic_any"), "\n")
cat("\nDONE\n")
writeLines(capture.output(sessionInfo()), file.path(OUT, "sessionInfo_04.txt"))
