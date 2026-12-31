.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
library(data.table)
X <- fread("FB_DW_v31/cohort_v31_pre.csv")
X[, fb := input_72 - (output_72 + crrt_uf_raw)]
X[, fb_nouf := input_72 - output_72]
for (v in c("fb", "fb_nouf")) {
  cat("\n---", v, "---\n")
  cat("n=", nrow(X), " cor=", round(cor(X[[v]], X$wt_delta), 3),
      " spearman=", round(cor(X[[v]], X$wt_delta, method="spearman"), 3), "\n")
  m <- lm(wt_delta ~ X[[v]], data=X)
  print(round(summary(m)$coefficients, 4)); cat("R2=", round(summary(m)$r.squared, 3), " residSD=", round(summary(m)$sigma, 1), "\n")
}
cat("mean FB=", round(mean(X$fb),1), " mean dWt=", round(mean(X$wt_delta),1), " mean D=", round(mean(X$fb-X$wt_delta),1), "\n")
cat("D SD=", round(sd(X$fb-X$wt_delta),1), "\n")
