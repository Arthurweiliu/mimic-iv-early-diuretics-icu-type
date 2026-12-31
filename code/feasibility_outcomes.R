.libPaths(c('F:/openclaw_workspace/R_lib', .libPaths()))
suppressMessages({library(data.table); library(RPostgres)})
con <- dbConnect(Postgres(), host='127.0.0.1', port=5432, user='postgres', dbname='mimiciv_v3')
icu <- as.data.table(dbGetQuery(con, "select subject_id, stay_id, icu_intime, icu_outtime, los_icu, admission_age, dod, hospital_expire_flag from mimiciv_derived.icustay_detail"))
dbDisconnect(con)
icu[, icu_intime := as.POSIXct(icu_intime, tz='UTC')]
icu[, dod := as.Date(dod)]
setorder(icu, subject_id, icu_intime, stay_id)
fst <- icu[!duplicated(subject_id)]
c3 <- fst[los_icu >= 3]
c3[, d28 := fifelse(!is.na(dod) & dod <= as.Date(icu_intime) + 28, 1L, 0L)]
cat('first-stay los>=3 N=', nrow(c3), ' deaths28=', sum(c3$d28), ' hospital_death=', sum(c3$hospital_expire_flag), ' age<18=', sum(c3$admission_age<18), '\n')
X <- fread('F:/openclaw_workspace/FB_DW_v31/cohort_v31_pre.csv')
p <- icu[stay_id %in% X$stay_id]
p[, d28 := fifelse(!is.na(dod) & dod <= as.Date(icu_intime) + 28, 1L, 0L)]
cat('paired N=', nrow(p), ' deaths28=', sum(p$d28), ' hospital_death=', sum(p$hospital_expire_flag), '\n')
cat('age summary:', round(summary(p$admission_age),1), '\n')
cat('death28 by RRT: nonRRT=', sum(p$d28[p$stay_id %in% X$stay_id[X$rrt_flag==0]]), '/', sum(X$rrt_flag==0),
    ' RRT=', sum(p$d28[p$stay_id %in% X$stay_id[X$rrt_flag==1]]), '/', sum(X$rrt_flag==1), '\n')
