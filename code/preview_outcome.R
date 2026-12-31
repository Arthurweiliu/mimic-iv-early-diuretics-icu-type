.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table); library(RPostgres)})
X <- fread("FB_DW_v31/cohort_v31_pre.csv")
con <- dbConnect(Postgres(), host="127.0.0.1", port=5432, user="postgres", dbname="mimiciv_v3")
icu <- as.data.table(dbGetQuery(con, sprintf("select stay_id, subject_id, icu_intime, dod, hospital_expire_flag, admission_age from mimiciv_derived.icustay_detail where stay_id in (%s)", paste(X$stay_id, collapse=","))))
pat <- as.data.table(dbGetQuery(con, sprintf("select subject_id, anchor_age, gender from mimiciv_hosp.patients where subject_id in (%s)", paste(unique(icu$subject_id), collapse=","))))
dbDisconnect(con)
icu[, icu_intime := as.POSIXct(icu_intime, tz="UTC")]
icu[, dod := as.Date(dod)]
icu[, death28 := as.integer(!is.na(dod) & dod <= as.Date(icu_intime) + 28)]
icu <- merge(icu, pat, by="subject_id", all.x=TRUE)
X <- merge(X, icu[, .(stay_id, death28, anchor_age, gender)], by="stay_id")
X[, fb := input_72 - (output_72 + crrt_uf_raw)]
X[, fbL := fb/1000]
cat("death28:", sum(X$death28), "/", nrow(X), "\n")
m0 <- glm(death28 ~ fbL, data=X, family=binomial)
m1 <- glm(death28 ~ fbL + anchor_age + gender, data=X, family=binomial)
print(round(exp(cbind(OR=coef(m0), confint.default(m0))), 3))
print(round(exp(cbind(OR=coef(m1), confint.default(m1))), 3))
cat("FB by death: median alive=", median(X$fbL[X$death28==0]), " dead=", median(X$fbL[X$death28==1]), "\n")
