# ============================================================
# MIMIC-IV v3.1 diuretic/vasopressor cohort (replication of Shen 2019, Crit Care)
# Population: first ICU stay, adult, ICU LOS >=2 days, vasopressor within 48 h
# Exposure: any loop diuretic (furosemide/torsemide/bumetanide) active within 48 h
# Outcome: hospital mortality (primary); 28-day mortality (secondary)
# ============================================================
.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table); library(RPostgres)})

OUT <- "F:/openclaw_workspace/FB_DW_v31"
con <- dbConnect(Postgres(), host="127.0.0.1", port=5432, user="postgres", dbname="mimiciv_v3")

say <- function(...) cat(paste0(...), "\n")

cohort <- as.data.table(dbGetQuery(con, "
WITH f AS (
  SELECT DISTINCT ON (subject_id) subject_id, hadm_id, stay_id, gender, icu_intime, icu_outtime,
         los_icu, hospital_expire_flag, dod
  FROM mimiciv_derived.icustay_detail
  ORDER BY subject_id, icu_intime, stay_id
),
c AS (
  SELECT f.* FROM f
  WHERE f.los_icu >= 2
    AND EXISTS (
      SELECT 1 FROM mimiciv_icu.icustays ic
      WHERE ic.stay_id = f.stay_id AND ic.los >= 2
    )
    AND EXISTS (
      SELECT 1 FROM mimiciv_derived.vasoactive_agent v
      WHERE v.stay_id = f.stay_id
        AND v.starttime < f.icu_intime + interval '48 hours'
        AND COALESCE(v.endtime, v.starttime) > f.icu_intime
        AND (v.dopamine IS NOT NULL OR v.epinephrine IS NOT NULL OR v.norepinephrine IS NOT NULL
             OR v.phenylephrine IS NOT NULL OR v.vasopressin IS NOT NULL OR v.dobutamine IS NOT NULL)
    )
)
SELECT c.subject_id, c.hadm_id, c.stay_id, c.gender, c.icu_intime, c.icu_outtime, c.los_icu,
       c.hospital_expire_flag, c.dod,
       p.anchor_age, adm.admission_type,
       fw.weight_admit, fw.weight AS weight_first,
       a.apsiii, sa.sapsii, s.sofa AS sofa_first, ch.charlson_comorbidity_index,
       lab.wbc_max,
       COALESCE(sp.sepsis, 0) AS sepsis
FROM c
JOIN mimiciv_hosp.patients p ON p.subject_id = c.subject_id
LEFT JOIN mimiciv_hosp.admissions adm ON adm.hadm_id = c.hadm_id
LEFT JOIN mimiciv_derived.first_day_weight fw ON fw.stay_id = c.stay_id
LEFT JOIN mimiciv_derived.apsiii a ON a.stay_id = c.stay_id
LEFT JOIN mimiciv_derived.sapsii sa ON sa.stay_id = c.stay_id
LEFT JOIN mimiciv_derived.first_day_sofa s ON s.stay_id = c.stay_id
LEFT JOIN mimiciv_derived.charlson ch ON ch.hadm_id = c.hadm_id
LEFT JOIN mimiciv_derived.first_day_lab lab ON lab.stay_id = c.stay_id
LEFT JOIN (SELECT stay_id, MAX(CASE WHEN sepsis3 THEN 1 ELSE 0 END) AS sepsis
           FROM mimiciv_derived.sepsis3 GROUP BY stay_id) sp ON sp.stay_id = c.stay_id
"))
say("cohort n=", nrow(cohort))
cohort[, icu_intime := as.POSIXct(icu_intime, tz="UTC")]
cohort[, icu_outtime := as.POSIXct(icu_outtime, tz="UTC")]
cohort[, dod := as.Date(dod)]
cohort[, death28 := as.integer(!is.na(dod) & dod <= as.Date(icu_intime) + 28)]
cohort[, t0_h := floor(as.numeric(icu_intime)/3600)]
cohort[, t1_h := t0_h + 48]
cohort[, weight := fifelse(!is.na(weight_admit), weight_admit, weight_first)]

win <- cohort[, .(stay_id = as.integer(stay_id), hadm_id = as.integer(hadm_id), t0_h, t1_h, intime_sec = as.numeric(icu_intime))]
dbWriteTable(con, "tmp_diur_win", as.data.frame(win), temporary=TRUE, overwrite=TRUE)
dbExecute(con, "CREATE INDEX ON tmp_diur_win (stay_id)")
dbExecute(con, "CREATE INDEX ON tmp_diur_win (hadm_id)")

say("querying diuretic prescriptions ...")
diu <- as.data.table(dbGetQuery(con, "
  SELECT DISTINCT w.stay_id
  FROM tmp_diur_win w
  JOIN mimiciv_hosp.prescriptions pr ON pr.hadm_id = w.hadm_id
  WHERE (lower(pr.drug) LIKE 'furosemide%' OR lower(pr.drug) LIKE 'torsemide%' OR lower(pr.drug) LIKE 'bumetanide%')
    AND extract(epoch from pr.starttime) >= w.intime_sec
    AND extract(epoch from pr.starttime) < w.intime_sec + 48*3600
"))
cohort[, diuretic := as.integer(stay_id %in% diu$stay_id)]
say("diuretic n=", sum(cohort$diuretic), " / ", nrow(cohort))

say("querying inputevents ...")
inp <- as.data.table(dbGetQuery(con, "
  SELECT i.stay_id,
         SUM(CASE WHEN lower(i.amountuom) IN ('ml','l')
                  THEN (CASE WHEN i.amountuom = 'L' THEN i.amount * 1000.0 ELSE i.amount END)
                  ELSE 0 END) AS input_48,
         COUNT(*) AS n_input_rows,
         MAX(CASE WHEN i.itemid IN (221794, 228340, 229639)
                   AND extract(epoch from i.starttime) >= w.intime_sec
                   AND extract(epoch from i.starttime) < w.intime_sec + 48*3600
                  THEN 1 ELSE 0 END) AS diuretic_iv
  FROM mimiciv_icu.inputevents i
  JOIN tmp_diur_win w ON i.stay_id = w.stay_id
  WHERE (lower(i.amountuom) IN ('ml','l') OR i.itemid IN (221794, 228340, 229639))
    AND floor(extract(epoch from i.endtime)/3600) BETWEEN w.t0_h AND w.t1_h
  GROUP BY i.stay_id
"))
say("input stays=", nrow(inp))
cohort <- merge(cohort, inp, by="stay_id", all.x=TRUE)

say("querying outputevents ...")
out <- as.data.table(dbGetQuery(con, "
  SELECT o.stay_id, SUM(o.value) AS output_48, COUNT(*) AS n_output_rows
  FROM mimiciv_icu.outputevents o
  JOIN tmp_diur_win w ON o.stay_id = w.stay_id
  WHERE floor(extract(epoch from o.charttime)/3600) BETWEEN w.t0_h AND w.t1_h
  GROUP BY o.stay_id
"))
say("output stays=", nrow(out))
cohort <- merge(cohort, out, by="stay_id", all.x=TRUE)

say("querying vasoactive agents ...")
# tmp_diur_win lacks icu_intime; use hour compare instead by re-query with t0_h
vaso2 <- as.data.table(dbGetQuery(con, "
  SELECT v.stay_id,
         MAX(CASE WHEN v.dopamine IS NOT NULL THEN 1 ELSE 0 END) AS v_dopa,
         MAX(CASE WHEN v.epinephrine IS NOT NULL THEN 1 ELSE 0 END) AS v_epi,
         MAX(CASE WHEN v.norepinephrine IS NOT NULL THEN 1 ELSE 0 END) AS v_norepi,
         MAX(CASE WHEN v.phenylephrine IS NOT NULL THEN 1 ELSE 0 END) AS v_phenyl,
         MAX(CASE WHEN v.vasopressin IS NOT NULL THEN 1 ELSE 0 END) AS v_vaso,
         MAX(CASE WHEN v.dobutamine IS NOT NULL THEN 1 ELSE 0 END) AS v_dobu
  FROM mimiciv_derived.vasoactive_agent v
  JOIN tmp_diur_win w ON v.stay_id = w.stay_id
  WHERE extract(epoch from v.starttime) < w.intime_sec + 48*3600
    AND COALESCE(extract(epoch from v.endtime), extract(epoch from v.starttime)) > w.intime_sec
    AND (v.dopamine IS NOT NULL OR v.epinephrine IS NOT NULL OR v.norepinephrine IS NOT NULL
         OR v.phenylephrine IS NOT NULL OR v.vasopressin IS NOT NULL OR v.dobutamine IS NOT NULL)
  GROUP BY v.stay_id
"))
say("vaso stays=", nrow(vaso2))
cohort <- merge(cohort, vaso2, by="stay_id", all.x=TRUE)

dbDisconnect(con)

# derive FB
cohort[, fb48 := input_48 - output_48]
cohort[, fb48_mlkg := fb48 / weight]
cohort[, fb_positive := as.integer(fb48_mlkg >= 0)]
cohort[, diuretic_any := as.integer(diuretic==1 | (!is.na(diuretic_iv) & diuretic_iv==1))]
# keep both flags: prescriptions vs IV
cat("\nDiuretic by prescriptions:", sum(cohort$diuretic), " IV:", sum(cohort$diuretic_iv, na.rm=TRUE),
    " either:", sum(cohort$diuretic_any), "\n")
cat("missing input_48:", sum(is.na(cohort$input_48)), " missing output_48:", sum(is.na(cohort$output_48)),
    " missing weight:", sum(is.na(cohort$weight)), "\n")
cat("hospital deaths:", sum(cohort$hospital_expire_flag==1), " / ", nrow(cohort), "\n")
cat("death28:", sum(cohort$death28), "\n")
print(table(cohort$diuretic_any, cohort$hospital_expire_flag))
print(summary(cohort$fb48_mlkg))
fwrite(cohort, file.path(OUT, "diuretic_v31_cohort.csv"))
say("=== saved diuretic_v31_cohort.csv ===")
