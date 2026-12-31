# Figure 3: ICU-type heterogeneity forest plot (Model 3 adjusted)
fig <- data.frame(
  lab = c("Cardiac vascular ICU (n = 3,625)", "Medical ICU (n = 2,223)", "Medical/surgical ICU (n = 1,331)",
          "Coronary care unit (n = 1,304)", "Surgical ICU (n = 1,313)", "Trauma SICU (n = 1,341)"),
  n = c(3625,2223,1331,1304,1313,1341),
  deaths = c(149,669,379,290,299,271),
  OR = c(0.399,1.257,1.573,0.876,0.840,1.154),
  lo = c(0.269,1.024,1.195,0.648,0.603,0.819),
  hi = c(0.593,1.543,2.069,1.184,1.172,1.626)
)
draw_fig3 <- function() {
  par(mar=c(4.2,18.0,2.4,8.2), family="serif")
  y <- rev(seq_len(nrow(fig)))
  plot(NA, xlim=c(0.2,2.5), ylim=c(0.5,nrow(fig)+0.5), log="x", axes=FALSE, xlab="", ylab="")
  axis(1, at=c(0.2,0.3,0.4,0.5,0.6,0.8,1.0,1.5,2.0), labels=c("0.2","0.3","0.4","0.5","0.6","0.8","1.0","1.5","2.0"), cex.axis=0.86)
  axis(2, at=y, labels=fig$lab, las=1, cex.axis=0.86, tick=FALSE)
  abline(v=1, lwd=0.8, lty=2, col="grey50")
  segments(fig$lo, y, fig$hi, y, lwd=1.2, col="#1F4E79")
  points(fig$OR, y, pch=15, cex=0.9, col="#1F4E79")
  text(2.6, y, sprintf("%.2f (%.2f–%.2f)", fig$OR, fig$lo, fig$hi), pos=4, xpd=NA, cex=0.80)
  mtext("Odds ratio (95% CI), log scale", side=1, line=2.5, cex=0.82)
  mtext("A. ICU-type heterogeneity (Model 3 adjusted)", side=3, line=1.3, adj=0, font=2, cex=0.92)
  mtext("P for interaction < 0.001", side=3, line=0.2, adj=1, cex=0.76)
}
OUT <- "F:/openclaw_workspace/FB_DW_v31"
png(file.path(OUT, "Figure3_ICU_type_forest.png"), width=7.2, height=4.8, units="in", res=600); draw_fig3(); dev.off()
tiff(file.path(OUT, "Figure3_ICU_type_forest.tiff"), width=7.2, height=4.8, units="in", res=600, compression="lzw"); draw_fig3(); dev.off()
cat("Figure3 saved\n")
