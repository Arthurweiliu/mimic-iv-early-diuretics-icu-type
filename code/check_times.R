.libPaths(c('F:/openclaw_workspace/R_lib', .libPaths()))
suppressMessages({library(data.table); library(haven); library(RPostgres)})
old <- as.data.table(read_dta('D:/FB&DW/statadw/weight_72_final.dta'))
con <- dbConnect(Postgres(), host='127.0.0.1', port=5432, user='postgres', dbname='mimiciv_v3')
icu <- as.data.table(dbGetQuery(con, "select stay_id, icu_intime from mimiciv_derived.icustay_detail"))
dbDisconnect(con)
OFF <- 87672
for (s in c(30608050, 30820524, 30653712)) {
  o <- old[stay_id==s]
  cat('\nstay', s, ' old ct0 as UTC:', format(as.POSIXct((o$ct0-OFF)*3600, origin='1970-01-01', tz='UTC')),
      ' old ct72:', format(as.POSIXct((o$ct72-OFF)*3600, origin='1970-01-01', tz='UTC')), '\n')
  cat('v3 icu_intime:', format(as.POSIXct(icu[stay_id==s]$icu_intime, tz='UTC')), '\n')
}
