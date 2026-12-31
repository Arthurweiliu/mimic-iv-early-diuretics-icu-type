# ============================================================
# FB_DW v3.1 — full ICU cohort 0-72h charted FB + mortality go/no-go check
# Population: first ICU stay per subject, los_icu >= 3 days (no weight requirement)
# Exposure: 0-72 h charted FB = input - (output + CRRT UF) from hour-truncated ICU intime
# Outcomes: 28-day mortality (from ICU admission) and landmark death (72h-28d)
# ============================================================
.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table); library(RPostgres)})

OUT <- "F:/openclaw_workspace/FB_DW_v31"
LOG <- c(); say <- function(...) { s <- paste0(...); LOG <<- c(LOG, s); cat(s, "\n") }

con <- dbConnect(Postgres(), host="127.0.0.1", port=5432, user="postgres", dbname="mimiciv_v3")

icu <- as.data.table(dbGetQuery(con, "
  SELECT subject_id, stay_id, icu_intime, icu_outtime, los_icu
  FROM mimiciv_derived.icustay_detail"))
icu[, icu_intime := as.POSIXct(icu_intime, tz="UTC")]
icu[, icu_outtime := as.POSIXct(icu_outtime, tz="UTC")]
icu[, los_icu := as.numeric(los_icu)]
setorder(icu, subject_id, icu_intime, stay_id)
first <- icu[!duplicated(subject_id)]
c3 <- first[los_icu >= 3]
c3[, t0_h := floor(as.numeric(icu_intime)/3600)]
c3[, t1_h := t0_h + 72]
say("icustay_detail=", nrow(icu), " first=", nrow(first), " los>=3=", nrow(c3))

win <- c3[, .(stay_id = as.integer(stay_id), t0_h, t1_h)]
dbWriteTable(con, "tmp_fbw_full", as.data.frame(win), temporary = TRUE, overwrite = TRUE)
dbExecute(con, "CREATE INDEX ON tmp_fbw_full (stay_id)")

say("querying inputevents ...")
inp <- as.data.table(dbGetQuery(con, "
  SELECT i.stay_id,
         SUM(CASE WHEN i.amountuom = 'L' THEN i.amount * 1000.0 ELSE i.amount END) AS input_72,
         COUNT(*) AS n_input
  FROM mimiciv_icu.inputevents i
  JOIN tmp_fbw_full w ON i.stay_id = w.stay_id
  WHERE lower(i.amountuom) IN ('ml','l')
    AND floor(extract(epoch from i.endtime)/3600) BETWEEN w.t0_h AND w.t1_h
  GROUP BY i.stay_id"))
say("stays with input=", nrow(inp))

say("querying outputevents ...")
out <- as.data.table(dbGetQuery(con, "
  SELECT o.stay_id, SUM(o.value) AS output_72, COUNT(*) AS n_output
  FROM mimiciv_icu.outputevents o
  JOIN tmp_fbw_full w ON o.stay_id = w.stay_id
  WHERE floor(extract(epoch from o.charttime)/3600) BETWEEN w.t0_h AND w.t1_h
  GROUP BY o.stay_id"))
say("stays with output=", nrow(out))

say("querying rrt ...")
rrt <- as.data.table(dbGetQuery(con, "
  SELECT DISTINCT r.stay_id
  FROM mimiciv_derived.rrt r
  JOIN tmp_fbw_full w ON r.stay_id = w.stay_id
  WHERE r.dialysis_active = 1
    AND floor(extract(epoch from r.charttime)/3600) BETWEEN w.t0_h AND w.t1_h"))
say("RRT (dialysis_active=1 in 0-72h)=", nrow(rrt))

say("querying crrt uf ...")
uf <- as.data.table(dbGetQuery(con, "
  SELECT c.stay_id, SUM(c.ultrafiltrate_output) AS total_uf, COUNT(*) AS crrt_records
  FROM mimiciv_derived.crrt c
  JOIN tmp_fbw_full w ON c.stay_id = w.stay_id
  WHERE floor(extract(epoch from c.charttime)/3600) BETWEEN w.t0_h AND w.t1_h
  GROUP BY c.stay_id"))
say("stays with crrt uf=", nrow(uf))

X <- merge(c3[, .(subject_id, stay_id, icu_intime, icu_outtime, los_icu)], inp, by="stay_id", all.x=TRUE)
say("after input filter N=", sum(!is.na(X$input_72)), " (dropped ", sum(is.na(X$input_72)), ")")
X <- X[!is.na(input_72)]
X <- merge(X, out, by="stay_id", all.x=TRUE)
say("after output filter N=", sum(!is.na(X$output_72)), " (dropped ", sum(is.na(X$output_72)), ")")
X <- X[!is.na(output_72)]
X[, rrt_flag := as.integer(stay_id %in% rrt$stay_id)]
X <- merge(X, uf[, .(stay_id, total_uf, crrt_records)], by="stay_id", all.x=TRUE)
X[, crrt_uf := fifelse(!is.na(total_uf) & total_uf > 0, total_uf, 0)]
X[, fb := input_72 - (output_72 + crrt_uf)]
X[, fb_nouf := input_72 - output_72]
say("final full cohort N=", nrow(X), " RRT=", sum(X$rrt_flag==1), " UF recorded=", sum(X$rrt_flag==1 & X$crrt_uf>0))

# outcomes / covariates
ids <- paste0("{", paste(X$stay_id, collapse=","), "}")
say("querying outcomes/covariates ...")
clin <- as.data.table(dbGetQuery(con, sprintf("
  SELECT i.stay_id, i.dod, i.hospital_expire_flag, p.anchor_age, p.gender,
         adm.admission_type, a.apsiii, s.sofa,
         CASE WHEN sep.stay_id IS NOT NULL THEN 1 ELSE 0 END AS sepsis,
         CASE WHEN vt.stay_id IS NOT NULL THEN 1 ELSE 0 END AS mv
  FROM mimiciv_derived.icustay_detail i
  JOIN mimiciv_hosp.patients p ON i.subject_id = p.subject_id
  LEFT JOIN mimiciv_hosp.admissions adm ON i.hadm_id = adm.hadm_id
  LEFT JOIN mimiciv_derived.apsiii a ON i.stay_id = a.stay_id
  LEFT JOIN mimiciv_derived.first_day_sofa s ON i.stay_id = s.stay_id
  LEFT JOIN (SELECT DISTINCT stay_id FROM mimiciv_derived.sepsis3) sep ON i.stay_id = sep.stay_id
  LEFT JOIN (SELECT DISTINCT stay_id FROM mimiciv_derived.ventilation WHERE ventilation_status='InvasiveVent') vt ON i.stay_id = vt.stay_id
  WHERE i.stay_id = ANY('%s'::int[])", ids)))
dbDisconnect(con)

clin[, dod := as.Date(dod)]
X <- merge(X, clin[, .(stay_id, dod, hospital_expire_flag, anchor_age, gender, admission_type, apsiii, sofa, sepsis, mv)], by="stay_id", all.x=TRUE)
X[, death28 := as.integer(!is.na(dod) & dod <= as.Date(icu_intime) + 28)]
X[, alive72 := as.integer(icu_intime + 72*3600 < icu_outtime)]
X[, death_landmark := as.integer(!is.na(dod) & dod > as.Date(icu_intime + 72*3600) & dod <= as.Date(icu_intime) + 28)]
say("death28=", sum(X$death28), "/", nrow(X), " (", round(100*mean(X$death28),1), "%)")
say("alive at 72h (by ICU outtime)=", sum(X$alive72), "; landmark deaths (72h-28d)=", sum(X$death_landmark))

X[, fbL := fb / 1000]
for (outc in c("death28", "death_landmark")) {
  cat("\n--- outcome:", outc, "---\n")
  D <- if (outc == "death_landmark") X[alive72 == 1] else X
  m0 <- glm(as.formula(paste(outc, "~ fbL")), data=D, family=binomial)
  print(round(exp(cbind(OR=coef(m0), confint.default(m0))), 3))
  m1 <- glm(as.formula(paste(outc, "~ fbL + anchor_age + gender")), data=D, family=binomial)
  print(round(exp(cbind(OR=coef(m1), confint.default(m1))), 3))
  m2 <- glm(as.formula(paste(outc, "~ fbL + anchor_age + gender + apsiii + sofa + sepsis + mv")), data=D, family=binomial)
  print(round(exp(cbind(OR=coef(m2), confint.default(m2))), 3))
}

fwrite(X, file.path(OUT, "fullcohort_fb_v31.csv"))
steps <- data.table(step=c("first_los_ge3","after_input","after_output","final","death28","death_landmark"),
                    n=c(nrow(c3), sum(!is.na(merge(c3[, .(stay_id)], inp, by="stay_id", all.x=TRUE)$input_72)), nrow(X), nrow(X), sum(X$death28), sum(X$death_landmark)))
fwrite(steps, file.path(OUT, "fullcohort_steps_v31.csv"))
writeLines(LOG, file.path(OUT, "fullcohort_log.txt"))
say("=== full cohort done ===")
