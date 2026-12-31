.libPaths(c('F:/openclaw_workspace/R_lib', .libPaths()))
suppressMessages({library(data.table); library(RPostgres)})
W <- fread('FB_DW_v31/weights_v31.csv'); X <- fread('FB_DW_v31/cohort_v31_pre.csv')
d <- setdiff(W$stay_id, X$stay_id)
con <- dbConnect(Postgres(), host='127.0.0.1', port=5432, user='postgres', dbname='mimiciv_v3')
icu <- as.data.table(dbGetQuery(con, "select stay_id, first_careunit, last_careunit, intime from mimiciv_icu.icustays"))
dbDisconnect(con)
icu[, in_cohort := stay_id %in% X$stay_id]
icu[, dropped := stay_id %in% d]
icu_s <- icu[stay_id %in% c(W$stay_id)]
cat('careunit distribution (weight-pair stays):\n')
print(dcast(icu_s[, .N, by=.(first_careunit, dropped)], first_careunit ~ dropped, value.var='N', fill=0))
cat('\ncohort first_careunit:\n')
print(icu_s[dropped==FALSE][, .N, by=first_careunit][order(-N)])
cat('\ndropped first_careunit:\n')
print(icu_s[dropped==TRUE][, .N, by=first_careunit][order(-N)])
fwrite(data.table(stay_id=d), 'FB_DW_v31/dropped_stay_ids.csv')
cat('dropped n=', length(d), '\n')
