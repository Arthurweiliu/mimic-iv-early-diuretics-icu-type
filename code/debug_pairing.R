.libPaths(c('F:/openclaw_workspace/R_lib', .libPaths()))
suppressMessages({library(data.table); library(RPostgres)})
con <- dbConnect(Postgres(), host='127.0.0.1', port=5432, user='postgres', dbname='mimiciv_v3')
icu <- as.data.table(dbGetQuery(con, "select stay_id, icu_intime from mimiciv_derived.icustay_detail where stay_id=30608050"))
wt <- as.data.table(dbGetQuery(con, "select stay_id, starttime, weight from mimiciv_derived.weight_durations where stay_id=30608050 and weight_type='daily'"))
dbDisconnect(con)
print(icu); print(attributes(icu$icu_intime))
icu[, icu_intime := as.POSIXct(icu_intime, tz='UTC')]
hour_of <- function(t) floor(as.numeric(as.POSIXct(t, tz = 'UTC')) / 3600)
print(as.numeric(icu$icu_intime)); print(hour_of(icu$icu_intime))
wt[, charttime := as.POSIXct(starttime, tz='UTC')]
print(attributes(wt$charttime)); print(as.numeric(wt$charttime)); print(hour_of(wt$charttime))
wt[, charttime := as.POSIXct(floor(as.numeric(charttime)/3600)*3600, origin='1970-01-01', tz='UTC')]
wt[, charttime_h := hour_of(charttime)]
wt[, td := charttime_h - hour_of(icu$icu_intime)]
print(wt[, .(charttime, weight, charttime_h, td)])
