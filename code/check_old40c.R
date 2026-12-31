.libPaths(c('F:/openclaw_workspace/R_lib', .libPaths()))
suppressMessages({library(data.table); library(RPostgres)})
old <- haven::read_dta('D:/FB&DW/statadw/weight_72_final.dta')
old <- as.data.table(old)
w <- fread('FB_DW_v31/weights_v31.csv')
d <- setdiff(old$stay_id, w$stay_id)
con <- dbConnect(Postgres(), host='127.0.0.1', port=5432, user='postgres', dbname='mimiciv_v3')
icu <- as.data.table(dbGetQuery(con, "select subject_id, stay_id, icu_intime, icu_outtime, los_icu from mimiciv_derived.icustay_detail"))
fst <- icu[order(subject_id, icu_intime, stay_id)][!duplicated(subject_id)]
wt <- as.data.table(dbGetQuery(con, sprintf("select stay_id, starttime, weight, weight_type from mimiciv_derived.weight_durations where stay_id in (%s)", paste(d, collapse=','))))
dbDisconnect(con)
cat('lost stays:', length(d), ' | in icustay_detail:', sum(d %in% icu$stay_id), ' | are first stays:', sum(d %in% fst$stay_id), ' | first & los>=3:', sum(d %in% fst[los_icu>=3]$stay_id), '\n')
print(icu[stay_id %in% d][1:10])
wt[, starttime := as.POSIXct(starttime, tz='UTC')]
wt <- merge(wt, icu[, .(stay_id, icu_intime)], by='stay_id', all.x=TRUE)
wt[, icu_intime := as.POSIXct(icu_intime, tz='UTC')]
wt[, h := floor(as.numeric(difftime(starttime, icu_intime, units='hours')))]
cat('weight rows for lost stays:', nrow(wt), ' by type:\n'); print(wt[, .N, by=weight_type])
print(wt[1:15, .(stay_id, starttime, weight, weight_type, h)])
