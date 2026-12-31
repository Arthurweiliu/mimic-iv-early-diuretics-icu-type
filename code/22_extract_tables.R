# Extract table sections from CCE manuscript markdown
p <- "F:/openclaw_workspace/FB_DW_v31/MANUSCRIPT_diuretic_CCE_v1.md"
outdir <- "F:/openclaw_workspace/FB_DW_v31/cce_tables"
dir.create(outdir, showWarnings=FALSE)
l <- readLines(p, warn=FALSE, encoding="UTF-8")
starts <- grep("^## Table [0-9]+\\.", l)
for (k in seq_along(starts)) {
  s <- starts[k]
  nxt <- which(grepl("^## ", l) & seq_along(l) > s)[1]
  e <- if (!is.na(nxt)) nxt - 1 else length(l)
  seg <- l[s:e]
  # trim trailing blanks
  seg <- seg[1:max(which(nchar(seg)>0))]
  fn <- file.path(outdir, paste0("Table", k, ".md"))
  writeLines(seg, fn, useBytes=TRUE)
  cat("wrote", fn, "lines", length(seg), "\n")
}
