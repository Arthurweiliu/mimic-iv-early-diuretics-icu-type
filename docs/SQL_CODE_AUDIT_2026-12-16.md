# SQL / cohort / statistical code audit — JCM diuretic manuscript

**Date:** 16 December 2026  
**Files reviewed:** `FB_DW_v31/05_diuretic_cohort_v31.R`, `06_diuretic_models_v31.R`, `07_diuretic_uf_v31.R`, `10_crrt_sensitivity.R`, `11_time_split_v31.R`, `12_time_split_models.R`, `13_iptw_reri_evalue.R`, `14_make_tables.R`, `24_make_JCM.R`, `26_fig1_JCM.R`, `27_fig2_JCM.R`, `32_make_table1_JCM.R`, `36–38` revision scripts.

**Overall verdict:** **The main reported results are reproducible from the saved analytic dataset (`diuretic_v31_cohort_uf.csv`) and the analysis scripts.** The raw-database extraction is also reproducible in principle, but it depends on the local PostgreSQL `mimiciv_v3` instance (with its derived concept tables) and there is no single master script. The main residual methodological risks are exposure misclassification, time-overlap of exposure and fluid balance, residual/time-varying confounding, and a few minor SQL / inference inconsistencies listed below.

---

## 1. Reproducibility check — values reproduced from saved data

| Quantity | Manuscript | Recomputced from saved data |
|---|---|---:|
| Cohort | 11,495 | 11,495 |
| Early loop diuretic | 5,967 (51.9%) | 5,967 (51.9%) |
| In-hospital death | 2,115 (18.4%) | 2,115 (18.4%) |
| Death, diuretic / no diuretic | 869 (14.6%) / 1,246 (22.5%) | same |
| Model 5 OR (95% CI) | 0.762 (0.681–0.852) | same |
| PSM OR | 0.820 (0.732–0.917), 3,811 pairs | same |
| IPTW / DR OR | 0.800 / 0.773 | same |
| FB<0 vs FB≥0 OR | 0.586 vs 0.810; interaction p=0.0033 | same |
| CRRT-exclusion interaction p | 0.0059 | same |
| S2 temporally ordered main OR | 0.713 (0.605–0.841); interaction p=0.37 | same |
| 28-day OR / interaction p | 0.748 (0.672–0.833) / 0.25 | same |
| IPTW ESS | 9,196 | same |

- `29_number_audit.R` confirms the cohort denominators and percentages.
- `35_JCM_revision_stats.R` confirms IPTW ESS and the S2 main OR.
- E-value was corrected: main OR 0.762 → E-value 1.95; the CI bound closer to 1.0 (0.852) gives **1.63**, not 2.30. The manuscript and `13_iptw_reri_evalue.R` were corrected.

---

## 2. SQL / cohort selection review

### 2.1 What is correct
- First ICU stay per subject: `DISTINCT ON (subject_id) ... ORDER BY subject_id, icu_intime, stay_id`; then `los_icu >= 2` days.
- Vasoactive exposure: any of the six agents overlapping 0–48 h; milrinone excluded; matches the stated population.
- Hour truncation of ICU intime and event times is consistent across input, output, and weight/fluid windows.
- Input units are `mL` and `L` (case-insensitive), with L converted to mL; other units (mg, mEq, etc.) excluded from volume.
- CRRT UF uses `mimiciv_derived.crrt.ultrafiltrate_output` and is subtracted as an additional output.
- Flow counts sum correctly: 94,458 = 82,963 excluded + 11,495 analytic; 82,963 = 29,092 (not first stay) + 33,879 (LOS <48 h) + 19,992 (no vasoactive agent within 48 h).
- No age <18 patients are present in the final file (minimum age 18 years), although the SQL does not explicitly add an age filter; MIMIC-IV is adult-only in this extract.

### 2.2 Issues / omissions found

