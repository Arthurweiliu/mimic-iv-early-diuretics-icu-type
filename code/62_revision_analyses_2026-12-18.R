# Revision analyses requested after Kimi virtual review (2026-12-18)
.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table); library(splines); library(survival)})
OUT <- character()
say <- function(...) { line <- paste0(...); cat(line, "\n"); OUT <<- c(OUT, line) }
ORCI <- function(m, term) { s <- summary(m)$coefficients[term,]; sprintf("OR %.3f (%.3f-%.3f) p=%.4g", exp(s[1]), exp(s[1]-1.96*s[2]), exp(s[1]+1.96*s[2]), s[4]) }

X <- readRDS("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_extra_2026-12-18.rds")
Y <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_time_split.csv")
V <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_variants_2026-12-18.csv")
X <- merge(X, V[, .(stay_id, diuretic_orig, late_diu)], by="stay_id", all.x=TRUE)
Y <- merge(Y, V[, .(stay_id, diuretic_orig, late_diu)], by="stay_id", all.x=TRUE)
Y[, male := as.integer(gender=="M")]; Y[, age := as.numeric(anchor_age)]

X[, male := as.integer(gender=="M")]; X[, age := as.numeric(anchor_age)]
X[is.na(vent24), vent24 := 0]
X[, aki24 := as.integer(aki_stage_24h >= 1)]
X[, diabetes_any := as.integer(diabetes_without_cc==1 | diabetes_with_cc==1)]
X[, era_0812 := as.integer(approx_year <= 2012)]
covs <- c("age","male","weight","charlson_comorbidity_index","sofa_first","apsiii","sapsii","wbc_max","sepsis")
D <- X[complete.cases(X[, ..covs]) & !is.na(X$hospital_expire_flag)]
D2 <- D[!is.na(D$fb_positive_uf)]
say("=== BASE ===")
say("D n=", nrow(D), " deaths=", sum(D$hospital_expire_flag), " D2 n=", nrow(D2))
say("Model 3: ", ORCI(glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D, family=binomial), "diuretic_any"))

# ---------------- 1. Extended baseline-covariate model (M4) ----------------
say("\n=== 1. Extended baseline model ===")
Dx <- D[complete.cases(D[, .(creatinine_max, mbp_mean, aki_stage_24h, vent24, icu_type, admission_type, pdx_cat, anchor_year_group)])]
say("ext subset (no lactate) n=", nrow(Dx), " deaths=", sum(Dx$hospital_expire_flag))
base_x <- glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=Dx, family=binomial)
say("base Model3 on ext subset: ", ORCI(base_x, "diuretic_any"))
m_extA <- glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + creatinine_max + factor(aki_stage_24h) + mbp_mean + vent24 + icu_type + admission_type + pdx_cat + anchor_year_group, data=Dx, family=binomial)
say("Ext-A (no lactate): n=", nobs(m_extA), " ", ORCI(m_extA, "diuretic_any"))
Dxl <- Dx[!is.na(lactate_max)]
m_extB <- glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + creatinine_max + factor(aki_stage_24h) + mbp_mean + lactate_max + vent24 + icu_type + admission_type + pdx_cat + anchor_year_group, data=Dxl, family=binomial)
say("Ext-B (+ lactate): n=", nobs(m_extB), " ", ORCI(m_extB, "diuretic_any"))
say("ExtB base-only on same n: ")
say("  ", ORCI(glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=Dxl, family=binomial), "diuretic_any"))

