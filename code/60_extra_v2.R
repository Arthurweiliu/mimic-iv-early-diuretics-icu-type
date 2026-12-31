# Pull extra baseline covariates for revision analyses (MIMIC-IV v3.1)
.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table); library(RPostgres)})
X <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_cohort_uf.csv")
X[, intime := as.POSIXct(icu_intime, tz="UTC", format="%Y-%m-%dT%H:%M:%SZ")]
X[, outtime := as.POSIXct(icu_outtime, tz="UTC", format="%Y-%m-%dT%H:%M:%SZ")]
con <- dbConnect(Postgres(), host="127.0.0.1", port=5432, user="postgres", dbname="mimiciv_v3")
win <- as.data.frame(X[, .(stay_id=as.integer(stay_id), hadm_id=as.integer(hadm_id), subject_id=as.integer(subject_id), intime)])
dbWriteTable(con, "tmp_v2_win", win, temporary=TRUE, overwrite=TRUE)
dbExecute(con, "CREATE INDEX ON tmp_v2_win (stay_id)")
dbExecute(con, "CREATE INDEX ON tmp_v2_win (hadm_id)")

cat("first_day_rrt columns:\n"); print(dbGetQuery(con, "SELECT column_name FROM information_schema.columns WHERE table_schema='mimiciv_derived' AND table_name='first_day_rrt'"))

