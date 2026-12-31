# CCE figure export: 600 dpi TIFF
.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
library(data.table)
OUT <- "F:/openclaw_workspace/FB_DW_diuretic_CCE_submission/03_Figures"
# Figure 1
tiff(file.path(OUT, "Figure1.tiff"), width=1800, height=1100, units="px", res=600, compression="lzw")
par(mar=c(1,1,1,1)); plot.new(); plot.window(xlim=c(0,100), ylim=c(0,100))
box <- function(x0,y0,x1,y1,lab, cex=0.85) { rect(x0,y0,x1,y1, border="black", lwd=1.2); text((x0+x1)/2,(y0+y1)/2,lab, cex=cex) }
arrow <- function(x0,y0,x1,y1) arrows(x0,y0,x1,y1, length=0.08, lwd=1.2)
box(20,78,80,92,"MIMIC-IV v3.1\nFirst ICU stay per patient (n = 65,366)")
arrow(50,78,50,68); box(15,56,85,68,"Excluded (n = 53,871)\nICU LOS < 48 h; no vasoactive agent within 48 h")
arrow(50,56,50,46); box(20,34,80,46,"Analytic cohort (n = 11,495)")
arrow(35,34,25,22); arrow(65,34,75,22)
box(5,8,45,22,"Early loop diuretic\n(n = 5,967)"); box(55,8,95,22,"No early diuretic\n(n = 5,528)")
dev.off()
# Figure 2
T2 <- fread("F:/openclaw_workspace/FB_DW_v31/Table2_association_v2.csv")
T2[, idx := .I]
tiff(file.path(OUT, "Figure2.tiff"), width=2000, height=1400, units="px", res=600, compression="lzw")
par(mar=c(5,10,2,2))
plot(T2$OR, T2$idx, log="x", xlim=c(0.45,1.05), ylim=c(0.5,nrow(T2)+0.5), yaxt="n", ylab="", xlab="Odds ratio (log scale)", pch=19, cex=1.2)
segments(T2$lo, T2$idx, T2$hi, T2$idx, lwd=1.5); abline(v=1, lty=2, col="grey40")
axis(2, at=T2$idx, labels=T2$analysis, las=1, cex.axis=0.8)
text(0.47, T2$idx, sprintf("%.2f (%.2f–%.2f)", T2$OR, T2$lo, T2$hi), pos=4, cex=0.8)
dev.off()
cat("tiff figures written\n")
