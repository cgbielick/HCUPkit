# HCUPkit 1.1.2

## Core Pipeline

* Year-specific loaders for HCUP Nationwide Inpatient Sample (NIS) fixed-width ASCII files from 2011 through 2022 (`load_nis_data()`, `load_nis_2011()` through `load_nis_2022()`), with automatic handling of the 2012 sampling redesign, the 2015 Q1-Q3 and Q4 ICD-9-CM to ICD-10-CM transition, and the 2019 to 2020 schema updates.
* Two-stage Parquet and FST storage pipeline (`flag_nis()`, `read_nis_parquet()`, `write_nis_parquet()`, `read_nis_fst()`, `write_nis_fst()`) producing full and lean analytical files with numeric diagnosis and procedure column ordering (`order_position_columns()`, `build_smart_columns()`).

## Clinical Condition and Quality Indicator Flagging

* `flag_nis()` flags clinical conditions across diagnosis and procedure columns using ICD-9-CM or ICD-10-CM code lists, AHRQ CCS (ICD-9-CM) and DXCCSR (ICD-10-CM v2026.1) categories, AHRQ Prevention Quality Indicators, or the built-in library of 31 infectious, oncologic, and neurological conditions (`list_conditions()`, `get_condition_codes()`).
* Bidirectional AHRQ CCS and DXCCSR lookup and validation helpers (`ccs_to_icd9()`, `icd9_to_ccs()`, `ccsr_to_icd10()`, `icd10_to_ccsr()`, `search_ccs_labels()`, `search_ccsr_labels()`, `resolve_ccs_codes()`, `validate_icd_codes()`).
* Era-aware AHRQ Prevention Quality Indicator (PQI) flagging (`list_pqi_indicators()`, `pqi_indicator_map`) implementing the 10 active adult indicators (PQIs 01, 03, 05, 07, 08, 11, 12, 14, 15, and 16) and composite indicators (PQIs 90, 91, 92, and 93) using official AHRQ PQI v6.0 (ICD-9-CM) and v2025 (ICD-10-CM) SAS format specifications, with configurable exclusion overrides (`pqi_exclusion_overrides`).

## Elixhauser Comorbidity Software

* `calculate_elixhauser()`, `get_elixhauser_names()`, and `get_elixhauser_groups()` support two AHRQ Elixhauser versions:
  * `version = "classic"` (default) implements the 30-category POA-independent Elixhauser comorbidity measures (AHRQ v3.7 for ICD-9-CM and FY2016 v1.0 for ICD-10-CM) with AHRQ severity hierarchy rules, van Walraven et al. (2009) weighted index scoring (`elix_vw_score`), and 7 clinical system groupings.
  * `version = "cmr"` implements the AHRQ Elixhauser Comorbidity Software Refined for ICD-10-CM v2025.1 (`poa_mode = "nis_neutral"` for the 20 POA-neutral NIS indicators and `poa_mode = "assume_poa"` for all 38 indicators plus the AHRQ Readmission and Mortality indices).

## Survey Design and Methodological Guardrails

* `create_survey_object()` and `process_parquet_to_survey()` configure NIS stratification (`NIS_STRATUM`), hospital clustering (`HOSP_NIS` / `HOSPID`), discharge weights (`DISCWT`), 2012 redesign trend weights (`TRENDWT`), and pooled multi-year cluster and stratum crossing (`cross_year_ids = TRUE`).
* `apply_analysis_exclusions()` subsets survey design objects while preserving full stratum and PSU design structure for variance estimation.
* Built-in guardrails enforce survey design requirements, block invalid state-level stratification, require `TRENDWT` across the 2012 redesign boundary, enforce HCUP Data Use Agreement small-cell suppression (`n <= 10`) with complementary suppression (`suppress_small_cells()`), and warn when raw hospital charges (`TOTCHG`) are analyzed without cost-to-charge ratio conversion (`apply_cost_conversion()`).

## Rates, Trends, Publication Tables, and External Benchmarks

* Population-based hospitalization and in-hospital mortality rate estimation (`calculate_annual_rates()`, `calculate_stratified_rates()`, `load_cdc_denominator()`) with Taylor-series standard error propagation.
* Survey-weighted quasi-Poisson trend analysis (`test_trend()`, `calculate_trends()`, `compare_trends()`) estimating annual percent change and testing between-group slope differences.
* DUA-compliant publication table builders (`make_table1()`, `make_rate_table()`, `make_trend_table()`, `make_counts_table()`, `export_table()`).
* Built-in catalog of 3,282 primary-source validation benchmarks across 10 internal domains (`get_hcupkit_benchmarks()`, `summarize_hcupkit_benchmarks()`).
