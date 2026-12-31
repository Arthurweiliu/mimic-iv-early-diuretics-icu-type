.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
library(data.table)
X <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_cohort_uf.csv")
Y <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_time_split.csv")
vs <- c("v_dopa","v_epi","v_norepi","v_phenyl","v_vaso","v_dobu")
for (v in vs) Y[, (v) := NULL]
Y <- merge(Y, X[, c("stay_id", vs), with=FALSE], by="stay_id", all.x=TRUE)
fwrite(Y, "F:/openclaw_workspace/FB_DW_v31/diuretic_v31_time_split.csv")
cat("synced\n")
