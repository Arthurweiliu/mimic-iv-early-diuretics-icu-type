# Time-split sensitivity: exposure 0-24h vs fluid balance 24-48h; and baseline FB 0-24h + 24-48h new diuretic
.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table); library(RPostgres)})
X <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_cohort_uf.csv")
X[, t0_h := as.numeric(t0_h)]
X[, t24_h := t0_h + 24]
X[, t48_h := t0_h + 48]
X[, intime_sec := as.numeric(as.POSIXct(icu_intime, tz="UTC", format="%Y-%m-%dT%H:%M:%SZ"))]
win <- X[, .(stay_id = as.integer(stay_id), hadm_id = as.integer(hadm_id), t0_h, t24_h, t48_h, intime_sec)]
con <- dbConnect(Postgres(), host="127.0.0.1", port=5432, user="postgres", dbname="mimiciv_v3")
dbWriteTable(con, "tmp_split", as.data.frame(win), temporary=TRUE, overwrite=TRUE)
dbExecute(con, "CREATE INDEX ON tmp_split (stay_id)")
dbExecute(con, "CREATE INDEX ON tmp_split (hadm_id)")
cat("querying prescriptions split...\n")
pre <- as.data.table(dbGetQuery(con, "
  SELECT w.stay_id,
    MAX(CASE WHEN extract(epoch from pr.starttime) >= w.intime_sec
              AND extract(epoch from pr.starttime) < w.intime_sec + 24*3600
             THEN 1 ELSE 0 END) AS diu_pre_rx,
    MAX(CASE WHEN extract(epoch from pr.starttime) >= w.intime_sec + 24*3600
              AND extract(epoch from pr.starttime) < w.intime_sec + 48*3600
             THEN 1 ELSE 0 END) AS diu_post_rx
  FROM tmp_split w
  JOIN mimiciv_hosp.prescriptions pr ON pr.hadm_id = w.hadm_id
  WHERE (lower(pr.drug) LIKE 'furosemide%' OR lower(pr.drug) LIKE 'torsemide%' OR lower(pr.drug) LIKE 'bumetanide%')
    AND extract(epoch from pr.starttime) >= w.intime_sec
    AND extract(epoch from pr.starttime) < w.intime_sec + 48*3600
  GROUP BY w.stay_id
"))
cat("diuretic rx pre/post rows:", nrow(pre), "\n")
cat("querying input split...\n")
inp <- as.data.table(dbGetQuery(con, "
  WITH ev AS (
    SELECT i.stay_id, w.t0_h, w.t24_h, w.t48_h, w.intime_sec, i.amountuom, i.amount, i.itemid,
           extract(epoch from i.starttime) AS start_epoch,
           floor(extract(epoch from i.endtime)/3600) AS h
    FROM mimiciv_icu.inputevents i JOIN tmp_split w ON i.stay_id = w.stay_id
    WHERE (lower(i.amountuom) IN ('ml','l') OR i.itemid IN (221794,228340,229639))
      AND floor(extract(epoch from i.endtime)/3600) BETWEEN w.t0_h AND w.t48_h
  )
  SELECT stay_id,
    SUM(CASE WHEN lower(amountuom) IN ('ml','l') AND h BETWEEN t0_h AND t24_h
             THEN (CASE WHEN amountuom='L' THEN amount*1000 ELSE amount END) ELSE 0 END) AS input_0_24,
    SUM(CASE WHEN lower(amountuom) IN ('ml','l') AND h > t24_h AND h <= t48_h
             THEN (CASE WHEN amountuom='L' THEN amount*1000 ELSE amount END) ELSE 0 END) AS input_24_48,
    MAX(CASE WHEN itemid IN (221794,228340,229639)
              AND start_epoch >= intime_sec AND start_epoch < intime_sec + 24*3600 THEN 1 ELSE 0 END) AS diu_pre_iv,
    MAX(CASE WHEN itemid IN (221794,228340,229639)
              AND start_epoch >= intime_sec + 24*3600 AND start_epoch < intime_sec + 48*3600 THEN 1 ELSE 0 END) AS diu_post_iv
  FROM ev GROUP BY stay_id
"))
cat("input split rows:", nrow(inp), "\n")
cat("querying output split...\n")
out <- as.data.table(dbGetQuery(con, "
  WITH ev AS (
    SELECT o.stay_id, w.t0_h, w.t24_h, w.t48_h, o.value,
           floor(extract(epoch from o.charttime)/3600) AS h
    FROM mimiciv_icu.outputevents o JOIN tmp_split w ON o.stay_id = w.stay_id
    WHERE floor(extract(epoch from o.charttime)/3600) BETWEEN w.t0_h AND w.t48_h
  )
  SELECT stay_id,
    SUM(CASE WHEN h BETWEEN t0_h AND t24_h THEN value ELSE 0 END) AS output_0_24,
    SUM(CASE WHEN h > t24_h AND h <= t48_h THEN value ELSE 0 END) AS output_24_48
  FROM ev GROUP BY stay_id
"))
cat("output split rows:", nrow(out), "\n")
cat("querying crrt split...\n")
uf <- as.data.table(dbGetQuery(con, "
  SELECT c.stay_id,
    SUM(CASE WHEN floor(extract(epoch from c.charttime)/3600) BETWEEN w.t0_h AND w.t24_h THEN c.ultrafiltrate_output ELSE 0 END) AS uf_0_24,
    SUM(CASE WHEN floor(extract(epoch from c.charttime)/3600) > w.t24_h AND floor(extract(epoch from c.charttime)/3600) <= w.t48_h THEN c.ultrafiltrate_output ELSE 0 END) AS uf_24_48,
    COUNT(*) AS n_crrt
  FROM mimiciv_derived.crrt c JOIN tmp_split w ON c.stay_id = w.stay_id
  WHERE floor(extract(epoch from c.charttime)/3600) BETWEEN w.t0_h AND w.t48_h
  GROUP BY c.stay_id
"))
cat("crrt split rows:", nrow(uf), "\n")
dbDisconnect(con)

X <- merge(X, pre, by="stay_id", all.x=TRUE)
X <- merge(X, inp, by="stay_id", all.x=TRUE)
X <- merge(X, out, by="stay_id", all.x=TRUE)
X <- merge(X, uf, by="stay_id", all.x=TRUE)
X[, diu_pre := as.integer((!is.na(diu_pre_rx) & diu_pre_rx==1) | (!is.na(diu_pre_iv) & diu_pre_iv==1))]
X[, diu_post := as.integer((!is.na(diu_post_rx) & diu_post_rx==1) | (!is.na(diu_post_iv) & diu_post_iv==1))]
X[, uf_0_24 := fifelse(is.na(uf_0_24), 0, uf_0_24)]
X[, uf_24_48 := fifelse(is.na(uf_24_48), 0, uf_24_48)]
X[, fb_0_24 := input_0_24 - (output_0_24 + uf_0_24)]
X[, fb_24_48 := input_24_48 - (output_24_48 + uf_24_48)]
X[, fb019_kg := fb_0_24 / weight]
X[, fb2448_kg := fb_24_48 / weight]
X[, fb0_24_pos := as.integer(fb019_kg >= 0)]
X[, fb24_48_pos := as.integer(fb2448_kg >= 0)]
X[, new_diu_post := as.integer(diu_post==1 & diu_pre==0)]
cat("diu_pre:", sum(X$diu_pre), " diu_post:", sum(X$diu_post), " new post among pre=0:", sum(X$new_diu_post), "\n")
cat("missing fb0_24:", sum(is.na(X$fb019_kg)), " missing fb24_48:", sum(is.na(X$fb2448_kg)), "\n")
fwrite(X, "F:/openclaw_workspace/FB_DW_v31/diuretic_v31_time_split.csv")
cat("saved diuretic_v31_time_split.csv\n")
