.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
library(data.table)
X <- fread("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_cohort_uf.csv")
X[, male := as.integer(gender=="M")]; X[, age := as.numeric(anchor_age)]
covs <- c("age","male","weight","charlson_comorbidity_index","sofa_first","apsiii","sapsii","wbc_max","sepsis","input_48","v_dopa","v_epi","v_norepi","v_phenyl","v_vaso","v_dobu")
D <- X[complete.cases(X[, ..covs]) & !is.na(X$fb48_uf_mlkg) & !is.na(X$fb_positive_uf)]
cat("D N=", nrow(D), " CRRT records:", sum(!is.na(D$n_uf)), " UF>0:", sum(D$uf48>0), "\n")
cat("FB<0 and UF>0:", sum(D$fb_positive_uf==0 & D$uf48>0), " FB<0 and no UF:", sum(D$fb_positive_uf==0 & D$uf48==0), "\n")
fit_int <- function(D, label="") {
  m <- glm(hospital_expire_flag ~ diuretic_any * fb_positive_uf + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + input_48 + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu, data=D, family=binomial)
  s <- summary(m)$coefficients
  cat("\n---", label, "N=", nrow(D), "---\n")
  print(round(s[grep("diuretic_any|fb_positive_uf", rownames(s)),],4))
  for (fb in c(0,1)) {
    dd <- D[fb_positive_uf==fb]
    if (nrow(dd) < 50) next
    mm <- glm(hospital_expire_flag ~ diuretic_any + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis + input_48 + v_dopa + v_epi + v_norepi + v_phenyl + v_vaso + v_dobu, data=dd, family=binomial)
    b <- summary(mm)$coefficients["diuretic_any",]
    cat(sprintf("  FB=%d n=%d deaths=%d OR=%.3f (%.3f-%.3f) p=%.3g\n", fb, nrow(dd), sum(dd$hospital_expire_flag), exp(b[1]), exp(b[1]-1.96*b[2]), exp(b[1]+1.96*b[2]), b[4]))
  }
}
fit_int(D[uf48==0], "Excluding CRRT UF>0")
fit_int(D[is.na(n_uf)], "Excluding any CRRT record")
# within FB<0: CRRT vs no CRRT
cat("\nFB<0 CRRT subgroup: n=", sum(D$fb_positive_uf==0 & D$uf48>0), " deaths=", sum(D$hospital_expire_flag[D$fb_positive_uf==0 & D$uf48>0]), "\n")
cat("FB<0 non-CRRT: n=", sum(D$fb_positive_uf==0 & D$uf48==0), " deaths=", sum(D$hospital_expire_flag[D$fb_positive_uf==0 & D$uf48==0]), "\n")
