# JCM Figure 1: H1 final-version style (minimal boxes, plain exclusion text, left-offset arrow)
suppressMessages(library(grid))
OUT <- "F:/openclaw_workspace/FB_DW_v31/figures_JCM"
dir.create(OUT, recursive=TRUE, showWarnings=FALSE)
W_IN <- 5.0; H_IN <- 4.5
draw_fig1 <- function() {
  grid.newpage(); pushViewport(viewport(width=1, height=1))
  box <- function(x, y, w, h, lines, cex=9.0) {
    grid.roundrect(x=unit(x,'npc'), y=unit(y,'npc'), width=unit(w,'npc'), height=unit(h,'npc'),
                   r=unit(4,'pt'), gp=gpar(fill='white', col='black', lwd=1.3))
    n <- length(lines); step <- h/(n+0.55)
    for (i in seq_along(lines)) grid.text(lines[i], x=unit(x,'npc'),
        y=unit(y + (n-1)*step/2 - (i-1)*step,'npc'),
        gp=gpar(fontsize=cex, fontfamily='serif'))
  }
  varr <- function(x, y1, y2) grid.lines(x=unit(c(x,x),'npc'), y=unit(c(y1,y2),'npc'),
      arrow=arrow(length=unit(6,'pt'), type='closed'), gp=gpar(lwd=1.3, fill='black'))
  darr <- function(x1,y1,x2,y2) grid.lines(x=unit(c(x1,x2),'npc'), y=unit(c(y1,y2),'npc'),
      arrow=arrow(length=unit(6,'pt'), type='closed'), gp=gpar(lwd=1.3, fill='black'))
  mx <- 0.47; mw <- 0.60; ax <- 0.47
  y1 <- 0.90; y2 <- 0.53; y3 <- 0.16
  h1 <- 0.100; h2 <- 0.115; h3 <- 0.18
  box(mx, y1, mw, h1, c('All ICU stays in MIMIC-IV v3.1  (n = 94,458)'))
  box(mx, y2, mw, h2, c('Analytic cohort: first ICU stay, ICU LOS ≥48 h,', 'vasoactive agent within 48 h', '(n = 11,424; 2,106 in-hospital deaths)'))
  box(0.26, y3, 0.42, h3, c('Early loop diuretic', 'n = 5,738', '(813 in-hospital deaths)'), cex=9.4)
  box(0.72, y3, 0.42, h3, c('No early diuretic', 'n = 5,686', '(1,293 in-hospital deaths)'), cex=9.4)
  varr(ax, y1 - h1/2, y2 + h2/2)
  # exclusion text in gap, plain like H1 final
  ex_lines <- c('Excluded (n = 83,034)', 'Not first ICU stay  29,092', 'ICU LOS <48 h  34,224', 'No vasoactive agent within 48 h  19,718')
  yc <- ((y1 - h1/2) + (y2 + h2/2)) / 2
  step <- 0.042
  for (i in seq_along(ex_lines)) {
    yy <- yc + (length(ex_lines)-1)*step/2 - (i-1)*step
    grid.text(ex_lines[i], x=unit(0.505,'npc'), y=unit(yy,'npc'), just='left',
              gp=gpar(fontsize=7.0, fontfamily='serif', fontface=if(i==1) 'bold' else 'plain'))
  }
  darr(0.36, y2 - h2/2, 0.26, y3 + h3/2)
  darr(0.58, y2 - h2/2, 0.72, y3 + h3/2)
}
png(file.path(OUT, "Figure1_flow.png"), width=W_IN, height=H_IN, units="in", res=600); draw_fig1(); dev.off()
tiff(file.path(OUT, "Figure1_flow.tiff"), width=W_IN, height=H_IN, units="in", res=600, compression="lzw"); draw_fig1(); dev.off()
cat("Figure1 H1-final style saved\n")