| # | Severity | Finding | Suggested correction |
|---:|---|---|---|
| 1 | High | **Exposure misclassification.** Diuretic exposure is defined by a prescription or IV record overlapping the 48-h window. Prescriptions may represent orders never administered; the pattern also captures order sets such as “Furosemide-Heart Failure” and “Furosemide Desensitization.” | Use `emar`/bedside administration for oral diuretics; exclude non-therapeutic order sets; report source breakdown (already added: 5,132 both, 688 prescription only, 147 IV only). |
| 2 | High | **Prevalence discrepancy vs Shen 2019.** 51.9% exposed vs 18.8% in MIMIC-III; this could reflect broader capture, different era, or over-capture. | Keep the IV-only sensitivity (45.9% still high); add a `emar`-confirmed sensitivity; explain in Discussion (already partly). |
| 3 | Medium | **Primary exposure and FB share the 0–48 h window.** The original-definition analysis treats a post-exposure FB as if it were a baseline modifier. The manuscript now includes a temporally ordered co-primary analysis, but the original 0–48 h analysis is still prominent. | Keep S2 as co-primary; avoid “effect modification” language; report S1/S2 consistently. |
| 4 | Medium | **CRRT UF negative values.** Three patients have a negative `uf48` (sum of `ultrafiltrate_output`), so subtracting UF increases FB in those patients. | Predefine handling (e.g., set negative UF to 0 / treat as missing) and report sensitivity; check source `ultrafiltrate_output`. |
| 5 | Medium | **PSM inference.** `matchit` matched 3,811 pairs; the outcome model uses `glm(..., weights=weights)` without cluster-robust/paired inference, and unmatched treated patients are not represented in the matched estimate. | Report matched-subset estimand; use conditional logistic or robust/clustered SE; check that conclusions are unchanged. |
| 6 | Medium | **Hour-truncated vs exact-time mismatch for vasoactive exposure.** Cohort selection uses exact `starttime/endtime` comparisons; the later vasopressor indicator query uses hour-truncated boundaries. | Use one timestamp convention for all SQL; check whether any patients cross the 48-h boundary. |
| 7 | Medium | **No time-varying confounding analysis.** Libório 2020 found null after MSM; the manuscript acknowledges this but the main conclusion remains baseline-adjusted. | Add target-trial/time-varying sensitivity or state clearly in abstract/conclusion that this is not causal and time-varying confounding is unaddressed. |
| 8 | Low | **Complete-case analysis.** 11,412 of 11,495 for main models; 11,340 for FB interaction; missing weight 37 and output 74. | Already reported; consider multiple imputation sensitivity if reviewers request. |
| 9 | Low | **Code structure/reproducibility.** SQL is embedded in R scripts; temp tables require the same DB session; no single end-to-end `run_all.R`; package versions not pinned. | Add a single pipeline script, `sessionInfo()` output, and a README mapping every table/figure to a script. |
| 10 | Low | **No dose/duration analysis.** Exposure is binary; the manuscript states this limitation. | Add cumulative furosemide-equivalent dose or time-to-first-dose if feasible, or leave as explicit limitation. |

---

## 3. Statistical analysis review

- **Model progression and covariates** are reproducible and match the manuscript (Model 1–5; PSM; IPTW; doubly robust).
- **IPTW**: stabilized weights; truncation at 1st/99th percentile; effective sample size 9,196. Good.
- **Interaction**: multiplicative and additive (RERI) results are computed correctly; however, stratum-specific ORs come from separate models and are not algebraically identical to the interaction OR from the model with the interaction term; a footnote was added.
- **Multiple testing**: many sensitivity analyses and subgroups; p=0.0185 and p=0.044 are borderline; these should remain exploratory (manuscript now labels secondary analyses as exploratory).
- **28-day outcome**: interaction was not significant (p=0.25); the manuscript now reports 28-day as co-primary and states this explicitly.
- **E-value**: corrected (CI bound 1.63).

## 4. Can the results be reproduced?

**Yes, at two levels:**

1. **From the saved analytic dataset** (`FB_DW_v31/diuretic_v31_cohort_uf.csv`): exact reproduction of N, events, Model 5, PSM, IPTW, DR, interaction, CRRT-excluded, time-split, and 28-day estimates was verified; `diuretic_v31_time_split.csv` reproduces S1/S2.
2. **From the raw database**: reproducible if `mimiciv_v3` (PostgreSQL) is running with the same derived concept tables; run `05_diuretic_cohort_v31.R` → `07_diuretic_uf_v31.R` → `06_diuretic_models_v31.R` → `11_time_split_v31.R` → `12_time_split_models.R` → `13_iptw_reri_evalue.R` → `14_make_tables.R`. There is no single master script yet, and the database version/derived-table build is an implicit dependency.

**Bottom line:** the numbers in the manuscript are internally reproducible and consistent with the saved data; the remaining problems are methodological (exposure definition, temporal ordering, residual confounding) rather than arithmetic. Those have been partly addressed in the revised JCM version, but they should be explicitly acknowledged in the cover letter/response.