# ---------------- 2. Late (>48 h) initiation ----------------
say("\n=== 2. Late (>48h) diuretic initiation among unexposed ===")
n_unexp <- sum(X$diuretic_any==0)
n_late <- sum(X$late_diu[X$diuretic_any==0]==1)
say("unexposed n=", n_unexp, "; late initiators (48h-ICU out) n=", n_late, " (", round(100*n_late/n_unexp,1), "%)")
say("among unexposed by FB stratum: ")
tmp <- X[diuretic_any==0 & !is.na(fb_positive_uf)]
say("   ", paste(capture.output(print(table(tmp$fb_positive_uf, tmp$late_diu))), collapse=" | "))
Dn <- D[!(diuretic_any==0 & late_diu==1)]
say("sensitivity excluding late initiators: n=", nrow(Dn), " ", ORCI(glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=Dn, family=binomial), "diuretic_any"))
D2n <- D2[!(diuretic_any==0 & late_diu==1)]
mi_n <- glm(hospital_expire_flag ~ diuretic_any * fb_positive_uf + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D2n, family=binomial)
say("interaction model excl late: n=", nrow(D2n), " int ", ORCI(mi_n, "diuretic_any:fb_positive_uf"))
for (fb in c(0,1)) { dd<-D2n[fb_positive_uf==fb]; say(sprintf("  FB=%d: %s", fb, ORCI(glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=dd, family=binomial), "diuretic_any"))) }

# ---------------- 3. Temporally ordered (S2) details ----------------
say("\n=== 3. Temporally ordered S2 detail ===")
D2t <- Y[diu_pre==0 & complete.cases(Y[, ..covs]) & !is.na(Y$fb019_kg) & !is.na(Y$fb0_24_pos)]
say("S2 n=", nrow(D2t), " deaths=", sum(D2t$hospital_expire_flag), " diu_pre==1 n=", sum(Y$diu_pre==1), " diu_pre==0 but missing cov/FB n=", sum(Y$diu_pre==0) - nrow(D2t))
print(table(fb=D2t$fb0_24_pos, new=D2t$new_diu_post))
for (fb in c(0,1)) for (nu in c(0,1)) { z <- D2t[fb0_24_pos==fb & new_diu_post==nu]; say(sprintf("FB=%d new=%d n=%d deaths=%d", fb, nu, nrow(z), sum(z$hospital_expire_flag))) }
m2t <- glm(hospital_expire_flag ~ new_diu_post * fb0_24_pos + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D2t, family=binomial)
say("S2 interaction: ", ORCI(m2t, "new_diu_post:fb0_24_pos"))
m2main <- glm(hospital_expire_flag ~ new_diu_post + fb0_24_pos + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D2t, family=binomial)
say("S2 main: ", ORCI(m2main, "new_diu_post"))
for (fb in c(0,1)) { dd<-D2t[fb0_24_pos==fb]; say(sprintf("  FB0-24=%d: %s", fb, ORCI(glm(hospital_expire_flag ~ new_diu_post + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=dd, family=binomial), "new_diu_post"))) }
# included vs excluded
Y[, included := diu_pre==0 & !is.na(fb019_kg) & !is.na(fb0_24_pos)]
Y[, cc := complete.cases(Y[, ..covs])]
inc <- Y[included & cc]; exc <- Y[!(included & cc)]
summ <- function(d, lab) say(sprintf("%s n=%d; age %.1f; male %d%%; SOFA %.1f; APSIII %.1f; Charlson %.1f; death %d (%.1f%%)", lab, nrow(d), mean(d$anchor_age), round(100*mean(d$gender=="M")), mean(d$sofa_first), mean(d$apsiii), mean(d$charlson_comorbidity_index), sum(d$hospital_expire_flag), 100*mean(d$hospital_expire_flag)))
summ(inc, "S2 included"); summ(exc, "S2 excluded")