lab <- as.data.table(dbGetQuery(con, "SELECT stay_id, creatinine_max, creatinine_min, bun_max, bicarbonate_min, sodium_min, potassium_max, platelets_min, hemoglobin_min FROM mimiciv_derived.first_day_lab"))
vit <- as.data.table(dbGetQuery(con, "SELECT stay_id, mbp_min, mbp_mean, sbp_min, heart_rate_max FROM mimiciv_derived.first_day_vitalsign"))
kd  <- as.data.table(dbGetQuery(con, "
  SELECT k.stay_id, MAX(k.aki_stage) AS aki_stage_24h, MIN(k.creat_low_past_7day) AS creat_low7_24h, MAX(k.creat) AS creat_max_kdigo_24h
  FROM mimiciv_derived.kdigo_stages k JOIN tmp_v2_win w ON k.stay_id = w.stay_id
  WHERE k.charttime >= w.intime AND k.charttime < w.intime + interval '24 hours'
  GROUP BY k.stay_id"))
lac <- as.data.table(dbGetQuery(con, "
  SELECT w.stay_id, MAX(b.lactate) AS lactate_max, COUNT(b.lactate) AS n_lact
  FROM tmp_v2_win w JOIN mimiciv_derived.bg b ON b.hadm_id = w.hadm_id
    AND b.charttime >= w.intime AND b.charttime < w.intime + interval '24 hours'
  WHERE b.lactate IS NOT NULL GROUP BY w.stay_id"))
vent <- as.data.table(dbGetQuery(con, "
  SELECT v.stay_id, MAX(CASE WHEN v.ventilation_status='InvasiveVent' THEN 1 ELSE 0 END) AS vent24
  FROM mimiciv_derived.ventilation v JOIN tmp_v2_win w ON v.stay_id = w.stay_id
  WHERE v.starttime < w.intime + interval '24 hours' AND COALESCE(v.endtime, v.starttime) > w.intime
  GROUP BY v.stay_id"))
icu <- as.data.table(dbGetQuery(con, "SELECT stay_id, first_careunit FROM mimiciv_icu.icustays"))
adm <- as.data.table(dbGetQuery(con, "SELECT hadm_id, deathtime, dischtime, admittime FROM mimiciv_hosp.admissions"))
pat <- as.data.table(dbGetQuery(con, "SELECT subject_id, anchor_year, anchor_year_group FROM mimiciv_hosp.patients"))
cha <- as.data.table(dbGetQuery(con, "SELECT hadm_id, myocardial_infarct, congestive_heart_failure, peripheral_vascular_disease, cerebrovascular_disease, dementia, chronic_pulmonary_disease, rheumatic_disease, peptic_ulcer_disease, mild_liver_disease, diabetes_without_cc, diabetes_with_cc, renal_disease, malignant_cancer, severe_liver_disease, metastatic_solid_tumor, aids FROM mimiciv_derived.charlson"))
rrt <- as.data.table(dbGetQuery(con, "SELECT * FROM mimiciv_derived.first_day_rrt"))
dx  <- as.data.table(dbGetQuery(con, "SELECT d.hadm_id, d.seq_num, d.icd_code, d.icd_version FROM mimiciv_hosp.diagnoses_icd d JOIN (SELECT DISTINCT hadm_id FROM tmp_v2_win) h ON h.hadm_id=d.hadm_id"))

dbDisconnect(con)

cat("dims: lab", nrow(lab), "vit", nrow(vit), "kd", nrow(kd), "lac", nrow(lac), "vent", nrow(vent), "icu", nrow(icu), "adm", nrow(adm), "pat", nrow(pat), "cha", nrow(cha), "rrt", nrow(rrt), "dx", nrow(dx), "\n")
cat("lactate missing among cohort: ", nrow(X) - nrow(lac), "\n")
cat("kdigo 24h missing: ", nrow(X) - nrow(kd), "\n")

# diagnosis derived flags
dx[, code := toupper(trimws(icd_code))]
dx[, num9 := suppressWarnings(as.integer(substr(code,1,3)))]
dx10 <- function(x) dx$icd_version == 10
htn <- dx[, .(htn = as.integer(any((icd_version==10 & grepl("^I1[0-6]", code)) | (icd_version==9 & !is.na(num9) & num9 >= 401 & num9 <= 405)))), by=hadm_id]
cad <- dx[, .(cad = as.integer(any((icd_version==10 & grepl("^I2[0-5]", code)) | (icd_version==9 & !is.na(num9) & num9 >= 410 & num9 <= 414)))), by=hadm_id]
ich <- dx[, .(ich = as.integer(any((icd_version==10 & grepl("^I6[0-2]", code)) | (icd_version==9 & !is.na(num9) & num9 >= 430 & num9 <= 432)))), by=hadm_id]

# primary diagnosis category from seq_num == 1
pdx <- dx[seq_num == 1]
pdx[, cat := "other"]
pdx[icd_version==10 & grepl("^I", code), cat := "cardiovascular"]
pdx[icd_version==10 & grepl("^J", code), cat := "respiratory"]
pdx[icd_version==10 & grepl("^[AB]", code), cat := "infection"]
pdx[icd_version==10 & grepl("^G", code), cat := "neurologic"]
pdx[icd_version==10 & grepl("^K", code), cat := "gastrointestinal"]
pdx[icd_version==10 & grepl("^N", code), cat := "renal_gu"]
pdx[icd_version==10 & grepl("^[ST]", code), cat := "trauma"]
pdx[icd_version==10 & grepl("^[CD]", code), cat := "neoplasm"]
pdx[icd_version==9 & !is.na(num9) & num9>=390 & num9<=459, cat := "cardiovascular"]
pdx[icd_version==9 & !is.na(num9) & num9>=460 & num9<=519, cat := "respiratory"]
pdx[icd_version==9 & !is.na(num9) & num9>=1 & num9<=139, cat := "infection"]
pdx[icd_version==9 & !is.na(num9) & num9>=320 & num9<=389, cat := "neurologic"]
pdx[icd_version==9 & !is.na(num9) & num9>=520 & num9<=579, cat := "gastrointestinal"]
pdx[icd_version==9 & !is.na(num9) & num9>=580 & num9<=629, cat := "renal_gu"]
pdx[icd_version==9 & !is.na(num9) & num9>=800 & num9<=999, cat := "trauma"]
pdx[icd_version==9 & !is.na(num9) & num9>=140 & num9<=239, cat := "neoplasm"]
pdx2 <- pdx[, .(pdx_cat = first(cat)), by=hadm_id]

X <- merge(X, lab, by="stay_id", all.x=TRUE)
X <- merge(X, vit, by="stay_id", all.x=TRUE)
X <- merge(X, kd, by="stay_id", all.x=TRUE)
X <- merge(X, lac, by="stay_id", all.x=TRUE)
X <- merge(X, vent, by="stay_id", all.x=TRUE)
X <- merge(X, icu[, .(stay_id, first_careunit)], by="stay_id", all.x=TRUE)
X <- merge(X, adm, by="hadm_id", all.x=TRUE)
X <- merge(X, pat, by="subject_id", all.x=TRUE)
X <- merge(X, cha, by="hadm_id", all.x=TRUE)
X <- merge(X, htn, by="hadm_id", all.x=TRUE)
X <- merge(X, cad, by="hadm_id", all.x=TRUE)
X <- merge(X, ich, by="hadm_id", all.x=TRUE)
X <- merge(X, pdx2, by="hadm_id", all.x=TRUE)

# approximate calendar year using anchor_year_group (e.g. "2008 - 2010") + relative offset
X[, year_shift := as.integer(format(intime, "%Y"))]
X[, grp_start := as.integer(substr(anchor_year_group, 1, 4))]
X[, approx_year := grp_start + (year_shift - anchor_year)]
X[, era_0812 := as.integer(approx_year <= 2012)]
X[, icu_type := first_careunit]
X[, icu_type := fifelse(is.na(icu_type), "Other", icu_type)]
X[, icu_type := ifelse(grepl("Medical Intensive", icu_type), "MICU",
                ifelse(grepl("Medical/Surgical", icu_type), "MICU/SICU",
                ifelse(grepl("Cardiac Vascular", icu_type), "CVICU",
                ifelse(grepl("Surgical Intensive Care Unit", icu_type), "SICU",
                ifelse(grepl("Coronary", icu_type), "CCU",
                ifelse(grepl("Trauma", icu_type), "TSICU",
                ifelse(grepl("Neuro", icu_type), "Neuro", "Other")))))))]

cat("missingness of new vars:\n")
for (v in c("creatinine_max","mbp_mean","lactate_max","vent24","aki_stage_24h","htn","cad","ich","pdx_cat","approx_year","icu_type","diabetes_without_cc","congestive_heart_failure","myocardial_infarct","renal_disease","deathtime","dischtime")) cat(sprintf("%-25s %d\n", v, sum(is.na(X[[v]]))))
cat("aki stage distribution:\n"); print(table(X$aki_stage_24h, useNA="ifany"))
cat("era distribution:\n"); print(table(X$approx_year, useNA="ifany"))
cat("icu_type distribution:\n"); print(table(X$icu_type))
cat("pdx_cat distribution:\n"); print(table(X$pdx_cat))
cat("vent24:\n"); print(table(X$vent24, useNA="ifany"))

saveRDS(X, "F:/openclaw_workspace/FB_DW_v31/diuretic_v31_extra_2026-12-18.rds")
fwrite(X, "F:/openclaw_workspace/FB_DW_v31/diuretic_v31_extra_2026-12-18.csv")
cat("saved extra dataset\n")
