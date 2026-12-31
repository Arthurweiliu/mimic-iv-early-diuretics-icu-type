# Assemble Table 2 (association) and Table 3 (interaction) — post-mustfix version
# Primary covariates: strictly baseline demographics + first-day severity (Model 3).
# PSM and IPTW/DR use these baseline covariates; PSM inference uses conditional logistic regression.
.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table); library(MatchIt); library(survey); library(survival)})
X <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_cohort_uf.csv")
X[, male := as.integer(gender=="M")]; X[, age := as.numeric(anchor_age)]
covs <- c("age","male","weight","charlson_comorbidity_index","sofa_first","apsiii","sapsii","wbc_max","sepsis")
D <- X[complete.cases(X[, ..covs]) & !is.na(X$hospital_expire_flag)]
getor <- function(m, term="diuretic_any") { b <- summary(m)$coefficients[term,]; c(OR=exp(b[1]), lo=exp(b[1]-1.96*b[2]), hi=exp(b[1]+1.96*b[2]), p=b[4]) }
fmls <- list(
  "Model 1: unadjusted" = hospital_expire_flag ~ diuretic_any,
  "Model 2: demographics + Charlson" = hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index,
  "Model 3: baseline (primary)" = hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis,
  "Model 4: + 48-h fluid intake (sensitivity)" = hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + input_48,
  "Model 5: + vasopressor type (sensitivity)" = hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + input_48 + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu
)
T2 <- rbindlist(lapply(names(fmls), function(nm) { m <- glm(fmls[[nm]], data=D, family=binomial); z <- getor(m); data.table(analysis=nm, n=nobs(m), OR=round(z[1],3), lo=round(z[2],3), hi=round(z[3],3), p=signif(z[4],3)) }))
# PSM (baseline covariates only); conditional logistic for matched pairs
set.seed(20261215)
mm <- matchit(diuretic_any ~ age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D, method="nearest", ratio=1, caliper=0.05, distance="logit")
md <- match.data(mm)
fit_cl <- clogit(hospital_expire_flag ~ diuretic_any + strata(subclass), data=md)
b <- summary(fit_cl)$coefficients["diuretic_any",]
T2 <- rbind(T2, data.table(analysis="PSM (matched, conditional)", n=nrow(md), OR=round(exp(b[1]),3), lo=round(exp(b[1]-1.96*b[3]),3), hi=round(exp(b[1]+1.96*b[3]),3), p=signif(b[5],3)))
# IPTW (baseline covariates only)
psi <- glm(diuretic_any ~ age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D, family=binomial)
D[, ps := fitted(psi)]; p1 <- mean(D$diuretic_any)
D[, sw := fifelse(diuretic_any==1, p1/ps, (1-p1)/(1-ps))]; D[, sw := pmin(pmax(sw, quantile(sw,.01)), quantile(sw,.99))]
des <- svydesign(ids=~1, weights=~sw, data=D)
m1 <- svyglm(hospital_expire_flag ~ diuretic_any, design=des, family=quasibinomial()); b <- summary(m1)$coefficients["diuretic_any",]
T2 <- rbind(T2, data.table(analysis="IPTW", n=nrow(D), OR=round(exp(b[1]),3), lo=round(exp(b[1]-1.96*b[2]),3), hi=round(exp(b[1]+1.96*b[2]),3), p=signif(b[4],3)))
m2 <- svyglm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, design=des, family=quasibinomial()); b <- summary(m2)$coefficients["diuretic_any",]
T2 <- rbind(T2, data.table(analysis="IPTW + covariates (doubly robust)", n=nrow(D), OR=round(exp(b[1]),3), lo=round(exp(b[1]-1.96*b[2]),3), hi=round(exp(b[1]+1.96*b[2]),3), p=signif(b[4],3)))
fwrite(T2, "F:/openclaw_workspace/FB_DW_v31/Table2_association_v2.csv")
cat("Table 2:\n"); print(T2)
cat("PSM matched n=", nrow(md), " pairs=", nrow(md)/2, " treated unmatched=", sum(D$diuretic_any==1) - sum(md$diuretic_any==1), "\n")

# Interaction table (baseline covariates)
D2 <- D[!is.na(fb_positive_uf)]
fint <- hospital_expire_flag ~ diuretic_any * fb_positive_uf + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis
mi <- glm(fint, data=D2, family=binomial); s <- summary(mi)$coefficients
inter_p <- s["diuretic_any:fb_positive_uf",4]
sub <- lapply(c(0,1), function(fb) { dd <- D2[fb_positive_uf==fb]; m <- glm(update(fint, . ~ . - diuretic_any:fb_positive_uf), data=dd, family=binomial); z <- getor(m); data.table(stratum=paste0("FB", ifelse(fb==0,"<0","≥0")), n=nrow(dd), deaths=sum(dd$hospital_expire_flag), OR=round(z[1],3), lo=round(z[2],3), hi=round(z[3],3), p=signif(z[4],3)) })
T3 <- rbindlist(sub); T3[, interaction_p := signif(inter_p,3)]
fwrite(T3, "F:/openclaw_workspace/FB_DW_v31/Table3_interaction_v2.csv")
cat("Table 3:\n"); print(T3); cat("interaction p=", signif(inter_p,3), "\n")
# interaction-model stratum ORs for reference
co <- coef(mi); V <- vcov(mi)
cat(sprintf("interaction-model OR FB<0=%.3f (%.3f-%.3f); FB>=0=%.3f (%.3f-%.3f)\n",
  exp(co["diuretic_any"]), exp(co["diuretic_any"]-1.96*sqrt(V["diuretic_any","diuretic_any"])), exp(co["diuretic_any"]+1.96*sqrt(V["diuretic_any","diuretic_any"])),
  exp(co["diuretic_any"]+co["diuretic_any:fb_positive_uf"]),
  exp(co["diuretic_any"]+co["diuretic_any:fb_positive_uf"]-1.96*sqrt(V["diuretic_any","diuretic_any"]+V["diuretic_any:fb_positive_uf","diuretic_any:fb_positive_uf"]+2*V["diuretic_any","diuretic_any:fb_positive_uf"])),
  exp(co["diuretic_any"]+co["diuretic_any:fb_positive_uf"]+1.96*sqrt(V["diuretic_any","diuretic_any"]+V["diuretic_any:fb_positive_uf","diuretic_any:fb_positive_uf"]+2*V["diuretic_any","diuretic_any:fb_positive_uf"]))))
