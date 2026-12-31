# ============================================================
# FB_DW v3.1 cohort rebuild (MIMIC-IV v3.1)
# Step 1-2: first ICU stay + los>=3d; weight pair selection (0-12h, 66-78h)
# Deterministic tie-breaking: earliest charttime among ties.
# Source: mimiciv_v3 (PostgreSQL, local)
# Output: FB_DW_v31/weights_v31.csv, cohort_steps_v31.csv
# ============================================================
.libPaths(c("F:/openclaw_workspace/R_lib", .libPaths()))
suppressMessages({library(data.table); library(RPostgres)})

OUT <- "F:/openclaw_workspace/FB_DW_v31"
dir.create(OUT, recursive = TRUE, showWarnings = FALSE)
LOG <- c(); say <- function(...) { s <- paste0(...); LOG <<- c(LOG, s); cat(s, "\n") }

con <- dbConnect(Postgres(), host = "127.0.0.1", port = 5432,
                 user = "postgres", dbname = "mimiciv_v3")

# ---- 1. first ICU stay per subject, los_icu >= 3 ----
icu <- as.data.table(dbGetQuery(con, "
  SELECT subject_id, hadm_id, stay_id, gender, icu_intime, icu_outtime, los_icu
  FROM mimiciv_derived.icustay_detail"))
icu[, icu_intime := as.POSIXct(icu_intime, tz = "UTC")]
icu[, los_icu := as.numeric(los_icu)]
setorder(icu, subject_id, icu_intime, stay_id)
first <- icu[!duplicated(subject_id)]
icu3 <- first[los_icu >= 3]
say("icustay_detail rows=", nrow(icu), " distinct_subject=", uniqueN(icu$subject_id),
    " first_stay=", nrow(first), " los_icu>=3=", nrow(icu3))

hour_of <- function(t) floor(as.numeric(as.POSIXct(t, tz = "UTC")) / 3600)
icu3[, intime_h := hour_of(icu_intime)]
icu3[, intime_hr := as.POSIXct(intime_h * 3600, origin = "1970-01-01", tz = "UTC")]

# ---- 2. weights: weight_durations daily (= chartevents 224639) ----
wt <- as.data.table(dbGetQuery(con, "
  SELECT stay_id, starttime AS charttime, weight
  FROM mimiciv_derived.weight_durations
  WHERE weight_type = 'daily'"))
wt[, charttime := as.POSIXct(charttime, tz = "UTC")]
wt[, weight := as.numeric(weight)]
wt[, charttime := as.POSIXct(floor(as.numeric(charttime)/3600)*3600,
                              origin = "1970-01-01", tz = "UTC")]  # hour truncation (same as old parse_h)
n_wt_raw <- nrow(wt); n_wt_stays <- uniqueN(wt$stay_id)
say("weight daily rows=", n_wt_raw, " stays=", n_wt_stays,
    " weight range=", paste(round(range(wt$weight, na.rm = TRUE), 1), collapse = "-"))

wt <- merge(wt, icu3[, .(subject_id, stay_id, icu_intime, intime_h, intime_hr)], by = "stay_id", all.x = FALSE)
wt[, charttime_h := hour_of(charttime)]
wt[, time_diff := charttime_h - intime_h]
wt <- wt[(time_diff >= 0 & time_diff <= 12) | (time_diff >= 66 & time_diff <= 78)]
say("weight rows in window=", nrow(wt), " stays=", uniqueN(wt$stay_id))

# deterministic tie-breaking: earliest charttime among ties
wt[, dist0 := abs(time_diff)]
wt[, dist72 := abs(time_diff - 72)]
tie0 <- wt[, .(k = sum(dist0 == min(dist0))), by = stay_id][k > 1]
tie72 <- wt[, .(k = sum(dist72 == min(dist72))), by = stay_id][k > 1]
say("tie stays (multiple rows at min dist): dist0=", nrow(tie0), " dist72=", nrow(tie72))

setorder(wt, stay_id, dist0, charttime)
wt[, c("wt0", "ct0") := .(weight[1], charttime[1]), by = stay_id]
setorder(wt, stay_id, dist72, charttime)
wt[, c("wt72", "ct72") := .(weight[1], charttime[1]), by = stay_id]
w1 <- wt[!duplicated(stay_id)]
w1[, wt_delta := 1000 * (wt72 - wt0)]
w1[, diff72 := as.numeric(difftime(ct72, intime_hr, units = "hours"))]
w1[, diff0  := as.numeric(difftime(ct0, intime_hr, units = "hours"))]
w1[, D_time := as.numeric(difftime(ct72, ct0, units = "hours"))]
w1 <- w1[diff72 >= 66 & diff0 <= 12]
say("after weight window/filters (v2.2 expect 971): N=", nrow(w1))

W <- w1[, .(subject_id, stay_id, wt0, ct0, wt72, ct72, wt_delta, D_time, diff0, diff72)]
W[, ct0_h := hour_of(ct0)][, ct72_h := hour_of(ct72)]
fwrite(W, file.path(OUT, "weights_v31.csv"))

steps <- data.table(step = c("icustay_detail", "distinct_subject", "first_stay", "los_ge3",
                             "weight_rows_daily", "weight_stays_daily", "weight_rows_window", "after_weight"),
                    n = c(nrow(icu), uniqueN(icu$subject_id), nrow(first), nrow(icu3),
                          n_wt_raw, n_wt_stays, nrow(wt), nrow(W)))
fwrite(steps, file.path(OUT, "cohort_steps_v31.csv"))
dbDisconnect(con)
writeLines(LOG, file.path(OUT, "cohort_log_steps1_2.txt"))
say("=== steps 1-2 done ===")
