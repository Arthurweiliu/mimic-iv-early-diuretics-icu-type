# ============================================================
# FB_DW v3.1 — full cohort AKI event check (for outcome selection)
# ============================================================
.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table); library(RPostgres)})
X <- fread("F:/openclaw_workspace/FB_DW_v31/fullcohort_fb_v31.csv")
con <- dbConnect(Postgres(), host="127.0.0.1", port=5432, user="postgres", dbname="mimiciv_v3")
win <- X[, .(stay_id = as.integer(stay_id), t0_h = floor(as.numeric(as.POSIXct(icu_intime, tz="UTC"))/3600), t1_h = floor(as.numeric(as.POSIXct(icu_intime, tz="UTC"))/3600) + 168)]
dbWriteTable(con, "tmp_full_aki", as.data.frame(win), temporary=TRUE, overwrite=TRUE)
dbExecute(con, "CREATE INDEX ON tmp_full_aki (stay_id)")
aki <- as.data.table(dbGetQuery(con, "
  SELECT k.stay_id,
    max(k.aki_stage) FILTER (WHERE floor(extract(epoch from k.charttime)/3600) BETWEEN w.t0_h AND w.t0_h + 72) AS aki_72,
    max(k.aki_stage) FILTER (WHERE floor(extract(epoch from k.charttime)/3600) > w.t0_h + 72 AND floor(extract(epoch from k.charttime)/3600) <= w.t1_h) AS aki_7d_after,
    max(k.aki_stage) FILTER (WHERE floor(extract(epoch from k.charttime)/3600) BETWEEN w.t0_h AND w.t1_h) AS aki_7d
  FROM mimiciv_derived.kdigo_stages k
  JOIN tmp_full_aki w ON k.stay_id = w.stay_id
  GROUP BY k.stay_id"))
dbDisconnect(con)
cat("aki rows=", nrow(aki), "\n")
print(table(aki$aki_72, useNA="ifany")); print(table(aki$aki_7d_after, useNA="ifany")); print(table(aki$aki_7d, useNA="ifany"))
fwrite(aki, "F:/openclaw_workspace/FB_DW_v31/aki_stages_summary_v31.csv")
X <- merge(X, aki, by="stay_id", all.x=TRUE)
X[, fbL := fb/1000]
for (outc in c("aki_72","aki_7d_after","aki_7d")) {
  for (cutv in c(1,2)) {
    y <- paste0(outc, "_ge", cutv)
    X[, (y) := as.integer(get(outc) >= cutv)]
  cat("\n--- outcome:", y, " events=", sum(X[[y]], na.rm=TRUE), "/", sum(!is.na(X[[y]])), "---\n")
  m0 <- glm(as.formula(paste(y, "~ fbL")), data=X, family=binomial); print(round(exp(cbind(OR=coef(m0), confint.default(m0))), 3))
  m1 <- glm(as.formula(paste(y, "~ fbL + anchor_age + gender")), data=X, family=binomial); print(round(exp(cbind(OR=coef(m1), confint.default(m1))), 3))
  m2 <- glm(as.formula(paste(y, "~ fbL + anchor_age + gender + apsiii + sofa + sepsis + mv")), data=X, family=binomial); print(round(exp(cbind(OR=coef(m2), confint.default(m2))), 3))
 }
}
