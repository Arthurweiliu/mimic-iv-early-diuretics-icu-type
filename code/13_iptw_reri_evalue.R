# IPTW/doubly robust + additive interaction (RERI) + E-value — must-fix version
# Baseline covariates only (Model 3); E-value uses square-root OR approximation for common outcome.
.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table); library(survey)})
X <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_cohort_uf.csv")
X[, male := as.integer(gender=="M")]; X[, age := as.numeric(anchor_age)]
covs <- c("age","male","weight","charlson_comorbidity_index","sofa_first","apsiii","sapsii","wbc_max","sepsis")
D <- X[complete.cases(X[, ..covs]) & !is.na(X$hospital_expire_flag)]
cat("D=", nrow(D), " deaths=", sum(D$hospital_expire_flag), "\n")
psi <- glm(diuretic_any ~ age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D, family=binomial)
D[, ps := fitted(psi)]
p1 <- mean(D$diuretic_any)
D[, sw := fifelse(diuretic_any==1, p1/ps, (1-p1)/(1-ps))]
lo <- quantile(D$sw, .01); hi <- quantile(D$sw, .99)
D[, sw_trim := pmin(pmax(sw, lo), hi)]
cat("PS overlap: min/max ps=", round(range(D$ps),4), " weights: mean=", round(mean(D$sw_trim),3), " max=", round(max(D$sw_trim),2), "\n")
smd <- function(v) { a <- D$diuretic_any==1; x1 <- D[[v]][a]; x0 <- D[[v]][!a]; w1 <- D$sw_trim[a]; w0 <- D$sw_trim[!a];
  m1 <- weighted.mean(x1,w1); m0 <- weighted.mean(x0,w0); s1 <- sqrt(sum(w1*(x1-m1)^2)/sum(w1)); s0 <- sqrt(sum(w0*(x0-m0)^2)/sum(w0));
  (m1-m0)/sqrt((s1^2+s0^2)/2) }
smds <- sapply(covs, smd); cat("weighted SMD max abs=", round(max(abs(smds)),3), " vars >0.1:", paste(names(smds)[abs(smds)>0.1], collapse=","), "\n")
print(round(smds,3))
des <- svydesign(ids=~1, weights=~sw_trim, data=D)
m <- svyglm(hospital_expire_flag ~ diuretic_any, design=des, family=quasibinomial())
b <- summary(m)$coefficients["diuretic_any",]
cat(sprintf("IPTW OR=%.3f (%.3f-%.3f) p=%.3g\n", exp(b[1]), exp(b[1]-1.96*b[2]), exp(b[1]+1.96*b[2]), b[4]))
m_dr <- svyglm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, design=des, family=quasibinomial())
b <- summary(m_dr)$coefficients["diuretic_any",]
cat(sprintf("Doubly robust OR=%.3f (%.3f-%.3f) p=%.3g\n", exp(b[1]), exp(b[1]-1.96*b[2]), exp(b[1]+1.96*b[2]), b[4]))
# RERI from interaction model (baseline covariates; kept for audit, not in main manuscript)
D2 <- D[!is.na(fb_positive_uf)]
m_int <- glm(hospital_expire_flag ~ diuretic_any * fb_positive_uf + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D2, family=binomial)
s <- summary(m_int)$coefficients
b1 <- s["diuretic_any",1]; b2 <- s["fb_positive_uf",1]; b3 <- s["diuretic_any:fb_positive_uf",1]
V <- vcov(m_int)[c("diuretic_any","fb_positive_uf","diuretic_any:fb_positive_uf"), c("diuretic_any","fb_positive_uf","diuretic_any:fb_positive_uf")]
or11 <- exp(b1+b2+b3); or10 <- exp(b1); or01 <- exp(b2)
reri <- or11 - or10 - or01 + 1
g <- c(or11-or10, or11-or01, or11)
se <- sqrt(as.numeric(t(g) %*% V %*% g))
cat(sprintf("RERI=%.3f (95%% CI %.3f to %.3f); OR11=%.3f OR10=%.3f OR01=%.3f\n", reri, reri-1.96*se, reri+1.96*se, or11, or10, or01))
cat(sprintf("AP=%.3f\n", reri/or11))
# E-value: primary Model 3 OR; square-root approximation for common outcome
m_main <- glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D, family=binomial)
b <- summary(m_main)$coefficients["diuretic_any",]
or_main <- exp(b[1]); lo_main <- exp(b[1]-1.96*b[2]); hi_main <- exp(b[1]+1.96*b[2])
cat(sprintf("Primary Model 3 OR=%.3f (%.3f-%.3f)\n", or_main, lo_main, hi_main))
ev <- function(or) { rr <- sqrt(or); if (rr < 1) rr <- 1/rr; rr + sqrt(rr*(rr-1)) }
or_bound <- if (or_main < 1) hi_main else lo_main
cat("E-value (square-root OR approximation, common outcome) for primary OR:", round(ev(or_main),2), " CI bound:", round(ev(or_bound),2), "\n")
