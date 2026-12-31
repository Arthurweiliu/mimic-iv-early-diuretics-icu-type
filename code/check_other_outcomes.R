.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
library(data.table)
X <- fread("F:/openclaw_workspace/FB_DW_v31/fullcohort_fb_v31.csv")
X[, fbL := fb/1000]
X[, icu_intime := as.POSIXct(icu_intime, tz="UTC")]
X[, icu_outtime := as.POSIXct(icu_outtime, tz="UTC")]
X[, los_d := as.numeric(difftime(icu_outtime, icu_intime, units="days"))]
cat("LOS summary:", round(quantile(X$los_d, c(.25,.5,.75,.9)),1), "\n")
X[, hospdeath := as.integer(hospital_expire_flag==1)]
for (outc in c("hospdeath")) {
  m2 <- glm(as.formula(paste(outc, "~ fbL + anchor_age + gender + apsiii + sofa + sepsis + mv")), data=X, family=binomial)
  print(round(exp(cbind(OR=coef(m2), confint.default(m2))), 3))
}
# prolonged ICU stay >7 days
X[, longlos := as.integer(los_d > 7)]
cat("longlos events:", sum(X$longlos), "/", nrow(X), "\n")
m2 <- glm(longlos ~ fbL + anchor_age + gender + apsiii + sofa + sepsis + mv, data=X, family=binomial)
print(round(exp(cbind(OR=coef(m2), confint.default(m2))), 3))
# linear log LOS
m <- lm(log(los_d) ~ fbL + anchor_age + gender + apsiii + sofa + sepsis + mv, data=X)
print(round(summary(m)$coefficients["fbL",],4))
