# Add Charlson components and create baseline table (diuretic vs no diuretic)
.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table); library(RPostgres)})
X <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_cohort_uf.csv")
con <- dbConnect(Postgres(), host="127.0.0.1", port=5432, user="postgres", dbname="mimiciv_v3")
win <- X[, .(hadm_id = as.integer(hadm_id))]
dbWriteTable(con, "tmp_charlson", as.data.frame(unique(win)), temporary=TRUE, overwrite=TRUE)
ch <- as.data.table(dbGetQuery(con, "
  SELECT c.hadm_id, c.congestive_heart_failure, c.myocardial_infarct, c.cerebrovascular_disease,
         c.chronic_pulmonary_disease, c.diabetes_without_cc, c.diabetes_with_cc, c.renal_disease,
         c.malignant_cancer, c.charlson_comorbidity_index
  FROM mimiciv_derived.charlson c
  JOIN tmp_charlson t ON t.hadm_id = c.hadm_id
"))
dbDisconnect(con)
X[, charlson_comorbidity_index := NULL]
X <- merge(X, ch, by="hadm_id", all.x=TRUE)
X[, age := as.numeric(anchor_age)]
X[, male := as.integer(gender=="M")]
X[, diu := factor(diuretic_any, levels=c(0,1), labels=c("No diuretic","Diuretic"))]
cat("N=", nrow(X), "\n")
# baseline table
vars <- c("age","male","weight","charlson_comorbidity_index","congestive_heart_failure","myocardial_infarct",
          "diabetes_with_cc","diabetes_without_cc","renal_disease","sofa_first","apsiii","sapsii","wbc_max","sepsis",
          "input_48","fb48_uf_mlkg","v_norepi","v_vaso")
tab <- rbindlist(lapply(vars, function(v) {
  a <- X[[v]][X$diuretic_any==0]; b <- X[[v]][X$diuretic_any==1]
  data.table(variable=v, no_diuretic=sprintf("%.1f (%.1f)", mean(a,na.rm=TRUE), sd(a,na.rm=TRUE)),
             diuretic=sprintf("%.1f (%.1f)", mean(b,na.rm=TRUE), sd(b,na.rm=TRUE)),
             p=format.pval(t.test(a,b)$p.value, digits=3),
             smd=round((mean(b,na.rm=TRUE)-mean(a,na.rm=TRUE))/sqrt((var(a,na.rm=TRUE)+var(b,na.rm=TRUE))/2),3))
}))
print(tab, nrows=100)
fwrite(tab, "F:/openclaw_workspace/FB_DW_v31/diuretic_v31_baseline_table.csv")
