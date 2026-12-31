.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table); library(RPostgres)})
X <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_cohort_uf.csv")
Y <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_time_split.csv")
con <- dbConnect(Postgres(), host="127.0.0.1", port=5432, user="postgres", dbname="mimiciv_v3")
icu <- as.data.table(dbGetQuery(con, "select stay_id, los from mimiciv_icu.icustays"))
dbDisconnect(con)
X <- merge(X, icu, by="stay_id", all.x=TRUE)
cat("before", nrow(X), "los<2", sum(X$los < 2, na.rm=TRUE), "\n")
drop <- X[los < 2, stay_id]
X <- X[is.na(los) | los >= 2]
X[, los := NULL]
Y <- Y[!stay_id %in% drop]
cat("after", nrow(X), "time_split", nrow(Y), "\n")
fwrite(X, "F:/openclaw_workspace/FB_DW_v31/diuretic_v31_cohort_uf.csv")
fwrite(Y, "F:/openclaw_workspace/FB_DW_v31/diuretic_v31_time_split.csv")
