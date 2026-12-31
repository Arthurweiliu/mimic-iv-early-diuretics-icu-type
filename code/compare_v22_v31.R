.libPaths(c('F:/openclaw_workspace/R_lib', .libPaths()))
suppressMessages({library(data.table); library(haven)})
old <- as.data.table(read_dta('D:/FB&DW/statadw/weight_72_final.dta'))
uf <- as.data.table(readRDS('F:/openclaw_workspace/crrt_uf_data.rds'))
old <- merge(old, uf[, .(stay_id, total_uf)], by='stay_id', all.x=TRUE)
old[, crrt_uf := fifelse(!is.na(total_uf) & total_uf > 0, total_uf, 0)]
old[, fb_uf := input_72 - (output_72 + crrt_uf)]
old[, bias_raw := wt_delta - fb_uf]
new <- fread('F:/openclaw_workspace/FB_DW_v31/cohort_v31_pre.csv')
cat('old n=', nrow(old), 'new n=', nrow(new), '\n')
ov <- intersect(old$stay_id, new$stay_id)
cat('overlap stay_id:', length(ov), ' old-only:', length(setdiff(old$stay_id,new$stay_id)), ' new-only:', length(setdiff(new$stay_id, old$stay_id)), '\n')
ba <- function(x){x<-x[is.finite(x)]; c(n=length(x), mean=mean(x), sd=sd(x), loa_l=mean(x)-1.96*sd(x), loa_u=mean(x)+1.96*sd(x), within=100*mean(abs(x)<=1500))}
cat('old raw bias (UF added, no winsor):\n'); print(round(ba(old$bias_raw),1))
cat('new all raw bias (UF added):\n'); print(round(ba(new$bias_uf),1))
if (length(ov)>0) {
  o2 <- old[stay_id %in% ov]; n2 <- new[stay_id %in% ov]
  cat('overlap old raw:\n'); print(round(ba(o2$bias_raw),1))
  cat('overlap new raw:\n'); print(round(ba(n2$bias_uf),1))
}
