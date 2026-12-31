.libPaths(c('F:/openclaw_workspace/R_lib', .libPaths()))
suppressMessages({library(data.table); library(haven)})
old <- as.data.table(read_dta('D:/FB&DW/statadw/weight_72_final.dta'))
w <- fread('FB_DW_v31/weights_v31.csv')
d <- setdiff(old$stay_id, w$stay_id)
o <- old[stay_id %in% d]
cat('lost 40: old wt0==44.7:', sum(abs(o$wt0-44.7)<0.01), ' wt72==44.7:', sum(abs(o$wt72-44.7)<0.01),
    ' wt0==166.2:', sum(abs(o$wt0-166.2)<0.01), ' wt72==166.2:', sum(abs(o$wt72-166.2)<0.01), '\n')
cat('any boundary:', sum(abs(o$wt0-44.7)<0.01 | abs(o$wt72-44.7)<0.01 | abs(o$wt0-166.2)<0.01 | abs(o$wt72-166.2)<0.01) , 'of', nrow(o), '\n')
# all old cohort boundary counts
cat('all old: any boundary:', sum(abs(old$wt0-44.7)<0.01 | abs(old$wt72-44.7)<0.01 | abs(old$wt0-166.2)<0.01 | abs(old$wt72-166.2)<0.01), 'of', nrow(old), '\n')
