.libPaths(c('F:/openclaw_workspace/R_lib', .libPaths()))
suppressMessages({library(data.table); library(haven); library(RPostgres)})
old <- as.data.table(read_dta('D:/FB&DW/statadw/weight_72_final.dta'))
con <- dbConnect(Postgres(), host='127.0.0.1', port=5432, user='postgres', dbname='mimiciv_v3')
stays <- as.data.table(dbGetQuery(con, "select subject_id, stay_id, icu_intime, los_icu from mimiciv_derived.icustay_detail"))
subj <- as.data.table(dbGetQuery(con, "select subject_id from mimiciv_hosp.patients"))
dbDisconnect(con)
old[, in_v3_stay := stay_id %in% stays$stay_id]
cat('old n=', nrow(old), ' stay_id in v3 icustays=', sum(old$in_v3_stay), '\n')
miss <- old[in_v3_stay == FALSE]
cat('old-only count=', nrow(miss), '\n')
print(head(miss[, .(stay_id)]))