# ---------------- 4. CRRT detail ----------------
say("\n=== 4. CRRT detail ===")
say("UF>0 n=", sum(X$uf48>0), " (", round(100*mean(X$uf48>0),1), "%)")
say("UF>0 by exposure: unexposed ", sum(X$uf48>0 & X$diuretic_any==0), "/", sum(X$diuretic_any==0), " exposed ", sum(X$uf48>0 & X$diuretic_any==1), "/", sum(X$diuretic_any==1))
rc <- X[!is.na(fb_positive_uf)]
say("reclassified positive->negative with UF: ", sum(rc$fb_positive==1 & rc$fb_positive_uf==0), " / ", sum(rc$fb_positive==1), " positives (", round(100*mean(rc$fb_positive_uf==0 & rc$fb_positive==1 | FALSE),2), "%)")
print(table(diu=rc$diuretic_any, reclass=as.integer(rc$fb_positive==1 & rc$fb_positive_uf==0)))
say("interaction in UF==0 (D2): ")
mi0 <- glm(hospital_expire_flag ~ diuretic_any * fb_positive_uf + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D2[uf48==0], family=binomial)
say(" n=", nrow(D2[uf48==0]), " ", ORCI(mi0, "diuretic_any:fb_positive_uf"))
say("interaction in UF>0 (D2): ")
d1 <- D2[uf48>0]; say(" n=", nrow(d1), " ")
mi1 <- tryCatch(glm(hospital_expire_flag ~ diuretic_any * fb_positive_uf + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=d1, family=binomial), error=function(e) NULL)
if (!is.null(mi1)) { s <- summary(mi1)$coefficients; if ("diuretic_any:fb_positive_uf" %in% rownames(s)) say(" ", ORCI(mi1, "diuretic_any:fb_positive_uf")) else say(" interaction term not estimable") }

# ---------------- 5. Continuous FB spline ----------------
say("\n=== 5. Continuous fluid balance (restricted cubic spline, df=3) ===")
set.seed(1)
m_spl <- glm(hospital_expire_flag ~ diuretic_any * ns(fb48_uf_mlkg, df=3) + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D2, family=binomial)
m_noint <- glm(hospital_expire_flag ~ diuretic_any + ns(fb48_uf_mlkg, df=3) + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D2, family=binomial)
say("LRT p (interaction, spline) = ", signif(anova(m_noint, m_spl, test="LRT")$`Pr(>Chi)`[2], 4))
mm <- model.matrix(m_spl)
Vb <- vcov(m_spl)
for (v in c(-20, 0, 20, 50, 100)) {
  nd <- data.table(fb48_uf_mlkg=v, diuretic_any=c(0,1), age=mean(D2$age), male=mean(D2$male), weight=mean(D2$weight), charlson_comorbidity_index=mean(D2$charlson_comorbidity_index), sofa_first=mean(D2$sofa_first), apsiii=mean(D2$apsiii), sapsii=mean(D2$sapsii), wbc_max=mean(D2$wbc_max), sepsis=mean(D2$sepsis))
  Xm <- model.matrix(delete.response(terms(m_spl)), data=nd)
  d <- Xm[2,,drop=FALSE] - Xm[1,,drop=FALSE]
  est <- as.numeric(d %*% coef(m_spl)); se <- sqrt(as.numeric(d %*% Vb %*% t(d)))
  say(sprintf("  FB=%4d mL/kg: OR %.3f (%.3f-%.3f)", v, exp(est), exp(est-1.96*se), exp(est+1.96*se)))
}

