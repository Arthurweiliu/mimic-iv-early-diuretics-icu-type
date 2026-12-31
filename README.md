# ICU type, early loop diuretics and mortality in MIMIC-IV: analysis code

This repository contains the analysis code and aggregate result files for the manuscript:

**"Early loop diuretics and mortality in vasoactive-treated ICU patients: the role of ICU type and fluid balance in a MIMIC-IV cohort study"**

The study is a retrospective cohort analysis of MIMIC-IV v3.1 using the local PostgreSQL database `mimiciv_v3` (MIMIC-IV v3.1 plus `mimiciv_derived` concepts from mimic-code).

## Data

MIMIC-IV v3.1 is available through PhysioNet to credentialed users who complete the required training and sign a data use agreement (DOI: 10.13026/kpb9-mt58; https://physionet.org/content/mimiciv/). Patient-level data cannot be redistributed and are therefore not included in this repository. "Aggregate outputs" in `results/` contain no patient-level identifiers.

## Directory layout

- `code/` — the R analysis pipeline (analysis scripts 00–84 from the working project; `00_run_all_v3_from_raw.R` is the master script used for the cold-start reproduction). `04_new_analyses.R` and `05_preicu_exclusion.R` contain the additional reviewer-response analyses (g-computation standardisation over ICU-type distribution; propensity models with ICU type; pre-ICU continuing diuretic exclusion).
- `results/` — aggregate results: Table 1–3 machine-readable source files, model outputs, cohort flow steps and the cold-start reproducibility report (`REPRODUCIBILITY_REPORT_2026-12-18.md`).
- `docs/` — analysis protocol v1/v2 and SQL/code audit notes.
- `figures/` — final figure PNGs (Fig 1, Fig 2, Fig 3, S1 Fig).

## Reproducibility

- Environment: R 4.5.2 (Windows); R packages: data.table, RPostgres, splines, survival, MatchIt, survey, etc.
- Source data: local PostgreSQL database `mimiciv_v3` (MIMIC-IV v3.1 + mimic-code derived tables).
- Master script: `code/00_run_all_v3_from_raw.R` (cold-start re-run from raw database; 19 steps; run log and verification in `results/REPRODUCIBILITY_REPORT_2026-12-18.md`).
- Key scripts: `05_diuretic_cohort_v31.R` (cohort and exposure), `07_diuretic_uf_v31.R` (CRRT ultrafiltration), `11_time_split_v31.R` (temporally ordered analysis), `62_revision_analyses_2026-12-18.R` (revision analyses), `04_new_analyses.R` and `05_preicu_exclusion.R` (reviewer-response analyses).
- Paths are written for the original Windows workstation (`F:/openclaw_workspace/...`); adjust the paths (OUT constant) and database connection settings for your environment.
- No patient-level data are included.

## Notes

- The unit of analysis is the first ICU stay per patient (n=11,424).
- The primary outcome is in-hospital mortality; 28-day mortality is secondary.
- The primary exposure is a new loop diuretic start within 48 h of ICU admission.
- Analysis code is provided as-is for reproducibility; please contact the corresponding author for questions.

Corresponding author: Wei Liu (liuwei2153@126.com), Department of General Intensive Care Unit, Beijing Anzhen Hospital, Capital Medical University, Beijing, China.
