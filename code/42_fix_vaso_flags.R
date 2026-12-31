.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table); library(RPostgres)})
p <- "F:/openclaw_workspace/FB_DW_v31/diuretic_v31_cohort_uf.csv"
X <- fread(p)
X[, icu_intime := as.POSIXct(icu_intime, tz="UTC")]
win <- X[, .(stay_id=as.integer(stay_id), intime_sec=as.numeric(icu_intime))]
con <- dbConnect(Postgres(), host="127.0.0.1", port=5432, user="postgres", dbname="mimiciv_v3")
dbWriteTable(con, "tmp_vasofix", as.data.frame(win), temporary=TRUE, overwrite=TRUE)
dbExecute(con, "CREATE INDEX ON tmp_vasofix (stay_id)")
v <- as.data.table(dbGetQuery(con, "
  SELECT v.stay_id,
         MAX(CASE WHEN v.dopamine IS NOT NULL THEN 1 ELSE 0 END) AS v_dopa2,
         MAX(CASE WHEN v.epinephrine IS NOT NULL THEN 1 ELSE 0 END) AS v_epi2,
         MAX(CASE WHEN v.norepinephrine IS NOT NULL THEN 1 ELSE 0 END) AS v_norepi2,
         MAX(CASE WHEN v.phenylephrine IS NOT NULL THEN 1 ELSE 0 END) AS v_phenyl2,
         MAX(CASE WHEN v.vasopressin IS NOT NULL THEN 1 ELSE 0 END) AS v_vaso2,
         MAX(CASE WHEN v.dobutamine IS NOT NULL THEN 1 ELSE 0 END) AS v_dobu2
  FROM mimiciv_derived.vasoactive_agent v
  JOIN tmp_vasofix w ON v.stay_id = w.stay_id
  WHERE extract(epoch from v.starttime) < w.intime_sec + 48*3600
    AND COALESCE(extract(epoch from v.endtime), extract(epoch from v.starttime)) > w.intime_sec
    AND (v.dopamine IS NOT NULL OR v.epinephrine IS NOT NULL OR v.norepinephrine IS NOT NULL
         OR v.phenylephrine IS NOT NULL OR v.vasopressin IS NOT NULL OR v.dobutamine IS NOT NULL)
  GROUP BY v.stay_id
"))
dbDisconnect(con)
cat("rows vaso fixed:", nrow(v), "\n")
X <- merge(X, v, by="stay_id", all.x=TRUE)
for (a in c("v_dopa","v_epi","v_norepi","v_phenyl","v_vaso","v_dobu")) {
  b <- paste0(a,"2")
  cat(a, "old NA", sum(is.na(X[[a]])), "new NA", sum(is.na(X[[b]])), "changed", sum(X[[a]]!=X[[b]], na.rm=TRUE), "\n")
  X[[a]] <- X[[b]]; X[[b]] <- NULL
}
fwrite(X, p)
cat("saved fixed dataset; v_norepi missing=", sum(is.na(X$v_norepi)), "\n")
