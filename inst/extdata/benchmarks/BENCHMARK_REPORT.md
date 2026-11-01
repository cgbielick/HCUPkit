# HCUPkit Comprehensive Benchmark Report

This report summarizes **3,282** individual primary-source-grounded benchmarks across **10** internal validation domains.
Exact `PASS` benchmarks account for **3,260** comparisons (`99.33%`).
Cross-vintage `VERSION_DIFF` benchmarks explained by annual AHRQ codebook updates account for **22** comparisons (`0.67%`).
Unexplained `FAIL` benchmarks account for **0** comparisons.

## 1. Internal 10-Domain Benchmark Summary

| Domain | Description | Benchmarks | Exact PASS | Vintage Diff | Fail | Mean Agreement (%) | Primary AHRQ Oracle |
| --- | --- | ---: | ---: | ---: | ---: | ---: | --- |
| `structural_and_survey_totals` | Multi-Year NIS File Structure, Stratum Universe & Survey Totals (2019-2022) | 36 | 36 | 0 | 0 | 100.0000% | NIS_File_Specifications.html, NIS_Introduction_2019..2021.jsp, NIS_Hospital N_DISC_U |
| `nis_2021_continuous_elements` | NIS 2021 Core Continuous & Numeric Data Elements (61 Variables x 6 Metrics) | 366 | 366 | 0 | 0 | 100.0000% | AHRQ MaskedStats_NIS_2021_Core.PDF (pp. 1-4, N = 6,666,752) |
| `nis_2021_univariate_moments` | NIS 2021 Core High-Precision PROC UNIVARIATE Moments & Quantiles | 76 | 76 | 0 | 0 | 100.0000% | AHRQ MaskedStats_NIS_2021_Core.PDF (pp. 68-75, N = 6,666,752) |
| `nis_2021_categorical_distributions` | NIS 2021 Core Categorical & MS-DRG Frequency Distributions (28 Variables) | 1,036 | 1,036 | 0 | 0 | 100.0000% | AHRQ MaskedStats_NIS_2021_Core.PDF (pp. 5-67, N = 6,666,752) |
| `ascii_loader_and_stata_schemas` | Official Stata .Do Load Schemas (2011-2022) & Raw ASCII Ingestion Fidelity | 640 | 640 | 0 | 0 | 100.0000% | 56 AHRQ StataLoad_NIS_*.Do Programs & Raw NIS_2019..2022_*.ASC Files |
| `static_ahrq_crosswalks` | Static AHRQ Crosswalk & Weight Provenance (CCS, DXCCSR, Elixhauser, CMR, PQI) | 174 | 174 | 0 | 0 | 100.0000% | AHRQ $dxref 2015, DXCCSR v2026.1, Elixhauser v3.7, van Walraven 2009, CMR v2025.1, PQI v2025 |
| `discharge_cmr_validation` | Discharge-Level AHRQ Elixhauser CMR Validation Across 2019-2022 DX_PR_GRPS | 80 | 78 | 2 | 0 | 99.9970% | Pre-computed CMR_* columns in NIS_2019..2022_DX_PR_GRPS.parquet |
| `discharge_dxccsr_validation` | Discharge-Level AHRQ ICD-10-CM DXCCSR Category Validation (543 Categories) | 543 | 530 | 13 | 0 | 99.9264% | Pre-computed DXCCSR_* columns in NIS_2022_DX_PR_GRPS.parquet |
| `discharge_ccs_icd9_validation` | Discharge-Level AHRQ ICD-9-CM CCS Validation (2011-2015Q3 & 283 Categories) | 288 | 281 | 7 | 0 | 99.9889% | Pre-computed DXCCS1..30 columns in NIS_2011..2015Q1Q3_Core.parquet |
| `pqi_and_survey_benchmarks` | AHRQ 2022 PQI v2025 Benchmarks, Invariants & Differential Survey Estimators | 43 | 43 | 0 | 0 | 98.8323% | AHRQ PQI v2025 2022 Benchmark Tables PDF & R survey Package |
| **Total** | **All 10 Internal Validation Domains** | **3,282** | **3,260** | **22** | **0** | **99.9715%** | **All Held AHRQ Oracles** |

## 2. Compact 6-Pillar Rollup (`summarize_hcupkit_benchmarks(view = 'joss_summary')`)

| Validation Pillar | Benchmarks | Exact PASS | Vintage Diff | Fail | Exact PASS (%) | PASS + Vintage Explained (%) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 1. Multi-Year NIS Structure & Survey Totals (2019-2022) | 36 | 36 | 0 | 0 | 100.00% | 100.00% |
| 2. NIS 2021 Core Continuous & Moment Summaries (N = 6.67M) | 442 | 442 | 0 | 0 | 100.00% | 100.00% |
| 3. NIS 2021 Core Categorical & MS-DRG Distributions (N = 6.67M) | 1,036 | 1,036 | 0 | 0 | 100.00% | 100.00% |
| 4. Stata .Do Schemas (2011-2022) & Fixed-Width ASCII Ingestion | 640 | 640 | 0 | 0 | 100.00% | 100.00% |
| 5. AHRQ Clinical Crosswalks & Discharge-Level Groupers (CCS, DXCCSR, CMR) | 1,085 | 1,063 | 22 | 0 | 97.97% | 100.00% |
| 6. AHRQ PQI v2025 Benchmarks & Differential Survey Estimators | 43 | 43 | 0 | 0 | 100.00% | 100.00% |
