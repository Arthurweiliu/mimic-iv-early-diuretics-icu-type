.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table); library(RPostgres)})
X <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_cohort_uf.csv")
X[, male := as.integer(gender=="M")]
con <- dbConnect(Postgres(), host="127.0.0.1", port=5432, user="postgres", dbname="mimiciv_v3")
w <- unique(X[, .(hadm_id=as.integer(hadm_id))])
dbWriteTable(con, "tmp_t1", as.data.frame(w), temporary=TRUE, overwrite=TRUE)
ch <- as.data.table(dbGetQuery(con, "select c.hadm_id, c.congestive_heart_failure, c.myocardial_infarct, c.diabetes_without_cc, c.diabetes_with_cc, c.renal_disease from mimiciv_derived.charlson c join tmp_t1 t on t.hadm_id=c.hadm_id"))
dbDisconnect(con)
X <- merge(X, ch, by="hadm_id", all.x=TRUE)
n1 <- sum(X$diuretic_any==1); n0 <- sum(X$diuretic_any==0)
ms <- function(x) sprintf("%.1f (%.1f)", mean(x, na.rm=TRUE), sd(x, na.rm=TRUE))
np <- function(x) sprintf("%d (%.1f)", sum(x==1, na.rm=TRUE), 100*mean(x==1, na.rm=TRUE))
smd <- function(x, binary=FALSE) {
  a <- x[X$diuretic_any==0]; b <- x[X$diuretic_any==1]
  (mean(b,na.rm=TRUE)-mean(a,na.rm=TRUE))/sqrt((var(a,na.rm=TRUE)+var(b,na.rm=TRUE))/2)
}
rows <- list(
 c("Age, years", ms(X$anchor_age[X$diuretic_any==0]), ms(X$anchor_age[X$diuretic_any==1])),
 c("Male, n (%)", np(X$male[X$diuretic_any==0]), np(X$male[X$diuretic_any==1])),
 c("Weight, kg", ms(X$weight[X$diuretic_any==0]), ms(X$weight[X$diuretic_any==1])),
 c("Charlson comorbidity index", ms(X$charlson_comorbidity_index[X$diuretic_any==0]), ms(X$charlson_comorbidity_index[X$diuretic_any==1])),
 c("Congestive heart failure, n (%)", np(X$congestive_heart_failure[X$diuretic_any==0]), np(X$congestive_heart_failure[X$diuretic_any==1])),
 c("Myocardial infarction, n (%)", np(X$myocardial_infarct[X$diuretic_any==0]), np(X$myocardial_infarct[X$diuretic_any==1])),
 c("Diabetes without complications, n (%)", np(X$diabetes_without_cc[X$diuretic_any==0]), np(X$diabetes_without_cc[X$diuretic_any==1])),
 c("Diabetes with complications, n (%)", np(X$diabetes_with_cc[X$diuretic_any==0]), np(X$diabetes_with_cc[X$diuretic_any==1])),
 c("Renal disease, n (%)", np(X$renal_disease[X$diuretic_any==0]), np(X$renal_disease[X$diuretic_any==1])),
 c("SOFA, first day", ms(X$sofa_first[X$diuretic_any==0]), ms(X$sofa_first[X$diuretic_any==1])),
 c("APS-III", ms(X$apsiii[X$diuretic_any==0]), ms(X$apsiii[X$diuretic_any==1])),
 c("SAPS-II", ms(X$sapsii[X$diuretic_any==0]), ms(X$sapsii[X$diuretic_any==1])),
 c("WBC max (10^9/L)", ms(X$wbc_max[X$diuretic_any==0]), ms(X$wbc_max[X$diuretic_any==1])),
 c("Sepsis, n (%)", np(X$sepsis[X$diuretic_any==0]), np(X$sepsis[X$diuretic_any==1])),
 c("48-h fluid intake, mL", ms(X$input_48[X$diuretic_any==0]), ms(X$input_48[X$diuretic_any==1])),
 c("48-h fluid balance, mL/kg", ms(X$fb48_uf_mlkg[X$diuretic_any==0]), ms(X$fb48_uf_mlkg[X$diuretic_any==1])),
 c("Dopamine, n (%)", np(X$v_dopa[X$diuretic_any==0]), np(X$v_dopa[X$diuretic_any==1])),
 c("Dobutamine, n (%)", np(X$v_dobu[X$diuretic_any==0]), np(X$v_dobu[X$diuretic_any==1])),
 c("Epinephrine, n (%)", np(X$v_epi[X$diuretic_any==0]), np(X$v_epi[X$diuretic_any==1])),
 c("Norepinephrine, n (%)", np(X$v_norepi[X$diuretic_any==0]), np(X$v_norepi[X$diuretic_any==1])),
 c("Phenylephrine, n (%)", np(X$v_phenyl[X$diuretic_any==0]), np(X$v_phenyl[X$diuretic_any==1])),
 c("Vasopressin, n (%)", np(X$v_vaso[X$diuretic_any==0]), np(X$v_vaso[X$diuretic_any==1]))
)
vars <- c("anchor_age","male","weight","charlson_comorbidity_index","congestive_heart_failure","myocardial_infarct","diabetes_without_cc","diabetes_with_cc","renal_disease","sofa_first","apsiii","sapsii","wbc_max","sepsis","input_48","fb48_uf_mlkg","v_dopa","v_dobu","v_epi","v_norepi","v_phenyl","v_vaso")
smds <- sapply(vars, function(v) round(smd(X[[v]]), 2))
lines <- c(
"## Table 1. Baseline characteristics of patients with and without new early loop diuretic initiation",
"",
paste0("| Variable | No early diuretic (n=", format(n0,big.mark=","), ") | Early diuretic (n=", format(n1,big.mark=","), ") | SMD |"),
"|---|---:|---:|---:|")
for (i in seq_along(rows)) lines <- c(lines, paste0("| ", rows[[i]][1], " | ", rows[[i]][2], " | ", rows[[i]][3], " | ", smds[i], " |"))
lines <- c(lines, "",
"Values are mean (SD) unless otherwise indicated. SMD, standardized mean difference; SOFA, Sequential Organ Failure Assessment; APS-III, Acute Physiology Score III; SAPS-II, Simplified Acute Physiology Score II; WBC, white blood cell count.")
writeLines(lines, "F:/openclaw_workspace/FB_DW_v31/Table1_JCM.md", useBytes=TRUE)
cat(paste(lines, collapse="\n"), "\n")
