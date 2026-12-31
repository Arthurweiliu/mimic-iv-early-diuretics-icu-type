.libPaths(c('F:/openclaw_workspace/R_lib', .libPaths()))
library(data.table)
X <- fread('FB_DW_v31/cohort_v31_pre.csv')
cat('N=', nrow(X), ' nonRRT=', sum(X$rrt_flag==0), ' RRT=', sum(X$rrt_flag==1), '\n')
for (v in c('wt0','wt72','wt_delta','input_72','output_72','crrt_uf_raw','D_time','diff0','diff72')) {
  x <- X[[v]]
  cat(sprintf('%-12s min=%9.1f q1=%8.1f med=%8.1f q3=%8.1f max=%9.1f NA=%d\n', v,
      min(x,na.rm=TRUE), quantile(x,.25,na.rm=TRUE), median(x,na.rm=TRUE),
      quantile(x,.75,na.rm=TRUE), max(x,na.rm=TRUE), sum(is.na(x))))
}
cat('weights >250kg: wt0=', sum(X$wt0>250), ' wt72=', sum(X$wt72>250), '\n')
cat('weights <30kg:  wt0=', sum(X$wt0<30), ' wt72=', sum(X$wt72<30), '\n')
cat('|D_time| < 60: ', sum(X$D_time<60), ' > 76: ', sum(X$D_time>76), '\n')
cat('crrt_uf>0 among RRT:', sum(X$rrt_flag==1 & X$crrt_uf_raw>0), '/', sum(X$rrt_flag==1), '\n')
cat('bias quantiles:\n'); print(round(quantile(X$bias_uf, c(0,.01,.05,.25,.5,.75,.95,.99,1)),1))
cat('extreme bias |b|>20000:', sum(abs(X$bias_uf)>20000), '\n')
cat('top 5 |bias|:\n'); print(X[order(-abs(bias_uf))][1:5, .(stay_id, wt0, wt72, wt_delta, input_72, output_72, crrt_uf_raw, bias_uf)])
