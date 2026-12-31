.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table); library(RPostgres)})
X <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_cohort_uf.csv")
con <- dbConnect(Postgres(), host="127.0.0.1", port=5432, user="postgres", dbname="mimiciv_v3")
w <- unique(X[, .(hadm_id=as.integer(hadm_id))])
dbWriteTable(con, "tmp_chf", as.data.frame(w), temporary=TRUE, overwrite=TRUE)
ch <- as.data.table(dbGetQuery(con, "select c.hadm_id, c.congestive_heart_failure, c.myocardial_infarct, c.diabetes_without_cc, c.diabetes_with_cc, c.renal_disease from mimiciv_derived.charlson c join tmp_chf t on t.hadm_id=c.hadm_id"))
dbDisconnect(con)
X <- merge(X, ch, by="hadm_id", all.x=TRUE)
for (v in c("congestive_heart_failure","myocardial_infarct","diabetes_without_cc","diabetes_with_cc","renal_disease")) {
  cat(v, "no:", round(100*mean(X[[v]][X$diuretic_any==0],na.rm=TRUE),1), "diu:", round(100*mean(X[[v]][X$diuretic_any==1],na.rm=TRUE),1), "\n")
}
