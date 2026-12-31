# Add CRRT ultrafiltration (net patient fluid removal) to 48h fluid balance in diuretic cohort
.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table); library(RPostgres)})
X <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_cohort.csv")
X[, icu_intime := as.POSIXct(icu_intime, tz="UTC", format="%Y-%m-%dT%H:%M:%SZ")]
X[, t0_h := floor(as.numeric(icu_intime)/3600)]
X[, t1_h := t0_h + 48]
win <- X[, .(stay_id=as.integer(stay_id), t0_h, t1_h)]
con <- dbConnect(Postgres(), host="127.0.0.1", port=5432, user="postgres", dbname="mimiciv_v3")
dbWriteTable(con, "tmp_uf_win", as.data.frame(win), temporary=TRUE, overwrite=TRUE)
dbExecute(con, "CREATE INDEX ON tmp_uf_win (stay_id)")
uf <- as.data.table(dbGetQuery(con, "
  SELECT c.stay_id, SUM(c.ultrafiltrate_output) AS uf48, COUNT(*) AS n_uf
  FROM mimiciv_derived.crrt c
  JOIN tmp_uf_win w ON c.stay_id = w.stay_id
  WHERE floor(extract(epoch from c.charttime)/3600) BETWEEN w.t0_h AND w.t1_h
  GROUP BY c.stay_id
"))
dbDisconnect(con)
cat("stays with CRRT UF records:", nrow(uf), "\n")
print(summary(uf$uf48))
X <- merge(X, uf, by="stay_id", all.x=TRUE)
X[, uf48 := fifelse(is.na(uf48), 0, uf48)]
X[, fb48_uf := input_48 - (output_48 + uf48)]
X[, fb48_uf_mlkg := fb48_uf / weight]
X[, fb_positive_uf := as.integer(fb48_uf_mlkg >= 0)]
cat("UF>0 stays:", sum(X$uf48>0), " | median UF among >0:", median(X$uf48[X$uf48>0]), "\n")
cat("missing fb48_uf_mlkg:", sum(is.na(X$fb48_uf_mlkg)), "\n")
print(table(X$fb_positive, X$fb_positive_uf, useNA="ifany"))
fwrite(X, "F:/openclaw_workspace/FB_DW_v31/diuretic_v31_cohort_uf.csv")
