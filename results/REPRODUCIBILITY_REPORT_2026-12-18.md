# Reproducibility report — cold-start end-to-end rerun (2026-12-18)

**Purpose:** Rebuild every derived file and result used in `MANUSCRIPT_diuretic_JCM_v3` directly from the raw local MIMIC-IV v3.1 PostgreSQL database (`mimiciv_v3`) and verify that the rerun reproduces the archived outputs.

**Master script:** `FB_DW_v31/00_run_all_v3_from_raw.R`
**Full log:** `FB_DW_v31/run_all_v3_from_raw_log.txt`
**Environment:** R 4.5.2 (2025-10-31 ucrt), Windows, local PostgreSQL `mimiciv_v3` (MIMIC-IV v3.1)
**Run start:** 2026-12-18 17:56:34
**Run end:** 2026-12-18 18:11:59 (elapsed ≈ 15 min 25 s)

## Steps and exit status

| Step | Script | Exit | Seconds |
|---:|---:|---:|
| 1 | `05_diuretic_cohort_v31.R` | 0 | 211.6 |
| 2 | `07_diuretic_uf_v31.R` | 0 | 3.9 |
| 3 | `11_time_split_v31.R` | 0 | 203.7 |
| 4 | `06_diuretic_models_v31.R` | 0 | 3.1 |
| 5 | `13_iptw_reri_evalue.R` | 0 | 2.3 |
| 6 | `14_make_tables.R` | 0 | 2.9 |
| 7 | `32_make_table1_JCM.R` | 0 | 3.8 |
| 8 | `45_updated_results_after_fix.R` | 0 | 4.1 |
| 9 | `46_extra_after_fix.R` | 0 | 0.8 |
| 10 | `60_extra_v2.R` | 0 | 46.1 |
| 11 | `61_diuretic_exposure_variants.R` | 0 | 295.9 |
| 12 | `62_revision_analyses_2026-12-18.R` | 0 | 58.4 |
| 13 | `63_ext_diagnostics.R` | 0 | 26.6 |
| 14 | `64_followup_analyses.R` | 0 | 57.7 |
| 15 | `65_icu_adjust_sensitivity.R` | 0 | 0.8 |
| 16 | `67_fig_spline.R` | 0 | 0.7 |
| 17 | `68_icu_stratified.R` | 0 | 0.6 |
| 18 | `68b_icu_heterogeneity.R` | 0 | 0.8 |
| 19 | `69_fig3_icu.R` | 0 | 0.9 |

All 19 steps exited 0; the log ends with “run finished OK”.

## Output verification (MD5, current vs pre-run backup)

Backup: `FB_DW_v31_backup_pre_coldstart_2026-12-18/`

Byte-identical after rerun:

- `diuretic_v31_cohort.csv`
- `diuretic_v31_cohort_uf.csv`
- `diuretic_v31_time_split.csv`
- `diuretic_results_models_v31.csv`
- `diuretic_v31_baseline_table.csv`
- `Table1_JCM.md`
- `Table2_association_v2.csv`
- `Table3_interaction_v2.csv`
- `diuretic_v31_extra_2026-12-18.rds`
- `diuretic_variants_2026-12-18.csv`
- `FigureS1_FB_spline.png`, `Figure3_ICU_type_forest.png` (hash comparison of generated image set also showed no differences)

Only expected difference: `revision_analyses_2026-12-18.txt`. In the earlier run its internal bootstrap block had a coding bug (8-column bootstrap matrix filled with 7 values → `valid=0`, CIs `NA`). That bug was fixed (matrix now 7 columns) before this rerun; the rerun now reports `bootstrap valid=500` with CIs (e.g. RERI 0.043–0.334; RD_neg −0.145 to −0.056). The bootstrap CIs quoted in the manuscript come from `64_followup_analyses.R`, which was rerun unchanged and still yields the same values quoted in the text: RD_neg −0.1399 to −0.0597, RD_pos −0.0603 to −0.0316, RERI 0.0419 to 0.3336, AP 0.0662 to 0.6345. (Differences are from different row ordering before `sample()` in the two scripts; both use seed 20261218 and B=500. The canonical manuscript values are the `64` values.)

## Manuscript-level numbers re-confirmed in this rerun

- Cohort 11,424; exposed 5,738 (50.2%); deaths 2,106 (18.4%; 813/1,293)
- Complete-case n=11,354 (2,095 deaths); FB interaction n=11,282
- Model 3 OR 0.682 (0.613–0.759); PSM 0.707 (0.635–0.789); IPTW 0.722; DR 0.687
- Interaction OR 1.40 (1.03–1.90), p=0.031; FB strata 0.518/0.694
- Temporally ordered S2: n=7,511; OR 0.656; interaction p=0.37
- ICU-type interaction LRT p=2.4e-08 (reported as <0.001); CVICU OR 0.40; MICU 1.26; MICU/SICU 1.57
- ICU-type adjusted pooled OR 1.03 (0.92–1.16); extended model OR 0.98 (0.87–1.11)
- Late initiators 2,213/5,686; original-style exposure OR 0.76; 2008–2012 OR 0.55
- Competing risk: Cox HR 0.83; Fine–Gray sHR 0.74; Cox interaction HR 1.41
- CRRT: UF 593 (5.2%), reclassification 117/9,702 (1.2%)

## Seeds and reproducibility notes

- PSM: `set.seed(20261215)` in `45_updated_results_after_fix.R` (MatchIt uses `distance = "logit"`, caliper 0.05, no replacement).
- Bootstrap (standardized risks/RERI): `set.seed(20261218)`, B=500 (`64_followup_analyses.R`).
- All SQL uses UTC timestamps fixed in the scripts (`icu_intime` parsed with tz="UTC").
- `approx_year` is approximate (MIMIC date-shift); based on `anchor_year_group` as described in the manuscript.

**Conclusion:** The full v3 dataset and all numerically reported results reproduce from the raw MIMIC-IV v3.1 database via `00_run_all_v3_from_raw.R`; derived data files match byte-for-byte, and every number in `MANUSCRIPT_diuretic_JCM_v3.md` maps to a logged output.
