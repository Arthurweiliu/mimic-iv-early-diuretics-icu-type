.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
library(data.table)
X <- fread("F:/openclaw_workspace/FB_DW_v31/fullcohort_fb_v31.csv")
X[, fbL := fb/1000]
X[, male := as.integer(gender=="M")]
models <- list(
  "unadj" = death28 ~ fbL,
  "age_sex" = death28 ~ fbL + anchor_age + male,
  "age_sex_apsiii" = death28 ~ fbL + anchor_age + male + apsiii,
  "age_sex_sofa" = death28 ~ fbL + anchor_age + male + sofa,
  "age_sex_apsiii_sepsis_mv" = death28 ~ fbL + anchor_age + male + apsiii + sepsis + mv,
  "age_sex_sofa_sepsis_mv" = death28 ~ fbL + anchor_age + male + sofa + sepsis + mv,
  "age_sex_admtype" = death28 ~ fbL + anchor_age + male + admission_type,
  "full" = death28 ~ fbL + anchor_age + male + apsiii + sofa + sepsis + mv + admission_type
)
for (nm in names(models)) {
  m <- glm(models[[nm]], data=X, family=binomial)
  b <- summary(m)$coefficients["fbL", ]
  cat(sprintf("%-28s OR=%.4f (%.4f-%.4f) p=%.3g n=%d\n", nm, exp(b[1]),
      exp(b[1]-1.96*b[2]), exp(b[1]+1.96*b[2]), b[4], nobs(m)))
}
