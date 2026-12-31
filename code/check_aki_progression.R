.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
library(data.table)
X <- fread("F:/openclaw_workspace/FB_DW_v31/fullcohort_fb_v31.csv")
A <- fread("F:/openclaw_workspace/FB_DW_v31/aki_stages_summary_v31.csv")
X <- merge(X, A, by="stay_id", all.x=TRUE)
X[, fbL := fb/1000]
X[, new_aki2 := as.integer(aki_72 < 2 & aki_7d_after >= 2)]
X[, new_aki1 := as.integer(aki_72 < 1 & aki_7d_after >= 1)]
cat("new AKI >=2 after 72h among aki_72<2:", sum(X$new_aki2, na.rm=TRUE), "/", sum(!is.na(X$new_aki2)), "\n")
cat("new AKI >=1 after 72h among aki_72<1:", sum(X$new_aki1, na.rm=TRUE), "/", sum(!is.na(X$new_aki1)), "\n")
for (y in c("new_aki2","new_aki1")) {
  cat("\n---", y, "---\n")
  m1 <- glm(as.formula(paste(y, "~ fbL + anchor_age + gender")), data=X, family=binomial); print(round(exp(cbind(OR=coef(m1), confint.default(m1))), 3))
  m2 <- glm(as.formula(paste(y, "~ fbL + anchor_age + gender + apsiii + sofa + sepsis + mv")), data=X, family=binomial); print(round(exp(cbind(OR=coef(m2), confint.default(m2))), 3))
}