# ---------------- 6. Standardized risks / additive interaction ----------------
say("\n=== 6. Standardized risks and additive interaction ===")
m_int <- glm(hospital_expire_flag ~ diuretic_any * fb_positive_uf + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D2, family=binomial)
gcomp <- function(dd, fit) {
  # standardized to the distribution of covariates in dd (using newdata rows)
  base <- dd[, .(age, male, weight, charlson_comorbidity_index, sofa_first, apsiii, sapsii, wbc_max, sepsis)]
  r <- function(d, f) { nd <- cbind(base, data.table(diuretic_any=d, fb_positive_uf=f)); mean(predict(fit, newdata=nd, type="response")) }
  c(r00=r(0,0), r10=r(1,0), r01=r(0,1), r11=r(1,1))
}
g <- gcomp(D2, m_int)
rr10 <- g["r10"]/g["r00"]; rr01 <- g["r01"]/g["r00"]; rr11 <- g["r11"]/g["r00"]
reri <- rr11 - rr10 - rr01 + 1
ap <- reri/rr11
say(sprintf("R(0,0)=%.4f R(1,0)=%.4f R(0,1)=%.4f R(1,1)=%.4f", g[1], g[2], g[3], g[4]))
say(sprintf("RD_neg=%.4f RD_pos=%.4f; RR_neg=%.3f RR_pos=%.3f; RERI=%.3f AP=%.3f", g["r10"]-g["r00"], g["r11"]-g["r01"], rr10, rr01, reri, ap))
say("bootstrap (B=500) ...")
set.seed(20261218)
B <- 500
bs <- matrix(NA, B, 7)
for (b in 1:B) {
  db <- D2[sample(.N, .N, replace=TRUE)]
  fb <- tryCatch(glm(hospital_expire_flag ~ diuretic_any * fb_positive_uf + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=db, family=binomial), error=function(e) NULL)
  if (is.null(fb)) next
  gg <- tryCatch(gcomp(db, fb), error=function(e) NULL); if (is.null(gg)) next
  r10 <- gg["r10"]/gg["r00"]; r01 <- gg["r01"]/gg["r00"]; r11 <- gg["r11"]/gg["r00"]
  bs[b,] <- c(gg["r10"]-gg["r00"], gg["r11"]-gg["r01"], r10, r01, r11-r10-r01+1, (r11-r10-r01+1)/r11, gg["r11"]-gg["r01"])
}
bs <- bs[complete.cases(bs),,drop=FALSE]
q <- function(col) quantile(bs[,col], c(.025,.975), na.rm=TRUE)
say(sprintf("bootstrap valid=%d", nrow(bs)))
say(sprintf("RD_neg CI %.4f to %.4f", q(1)[1], q(1)[2]))
say(sprintf("RD_pos CI %.4f to %.4f", q(2)[1], q(2)[2]))
say(sprintf("RR_neg CI %.3f to %.3f", q(3)[1], q(3)[2]))
say(sprintf("RR_pos CI %.3f to %.3f", q(4)[1], q(4)[2]))
say(sprintf("RERI CI %.3f to %.3f", q(5)[1], q(5)[2]))
say(sprintf("AP CI %.3f to %.3f", q(6)[1], q(6)[2]))

# ---------------- 7. Landmark competing risk ----------------
say("\n=== 7. Landmark competing-risk / Cox analyses ===")
S <- X[complete.cases(X[, ..covs]) & !is.na(hospital_expire_flag)]
S[, t_death := as.numeric(difftime(deathtime, intime + 48*3600, units="days"))]
S[, t_disch := as.numeric(difftime(dischtime, intime + 48*3600, units="days"))]
S[, t_land := fifelse(hospital_expire_flag==1, t_death, t_disch)]
say("landmark time summary (days): "); print(summary(S$t_land))
say("deathtime missing among deaths: ", sum(is.na(S$deathtime[S$hospital_expire_flag==1])))
S[, event := hospital_expire_flag]
S[, status := ifelse(event==1, 1L, 2L)]  # 1 death, 2 discharge alive
cs <- coxph(Surv(t_land, event) ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=S)
s <- summary(cs)$coefficients["diuretic_any",]
say(sprintf("Cox cause-specific HR %.3f (%.3f-%.3f) p=%.3g", exp(s[1]), exp(s[1]-1.96*s[3]), exp(s[1]+1.96*s[3]), s[5]))
if (requireNamespace("cmprsk", quietly=TRUE)) {
  library(cmprsk)
  Xcov <- model.matrix(~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=S)[,-1]
  fg <- crr(ftime=S$t_land, fstatus=S$status, cov1=Xcov, failcode=1, cencode=0)
  ss <- summary(fg)$coef["diuretic_any",]
  say(sprintf("Fine-Gray sHR %.3f (%.3f-%.3f) p=%.3g", exp(ss[1]), exp(ss[1]-1.96*ss[3]), exp(ss[1]+1.96*ss[3]), ss[5]))
} else say("cmprsk not installed; trying survival::finegray")
if (!requireNamespace("cmprsk", quietly=TRUE)) {
  S[, statusf := factor(status, levels=0:2, labels=c("censor","death","discharge"))]
  fgdata <- finegray(Surv(t_land, statusf) ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=S, etype="death")
  fgfit <- coxph(Surv(fgstart, fgstop, fgstatus) ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=fgdata, weights=fgwt)
  ss <- summary(fgfit)$coefficients["diuretic_any",]
  say(sprintf("Fine-Gray sHR %.3f (%.3f-%.3f) p=%.3g", exp(ss[1]), exp(ss[1]-1.96*ss[3]), exp(ss[1]+1.96*ss[3]), ss[5]))
}
cs_int <- coxph(Surv(t_land, event) ~ diuretic_any * fb_positive_uf + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=S[!is.na(fb_positive_uf)])
s <- summary(cs_int)$coefficients["diuretic_any:fb_positive_uf",]
say(sprintf("Cox interaction HR %.3f (%.3f-%.3f) p=%.3g", exp(s[1]), exp(s[1]-1.96*s[3]), exp(s[1]+1.96*s[3]), s[5]))

