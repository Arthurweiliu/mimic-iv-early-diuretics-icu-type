.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table); library(splines)})
X <- readRDS("F:/openclaw_workspace/FB_DW_v31/diuretic_v31_extra_2026-12-18.rds")
X[, male := as.integer(gender=="M")]; X[, age := as.numeric(anchor_age)]
covs <- c("age","male","weight","charlson_comorbidity_index","sofa_first","apsiii","sapsii","wbc_max","sepsis")
D <- X[complete.cases(X[, ..covs]) & !is.na(X$hospital_expire_flag)]
D2 <- D[!is.na(D$fb_positive_uf)]
m <- glm(hospital_expire_flag ~ diuretic_any * ns(fb48_uf_mlkg, df=3) + age + male + weight + charlson_comorbidity_index + sofa_first + apsiii + sapsii + wbc_max + sepsis, data=D2, family=binomial)
q <- quantile(D2$fb48_uf_mlkg, c(0.01, 0.99))
grid <- seq(q[1], q[2], length.out=200)
base <- D2[, .(age=mean(age), male=mean(male), weight=mean(weight), charlson_comorbidity_index=mean(charlson_comorbidity_index), sofa_first=mean(sofa_first), apsiii=mean(apsiii), sapsii=mean(sapsii), wbc_max=mean(wbc_max), sepsis=mean(sepsis))]
nd <- rbind(cbind(base, data.table(fb48_uf_mlkg=grid, diuretic_any=1)), cbind(base, data.table(fb48_uf_mlkg=grid, diuretic_any=0)))
Xm <- model.matrix(delete.response(terms(m)), data=nd)
b <- coef(m); V <- vcov(m)
nr <- length(grid)
logor <- Xm[1:nr,,drop=FALSE] %*% b - Xm[(nr+1):(2*nr),,drop=FALSE] %*% b
Dm <- Xm[1:nr,,drop=FALSE] - Xm[(nr+1):(2*nr),,drop=FALSE]
se <- sqrt(rowSums((Dm %*% V) * Dm))
png("F:/openclaw_workspace/FB_DW_v31/FigureS1_FB_spline.png", width=1200, height=900, res=150)
par(mar=c(4.5,4.5,2,1))
plot(grid, exp(logor), type="l", log="y", col="#1f4e79", lwd=2, ylim=range(exp(logor-1.96*se), exp(logor+1.96*se)), xlab="48-h fluid balance (mL/kg/48 h)", ylab="Adjusted OR (log scale)", main="")
mtext("Early loop diuretic and in-hospital mortality across 48-h fluid balance", side=3, line=1.2, cex=0.85)
polygon(c(grid, rev(grid)), c(exp(logor-1.96*se), rev(exp(logor+1.96*se))), col=rgb(31,78,121,alpha=0.22,maxColorValue=255), border=NA)
lines(grid, exp(logor), col="#1f4e79", lwd=2)
lines(grid, exp(logor-1.96*se), col="#1f4e79", lwd=1, lty=2)
lines(grid, exp(logor+1.96*se), col="#1f4e79", lwd=1, lty=2)
abline(h=1, lty=2, col="grey40"); abline(v=0, lty=3, col="grey60")
rug(range(grid), side=3, col="grey70")
dev.off()
cat("saved FigureS1_FB_spline.png\n")
cat("LRT p=0.0646; grid range", q, "\n")
