# JCM Figure 2: improved two-panel forest plot
library(data.table)
OUT <- "F:/openclaw_workspace/FB_DW_v31/figures_JCM"
T2 <- fread("F:/openclaw_workspace/FB_DW_v31/Table2_association_v2.csv")
T2[, lab := c("Unadjusted", "+ Demographics/Charlson", "+ Severity/labs (primary)", "+ 48-h fluid intake (sens.)", "+ Vasopressor type (sens.)", "PSM (4,478 pairs)", "IPTW", "IPTW + covariates (DR)")]
T3 <- fread("F:/openclaw_workspace/FB_DW_v31/Table3_interaction_v2.csv")
T3[, lab := c("FB < 0 (n = 1,726)", "FB ≥ 0 (n = 9,556)")]
# order: put negative first, positive second; already likely
draw <- function() {
  layout(matrix(c(1,2), ncol=1), heights=c(2.3, 1.05))
  par(oma=c(0,0,0,0), family="serif")
  # Panel A
  par(mar=c(3.4, 13.2, 2.2, 7.8))
  y <- rev(seq_len(nrow(T2)))
  plot(NA, xlim=c(0.35,1.0), ylim=c(0.5,nrow(T2)+0.5), log="x", axes=FALSE, xlab="", ylab="")
  axis(1, at=c(0.4,0.5,0.6,0.7,0.8,0.9,1.0), labels=c("0.4","0.5","0.6","0.7","0.8","0.9","1.0"), cex.axis=0.86)
  axis(2, at=y, labels=T2$lab, las=1, cex.axis=0.78, tick=FALSE)
  abline(v=1, lwd=0.8, lty=2, col="grey50")
  segments(T2$lo, y, T2$hi, y, lwd=1.2, col="#1F4E79")
  points(T2$OR, y, pch=15, cex=0.85, col="#1F4E79")
  text(1.015, y, sprintf("%.3f (%.3f–%.3f)", T2$OR, T2$lo, T2$hi), pos=4, xpd=NA, cex=0.76)
  mtext("Odds ratio (95% CI), log scale", side=1, line=2.1, cex=0.82)
  mtext("A. Main analyses (in-hospital mortality)", side=3, line=0.4, adj=0, font=2, cex=0.90)
  # Panel B
  par(mar=c(3.2, 12.0, 1.2, 6.8))
  y2 <- rev(seq_len(nrow(T3)))
  plot(NA, xlim=c(0.35,1.0), ylim=c(0.5,nrow(T3)+0.5), log="x", axes=FALSE, xlab="", ylab="")
  axis(1, at=c(0.4,0.5,0.6,0.7,0.8,0.9,1.0), labels=c("0.4","0.5","0.6","0.7","0.8","0.9","1.0"), cex.axis=0.86)
  axis(2, at=y2, labels=T3$lab, las=1, cex.axis=0.78, tick=FALSE)
  abline(v=1, lwd=0.8, lty=2, col="grey50")
  segments(T3$lo, y2, T3$hi, y2, lwd=1.2, col="#1F4E79")
  points(T3$OR, y2, pch=15, cex=0.85, col="#1F4E79")
  text(1.015, y2, sprintf("%.3f (%.3f–%.3f)", T3$OR, T3$lo, T3$hi), pos=4, xpd=NA, cex=0.76)
  mtext("Odds ratio (95% CI), log scale", side=1, line=2.1, cex=0.82)
  mtext("B. 48-h fluid-balance strata", side=3, line=0.4, adj=0, font=2, cex=0.90)
  mtext("P for interaction = 0.031", side=3, line=0.4, adj=1, cex=0.76)
}
png(file.path(OUT, "Figure2_forest.png"), width=7.2, height=5.6, units="in", res=600); draw(); dev.off()
tiff(file.path(OUT, "Figure2_forest.tiff"), width=7.2, height=5.6, units="in", res=600, compression="lzw"); draw(); dev.off()
cat("Figure2 saved\n")
