# ============================================================
# FB_DW v3.1 cohort rebuild — Step 3: input / output windows, RRT, CRRT UF
# Reads weights_v31.csv (N after weight filter), aggregates flows in [ct0, ct72] (hour-truncated)
# Output: cohort_v31_pre.csv, flow_steps_v31.csv
# ============================================================
.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table); library(RPostgres)})

OUT <- "F:/openclaw_workspace/FB_DW_v31"
LOG <- c(); say <- function(...) { s <- paste0(...); LOG <<- c(LOG, s); cat(s, "\n") }

W <- fread(file.path(OUT, "weights_v31.csv"))
W[, ct0_h := as.numeric(ct0_h)]; W[, ct72_h := as.numeric(ct72_h)]
say("weight-pair stays=", nrow(W))
say("D_time range (h)=", paste(round(range(W$D_time),1), collapse="-"),
    " | 0-12h baseline n=", sum(W$diff0 <= 12), " | 66-78h endpoint n=", sum(W$diff72 >= 66))

con <- dbConnect(Postgres(), host="127.0.0.1", port=5432, user="postgres", dbname="mimiciv_v3")

win <- W[, .(stay_id = as.integer(stay_id), ct0_h, ct72_h)]
dbWriteTable(con, "tmp_fbw_win", as.data.frame(win), temporary = TRUE, overwrite = TRUE)
dbExecute(con, "CREATE INDEX ON tmp_fbw_win (stay_id)")

# ---- input (amountuom ml/L; endtime hour in [ct0, ct72]) ----
say("querying inputevents ...")
inp <- as.data.table(dbGetQuery(con, "
  SELECT i.stay_id,
         SUM(CASE WHEN i.amountuom = 'L' THEN i.amount * 1000.0 ELSE i.amount END) AS input_72,
         COUNT(*) AS n_input
  FROM mimiciv_icu.inputevents i
  JOIN tmp_fbw_win w ON i.stay_id = w.stay_id
  WHERE lower(i.amountuom) IN ('ml','l')
    AND floor(extract(epoch from i.endtime)/3600) BETWEEN w.ct0_h AND w.ct72_h
  GROUP BY i.stay_id"))
say("stays with input rows in window=", nrow(inp))

# ---- output (all rows; charttime hour in [ct0, ct72]) ----
say("querying outputevents ...")
out <- as.data.table(dbGetQuery(con, "
  SELECT o.stay_id, SUM(o.value) AS output_72, COUNT(*) AS n_output
  FROM mimiciv_icu.outputevents o
  JOIN tmp_fbw_win w ON o.stay_id = w.stay_id
  WHERE floor(extract(epoch from o.charttime)/3600) BETWEEN w.ct0_h AND w.ct72_h
  GROUP BY o.stay_id"))
say("stays with output rows in window=", nrow(out))

# ---- RRT status (dialysis_active = 1) ----
say("querying rrt ...")
rrt <- as.data.table(dbGetQuery(con, "
  SELECT DISTINCT r.stay_id
  FROM mimiciv_derived.rrt r
  JOIN tmp_fbw_win w ON r.stay_id = w.stay_id
  WHERE r.dialysis_active = 1"))
say("RRT (dialysis_active=1) stays among weight-pair cohort=", nrow(rrt))

# ---- CRRT ultrafiltration within window ----
say("querying crrt ultrafiltration ...")
uf <- as.data.table(dbGetQuery(con, "
  SELECT c.stay_id, SUM(c.ultrafiltrate_output) AS total_uf, COUNT(*) AS crrt_records
  FROM mimiciv_derived.crrt c
  JOIN tmp_fbw_win w ON c.stay_id = w.stay_id
  WHERE floor(extract(epoch from c.charttime)/3600) BETWEEN w.ct0_h AND w.ct72_h
  GROUP BY c.stay_id"))
say("RRT stays with >=1 crrt record in window=", nrow(uf))

dbDisconnect(con)

# ---- merge and count attrition ----
X <- merge(W, inp, by = "stay_id", all.x = TRUE)
say("after input filter: N=", sum(!is.na(X$input_72)), " (dropped=", sum(is.na(X$input_72)), ")")
X <- X[!is.na(input_72)]
X <- merge(X, out, by = "stay_id", all.x = TRUE)
say("after output filter: N=", sum(!is.na(X$output_72)), " (dropped=", sum(is.na(X$output_72)), ")")
X <- X[!is.na(output_72)]
X[, rrt_flag := as.integer(stay_id %in% rrt$stay_id)]
X <- merge(X, uf[, .(stay_id, total_uf, crrt_records)], by = "stay_id", all.x = TRUE)
X[, crrt_uf_raw := fifelse(!is.na(total_uf) & total_uf > 0, total_uf, 0)]
X[, fb_raw := input_72 - output_72]                # without UF (for reference)
X[, fb_uf := input_72 - (output_72 + crrt_uf_raw)]
X[, bias_raw := wt_delta - fb_raw]
X[, bias_uf := wt_delta - fb_uf]

say("final cohort N=", nrow(X), " | Non-RRT=", sum(X$rrt_flag==0), " RRT=", sum(X$rrt_flag==1))
say("RRT with UF recorded=", sum(X$rrt_flag==1 & X$crrt_uf_raw>0), " | RRT without=", sum(X$rrt_flag==1 & X$crrt_uf_raw<=0))
ba <- function(x){x<-x[is.finite(x)]; c(n=length(x), mean=mean(x), sd=sd(x),
  loa_l=mean(x)-1.96*sd(x), loa_u=mean(x)+1.96*sd(x), within=100*mean(abs(x)<=1500))}
print(round(ba(X$bias_uf),1)); print(round(ba(X$bias_raw),1))

fwrite(X, file.path(OUT, "cohort_v31_pre.csv"))
steps <- data.table(step = c("weight_pair", "after_input", "after_output", "final",
                             "nonrrt", "rrt", "rrt_uf_recorded", "rrt_uf_missing"),
                    n = c(nrow(W), sum(!is.na(merge(W, inp, by="stay_id", all.x=TRUE)$input_72)),
                          nrow(X), nrow(X), sum(X$rrt_flag==0), sum(X$rrt_flag==1),
                          sum(X$rrt_flag==1 & X$crrt_uf_raw>0), sum(X$rrt_flag==1 & X$crrt_uf_raw<=0)))
fwrite(steps, file.path(OUT, "flow_steps_v31.csv"))
writeLines(LOG, file.path(OUT, "cohort_log_steps3_4.txt"))
say("=== steps 3-4 done ===")
