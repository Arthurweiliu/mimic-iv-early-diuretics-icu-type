# 05_preicu_exclusion.R — sensitivity excluding patients with pre-ICU continuing loop diuretic
.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table); library(RPostgres)})
OUT <- "F:/openclaw_workspace/Diuretic_ICUtype_v4/03_reanalysis"
dir.create(OUT, showWarnings=FALSE, recursive=TRUE)

X <- readRDS("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_extra_2026-12-18.rds")
setDT(X)
X[, male := as.integer(gender == "M")]
X[, age := as.numeric(anchor_age)]
X[, intime := as.POSIXct(icu_intime, tz="UTC")]
X[, outtime := as.POSIXct(icu_outtime, tz="UTC")]
covs <- c("age","male","weight","charlson_comorbidity_index","sofa_first","apsiii","sapsii","wbc_max","sepsis")
D <- X[complete.cases(X[, ..covs]) & !is.na(hospital_expire_flag)]
D2 <- D[!is.na(D$fb_positive_uf)]

con <- dbConnect(Postgres(), host="127.0.0.1", port=5432, user="postgres", dbname="mimiciv_v3")
win <- as.data.frame(X[, .(stay_id=as.integer(stay_id), hadm_id=as.integer(hadm_id), intime, outtime)])
dbWriteTable(con, "tmp_preicu_win", win, temporary=TRUE, overwrite=TRUE)
dbExecute(con, "CREATE INDEX ON tmp_preicu_win (stay_id)")
dbExecute(con, "CREATE INDEX ON tmp_preicu_win (hadm_id)")

rx_pre <- as.data.table(dbGetQuery(con, "
  SELECT DISTINCT w.stay_id
  FROM tmp_preicu_win w
  JOIN mimiciv_hosp.prescriptions pr ON pr.hadm_id = w.hadm_id
  WHERE (lower(pr.drug) LIKE 'furosemide%' OR lower(pr.drug) LIKE 'torsemide%' OR lower(pr.drug) LIKE 'bumetanide%')
    AND pr.starttime < w.intime
    AND COALESCE(pr.stoptime, pr.starttime) >= w.intime
"))
iv_pre <- as.data.table(dbGetQuery(con, "
  SELECT DISTINCT w.stay_id
  FROM tmp_preicu_win w
  JOIN mimiciv_icu.inputevents i ON i.stay_id = w.stay_id
  WHERE i.itemid IN (221794,228340,229639)
    AND i.starttime < w.intime
    AND COALESCE(i.endtime, i.starttime) >= w.intime
"))
dbDisconnect(con)
cat("rx pre-ICU continuing stays:", nrow(rx_pre), "\n")
cat("iv pre-ICU continuing stays:", nrow(iv_pre), "\n")
pre_ids <- unique(c(rx_pre$stay_id, iv_pre$stay_id))
cat("union pre-ICU continuing:", length(pre_ids), "\n")

Dx <- D[!stay_id %in% pre_ids]
D2x <- D2[!stay_id %in% pre_ids]
cat("D after exclusion n=", nrow(Dx), " deaths=", sum(Dx$hospital_expire_flag), "\n")
cat("D2 after exclusion n=", nrow(D2x), "\n")

ORCI <- function(m, term) { s <- summary(m)$coefficients[term,]; sprintf("OR %.3f (%.3f-%.3f) p=%.4g", exp(s[1]), exp(s[1]-1.96*s[2]), exp(s[1]+1.96*s[2]), s[4]) }
m3 <- glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index +
            sofa_first + apsiii + sapsii + wbc_max + sepsis, data=Dx, family=binomial)
cat("Model 3 (excl pre-ICU continuers): ", ORCI(m3, "diuretic_any"), "\n")
mi <- glm(hospital_expire_flag ~ diuretic_any * fb_positive_uf + age + male + weight + charlson_comorbidity_index +
            sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D2x, family=binomial)
cat("FB interaction (excl pre-ICU continuers): ", ORCI(mi, "diuretic_any:fb_positive_uf"), "\n")
for (fb in c(0,1)) {
  dd <- D2x[fb_positive_uf == fb]
  mm <- glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index +
              sofa_first + apsiii + sapsii + wbc_max + sepsis, data=dd, family=binomial)
  cat(sprintf("  FB=%d: %s\n", fb, ORCI(mm, "diuretic_any")))
}
# also full-cohort prevalence of pre-ICU continuers
cat("pre-ICU continuers in full cohort:", sum(X$stay_id %in% pre_ids), "of", nrow(X), "\n")
fwrite(data.table(stay_id=pre_ids), file.path(OUT, "preicu_continuing_stay_ids.csv"))
