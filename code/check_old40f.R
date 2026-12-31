.libPaths(c('F:/openclaw_workspace/R_lib', .libPaths()))
suppressMessages({library(data.table); library(RPostgres)})
old <- as.data.table(haven::read_dta('D:/FB&DW/statadw/weight_72_final.dta'))
w <- fread('FB_DW_v31/weights_v31.csv')
d <- setdiff(old$stay_id, w$stay_id)
target <- head(d, 6)
con <- dbConnect(Postgres(), host='127.0.0.1', port=5432, user='postgres', dbname='mimiciv_v3')
icu <- as.data.table(dbGetQuery(con, sprintf("select stay_id, icu_intime from mimiciv_derived.icustay_detail where stay_id in (%s)", paste(target, collapse=','))))
wt <- as.data.table(dbGetQuery(con, sprintf("select stay_id, starttime, weight, weight_type from mimiciv_derived.weight_durations where stay_id in (%s) and weight_type='daily'", paste(target, collapse=','))))
dbDisconnect(con)
wt[, starttime := as.POSIXct(starttime, tz='UTC')]
wt <- merge(wt, icu, by='stay_id'); wt[, icu_intime := as.POSIXct(icu_intime, tz='UTC')]
wt[, td := floor(as.numeric(difftime(starttime, icu_intime, units='hours')))]
for (s in target) {
  cat('\n--- stay', s, '---\n')
  print(old[stay_id==s, .(wt0, ct0, wt72, ct72, D_time, diff0, diff72)])
  print(wt[stay_id==s, .(starttime, weight, td)])
}
