.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table); library(RPostgres)})
X <- readRDS("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_extra_2026-12-18.rds")
X[, male := as.integer(gender=="M")]; X[, age := as.numeric(anchor_age)]
covs <- c("age","male","weight","charlson_comorbidity_index","sofa_first","apsiii","sapsii","wbc_max","sepsis")
D <- X[complete.cases(X[, ..covs]) & !is.na(X$hospital_expire_flag)]
D[, aki24 := as.integer(aki_stage_24h>=1)]
D[is.na(vent24), vent24 := 0]

# --- stepwise attenuation ---
cat("=== stepwise models ===\n")
f0 <- hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis
show <- function(m,lab) { b<-summary(m)$coefficients["diuretic_any",]; cat(sprintf("%-40s n=%5d OR=%.3f (%.3f-%.3f)\n", lab, nrow(m$data), exp(b[1]), exp(b[1]-1.96*b[2]), exp(b[1]+1.96*b[2]))) }
show(glm(f0, data=D, family=binomial), "base M3")
Dx <- D[complete.cases(D[, .(creatinine_max, mbp_mean, aki_stage_24h, vent24, icu_type, admission_type, pdx_cat, anchor_year_group)])]
cats <- " + factor(aki_stage_24h) + creatinine_max + mbp_mean + vent24 + icu_type + admission_type + pdx_cat + anchor_year_group"
show(glm(update(f0, . ~ . + creatinine_max), data=Dx, family=binomial), "+creatinine")
show(glm(update(f0, . ~ . + creatinine_max + factor(aki_stage_24h)), data=Dx, family=binomial), "+creat+AKI(stage)")
show(glm(update(f0, . ~ . + creatinine_max + mbp_mean), data=Dx, family=binomial), "+creat+MAP")
show(glm(update(f0, . ~ . + creatinine_max + vent24), data=Dx, family=binomial), "+creat+vent")
show(glm(update(f0, . ~ . + creatinine_max + icu_type), data=Dx, family=binomial), "+creat+icutype")
show(glm(update(f0, . ~ . + creatinine_max + admission_type), data=Dx, family=binomial), "+creat+admtype")
show(glm(update(f0, . ~ . + creatinine_max + pdx_cat), data=Dx, family=binomial), "+creat+pdx")
show(glm(update(f0, . ~ . + creatinine_max + anchor_year_group), data=Dx, family=binomial), "+creat+yrgrp")
show(glm(update(f0, . ~ . + creatinine_max + factor(aki_stage_24h) + mbp_mean), data=Dx, family=binomial), "+creat+AKI+MAP")
show(glm(update(f0, . ~ . + creatinine_max + mbp_mean + vent24 + icu_type + admission_type + pdx_cat + anchor_year_group), data=Dx, family=binomial), "all except AKI")
show(glm(update(f0, . ~ . + creatinine_max + factor(aki_stage_24h) + mbp_mean + vent24 + icu_type + admission_type + pdx_cat + anchor_year_group), data=Dx, family=binomial), "all incl AKI")

# --- creatinine-only AKI ---
con <- dbConnect(Postgres(), host="127.0.0.1", port=5432, user="postgres", dbname="mimiciv_v3")
X2 <- as.data.frame(X[, .(stay_id=as.integer(stay_id), intime)])
dbWriteTable(con, "tmp_kd", X2, temporary=TRUE, overwrite=TRUE)
kdc <- as.data.table(dbGetQuery(con, "
  SELECT k.stay_id, MAX(k.aki_stage_creat) AS aki_stage_creat_24h
  FROM mimiciv_derived.kdigo_stages k JOIN tmp_kd w ON k.stay_id = w.stay_id
  WHERE k.charttime >= w.intime AND k.charttime < w.intime + interval '24 hours'
  GROUP BY k.stay_id"))
dbDisconnect(con)
D <- merge(D, kdc, by="stay_id", all.x=TRUE)
cat("aki_stage_creat dist:\n"); print(table(D$aki_stage_creat_24h, useNA="ifany"))
Dx2 <- D[complete.cases(D[, .(creatinine_max, mbp_mean, aki_stage_creat_24h, vent24, icu_type, admission_type, pdx_cat, anchor_year_group)])]
show(glm(update(f0, . ~ . + creatinine_max + factor(aki_stage_creat_24h)), data=Dx2, family=binomial), "+creat+AKIcreat")
show(glm(update(f0, . ~ . + creatinine_max + factor(aki_stage_creat_24h) + mbp_mean + vent24 + icu_type + admission_type + pdx_cat + anchor_year_group), data=Dx2, family=binomial), "all with AKIcreat")

# --- landmark oddities ---
S <- X[complete.cases(X[, ..covs]) & !is.na(hospital_expire_flag)]
S[, t_death := as.numeric(difftime(deathtime, intime + 48*3600, units="days"))]
S[, t_disch := as.numeric(difftime(dischtime, intime + 48*3600, units="days"))]
cat("\nnegative t_death rows:", nrow(S[!is.na(t_death) & t_death<0]), "\n")
print(head(S[!is.na(t_death) & t_death<0, .(stay_id, los_icu, hospital_expire_flag, intime, icu_outtime, deathtime, dischtime, t_death)]))
cat("missing deathtime among deaths:\n"); print(S[hospital_expire_flag==1 & is.na(deathtime), .(stay_id, los_icu, intime, icu_outtime, dischtime, dod)])
cat("deaths where deathtime>dischtime? ", nrow(S[!is.na(deathtime) & hospital_expire_flag==1 & deathtime>dischtime]), "\n")
