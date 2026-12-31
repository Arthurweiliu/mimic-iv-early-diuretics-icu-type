# Alternative exposure definitions: original-style overlap (incl. pre-ICU continuation) and late (>48 h) initiation
.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table); library(RPostgres)})
X <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_cohort_uf.csv")
X[, intime := as.POSIXct(icu_intime, tz="UTC", format="%Y-%m-%dT%H:%M:%SZ")]
X[, outtime := as.POSIXct(icu_outtime, tz="UTC", format="%Y-%m-%dT%H:%M:%SZ")]
win <- as.data.frame(X[, .(stay_id=as.integer(stay_id), hadm_id=as.integer(hadm_id), intime, outtime)])
con <- dbConnect(Postgres(), host="127.0.0.1", port=5432, user="postgres", dbname="mimiciv_v3")
dbWriteTable(con, "tmp_var_win", win, temporary=TRUE, overwrite=TRUE)
dbExecute(con, "CREATE INDEX ON tmp_var_win (stay_id)")
dbExecute(con, "CREATE INDEX ON tmp_var_win (hadm_id)")

cat("querying original-style prescription overlap...\n")
rx_o <- as.data.table(dbGetQuery(con, "
  SELECT w.stay_id
  FROM tmp_var_win w
  JOIN mimiciv_hosp.prescriptions pr ON pr.hadm_id = w.hadm_id
  WHERE (lower(pr.drug) LIKE 'furosemide%' OR lower(pr.drug) LIKE 'torsemide%' OR lower(pr.drug) LIKE 'bumetanide%')
    AND pr.starttime < w.intime + interval '48 hours'
    AND COALESCE(pr.stoptime, pr.starttime) >= w.intime
  GROUP BY w.stay_id
"))
cat("rx_o stays:", nrow(rx_o), "\n")
cat("querying original-style IV overlap...\n")
iv_o <- as.data.table(dbGetQuery(con, "
  SELECT w.stay_id
  FROM tmp_var_win w
  JOIN mimiciv_icu.inputevents i ON i.stay_id = w.stay_id
  WHERE i.itemid IN (221794,228340,229639)
    AND i.starttime < w.intime + interval '48 hours'
    AND COALESCE(i.endtime, i.starttime) >= w.intime
  GROUP BY w.stay_id
"))
cat("iv_o stays:", nrow(iv_o), "\n")
cat("querying late (>48h) prescriptions during ICU stay...\n")
rx_l <- as.data.table(dbGetQuery(con, "
  SELECT w.stay_id
  FROM tmp_var_win w
  JOIN mimiciv_hosp.prescriptions pr ON pr.hadm_id = w.hadm_id
  WHERE (lower(pr.drug) LIKE 'furosemide%' OR lower(pr.drug) LIKE 'torsemide%' OR lower(pr.drug) LIKE 'bumetanide%')
    AND pr.starttime >= w.intime + interval '48 hours'
    AND pr.starttime < w.outtime
  GROUP BY w.stay_id
"))
cat("rx_l stays:", nrow(rx_l), "\n")
cat("querying late (>48h) IV during ICU stay...\n")
iv_l <- as.data.table(dbGetQuery(con, "
  SELECT w.stay_id
  FROM tmp_var_win w
  JOIN mimiciv_icu.inputevents i ON i.stay_id = w.stay_id
  WHERE i.itemid IN (221794,228340,229639)
    AND i.starttime >= w.intime + interval '48 hours'
    AND i.starttime < w.outtime
  GROUP BY w.stay_id
"))
cat("iv_l stays:", nrow(iv_l), "\n")
dbDisconnect(con)

out <- X[, .(stay_id, diuretic_any)]
out[, diuretic_orig := as.integer(stay_id %in% rx_o$stay_id | stay_id %in% iv_o$stay_id)]
out[, late_diu := as.integer(stay_id %in% rx_l$stay_id | stay_id %in% iv_l$stay_id)]
out[, diuretic_orig_rx := as.integer(stay_id %in% rx_o$stay_id)]
out[, diuretic_orig_iv := as.integer(stay_id %in% iv_o$stay_id)]
out[, late_diu_rx := as.integer(stay_id %in% rx_l$stay_id)]
out[, late_diu_iv := as.integer(stay_id %in% iv_l$stay_id)]
fwrite(out, "F:/openclaw_workspace/FB_DW_v31/diuretic_variants_2026-12-18.csv")
cat("diuretic_orig:", sum(out$diuretic_orig), " (", round(100*mean(out$diuretic_orig),1), "%)\n")
cat("diuretic_any:", sum(out$diuretic_any), "\n")
cat("cross-tab diuretic_orig vs diuretic_any:\n"); print(table(orig=out$diuretic_orig, early=out$diuretic_any))
cat("late diuretic among diuretic_any==0:", sum(out$late_diu[out$diuretic_any==0]), " / ", sum(out$diuretic_any==0), "\n")
cat("late diuretic among diuretic_orig==0:", sum(out$late_diu[out$diuretic_orig==0]), " / ", sum(out$diuretic_orig==0), "\n")
print(table(late=out$late_diu, early=out$diuretic_any))
cat("saved diuretic_variants_2026-12-18.csv\n")