# ---------------- 8. Original-definition replication + era ----------------
say("\n=== 8. Original-style exposure replication and 2008-2012 period ===")
Do <- X[complete.cases(X[, .(age, male, wbc_max, sofa_first, aki24, ich, htn, cad, diabetes_any, input_48, fb48_uf_mlkg, v_dopa, v_epi, v_norepi, v_phenyl, v_vaso, v_dobu)]) & !is.na(X$diuretic_orig) & !is.na(X$fb_positive_uf) & !is.na(X$hospital_expire_flag)]
say("orig analysis n=", nrow(Do), " deaths=", sum(Do$hospital_expire_flag), " exposure_orig=", sum(Do$diuretic_orig), " (", round(100*mean(Do$diuretic_orig),1), "%)")
m_o <- glm(hospital_expire_flag ~ diuretic_orig + age + male + wbc_max + sofa_first + aki24 + ich + htn + cad + diabetes_any + input_48 + fb48_uf_mlkg + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu, data=Do, family=binomial)
say("orig-style model: ", ORCI(m_o, "diuretic_orig"))
mo_i <- glm(hospital_expire_flag ~ diuretic_orig * fb_positive_uf + age + male + wbc_max + sofa_first + aki24 + ich + htn + cad + diabetes_any + input_48 + fb48_uf_mlkg + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu, data=Do, family=binomial)
say("orig-style interaction: ", ORCI(mo_i, "diuretic_orig:fb_positive_uf"))
for (fb in c(0,1)) { dd<-Do[fb_positive_uf==fb]; say(sprintf("  FB=%d: %s", fb, ORCI(glm(hospital_expire_flag ~ diuretic_orig + age + male + wbc_max + sofa_first + aki24 + ich + htn + cad + diabetes_any + input_48 + fb48_uf_mlkg + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu, data=dd, family=binomial), "diuretic_orig"))) }
say("also original-style main without FB adjustment: ", ORCI(glm(hospital_expire_flag ~ diuretic_orig + age + male + wbc_max + sofa_first + aki24 + ich + htn + cad + diabetes_any + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu, data=Do, family=binomial), "diuretic_orig"))
# Note: diuretic_orig in X merged; confirm complete cases count.
D2012 <- D[era_0812==1]
say("2008-2012 approx subset n=", nrow(D2012), " deaths=", sum(D2012$hospital_expire_flag))
if (nrow(D2012) > 50) say("  Model3 in 2008-2012: ", ORCI(glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D2012, family=binomial), "diuretic_any"))
D2_2012 <- D2012[!is.na(fb_positive_uf)]
if (nrow(D2_2012) > 50) {
  mi2012 <- glm(hospital_expire_flag ~ diuretic_any * fb_positive_uf + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D2_2012, family=binomial)
  say("  2008-2012 interaction: ", ORCI(mi2012, "diuretic_any:fb_positive_uf"))
}
saveRDS(list(), tempfile()) # noop
writeLines(OUT, "F:/openclaw_workspace/FB_DW_v31/revision_analyses_2026-12-18.txt")
cat("\nDONE. wrote revision_analyses_2026-12-18.txt\n")
