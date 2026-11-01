# HCUPkit

Tools for Working with HCUP Nationwide Inpatient Sample (NIS) Data in R.

HCUPkit provides an end-to-end pipeline for NIS research. It loads fixed-width ASCII and Parquet data, flags clinical conditions using official AHRQ classifications, constructs survey design objects, calculates population-based rates, tests temporal trends, and produces publication-ready tables. It also embeds methodological guardrails addressing common analytical errors identified in the NIS literature (Khera et al., JAMA 2017).

## Installation

```r
# Install from GitHub
remotes::install_github("cgbielick/HCUPkit")
```

Requires R >= 4.1.0 and NIS data files purchased from [HCUP](https://hcup-us.ahrq.gov/).

## Key Features

**Data Loading.** Year-specific NIS loaders (2011 to 2022) with automatic handling of the 2012 sampling redesign, the 2015 ICD-9-CM to ICD-10-CM transition, and the 2019 to 2020 schema revisions.

**Condition and Quality Indicator Flagging.** `flag_nis()` identifies hospitalizations matching ICD-9-CM or ICD-10-CM codes, AHRQ CCS or DXCCSR categories, AHRQ Prevention Quality Indicators (PQI v6.0 for ICD-9-CM and v2025 for ICD-10-CM), or a built-in library of 31 infectious, oncologic, and neurological conditions.

**Elixhauser Comorbidity Software.** `calculate_elixhauser()` supports both Classic 30-category Elixhauser (`version = "classic"`, default, with van Walraven 2009 weights) and AHRQ Elixhauser Comorbidity Software Refined for ICD-10-CM (`version = "cmr"`, v2025.1, supporting both the 20 POA-neutral NIS indicators and the full 38-indicator set with AHRQ Readmission and Mortality indices).

**Survey Design.** `create_survey_object()` and `process_parquet_to_survey()` configure NIS stratification (`NIS_STRATUM`), hospital clustering (`HOSP_NIS` / `HOSPID`), discharge weights (`DISCWT`), 2012 redesign trend weights (`TRENDWT`), and pooled multi-year cluster/stratum crossing (`cross_year_ids = TRUE`).

**Rate Calculations.** Population-based hospitalization and in-hospital mortality rates using external population denominators (including CDC AtlasPlus tables) with standard error propagation.

**Trend Analysis.** Survey-weighted quasi-Poisson regression via `test_trend()`, `calculate_trends()`, and `compare_trends()` for annual percent change and between-group slope comparisons.

**Publication Tables.** DUA-compliant Table 1 generation (via `gtsummary`), rate tables, trend tables, and count tables with automatic suppression of cells with unweighted counts `n <= 10`.

**Cost Conversion.** Converts total hospital charges (`TOTCHG`) to estimated costs via HCUP Cost-to-Charge Ratio (CCR) files (`apply_cost_conversion()`). CCR files are HCUP-restricted supplemental files and are not distributed with this package. Point `ccr_dir` at the CCR files provided with your HCUP data purchase.

## External Validation Against AHRQ Ground Truth

HCUPkit includes a built-in catalog of **3,282 primary-source validation benchmarks** across 10 domains (`get_hcupkit_benchmarks()` and `summarize_hcupkit_benchmarks()`), comparing package outputs against official AHRQ publications, SAS software specifications, pre-computed NIS grouper columns, and direct `survey` package calls:

1. **Multi-Year NIS Structure and Survey Totals (2019 to 2022).** Exact record counts, stratum hospital and discharge universes, and national weighted discharge totals (`36 / 36` exact match).
2. **NIS 2021 Core Continuous and Univariate Summaries (N = 6,666,752).** All 61 numeric variables (`N`, `Min`, `Max`, `Mean`, `Median`, `Sum`) plus high-precision `PROC UNIVARIATE` moments and SAS Definition 5 quantiles against AHRQ's `MaskedStats_NIS_2021_Core.PDF` (`442 / 442` exact match).
3. **NIS 2021 Core Categorical and MS-DRG Distributions (N = 6,666,752).** All 1,036 category and missing-value frequency cells across 28 categorical variables (including all ~760 `DRG_NoPOA` MS-DRGs and 26 `MDC_NoPOA` categories) against `MaskedStats_NIS_2021_Core.PDF` (`1,036 / 1,036` exact match).
4. **Stata `.Do` Schemas (2011 to 2022) and Fixed-Width ASCII Ingestion.** All 56 official AHRQ Stata load programs and 584 cell-by-cell column comparisons between raw `.ASC` ingestion and governed Parquet files (`640 / 640` exact match).
5. **AHRQ Clinical Crosswalks and Discharge-Level Groupers (CCS, DXCCSR, CMR).** Row-by-row verification of bundled AHRQ lookup tables and weights (`174 / 174`) plus discharge-level validation against pre-computed `CMR_*`, `DXCCSR_*`, and `DXCCS1..30` columns in NIS files (`100%` exact agreement on version-matched releases; all 22 cross-vintage differences accounted for by annual AHRQ codebook updates).
6. **AHRQ PQI v2025 Benchmarks and Differential Survey Estimators.** Full-sample 2022 NIS PQI numerators and invariants plus 20 differential checks against bare `survey::svydesign`, `svytotal`, `svymean`, `svyby`, and `svyglm` calls (`43 / 43` pass).

```r
library(HCUPkit)

# View the 10-domain internal benchmark summary
summarize_hcupkit_benchmarks(view = "all")

# View the compact 6-pillar summary table
summarize_hcupkit_benchmarks(view = "joss_summary")

# Query individual benchmark records
head(get_hcupkit_benchmarks(domain = "nis_2021_continuous_elements"))
```

## Methodological Guardrails

HCUPkit includes 8 guardrails addressing common NIS analytical errors. Four of the seven violation categories documented in Khera et al. (JAMA 2017) are enforced or detected programmatically, while the remaining three (discharge-versus-patient interpretation, hospital-level inference, and nonspecific secondary diagnosis codes) are addressed through documentation and startup messaging.

**Hard enforcement (errors that block execution):**

1. **State-level analysis prevention.** Errors when attempting sub-regional stratification because the NIS sampling design does not support state-level inference.
2. **Survey design enforcement.** Requires strata, hospital clusters, and discharge weights, and errors on constant or uniform weights.
3. **2012 redesign handling.** Detects analyses crossing the 2012 redesign boundary and requires `TRENDWT` for pre-2012 records.
4. **ICD-9/ICD-10 transition.** Automatically detects the coding era per year, including the 2015 Q1-Q3 and Q4 split.

**Warnings and detection:**

5. **DUA cell suppression.** Flags and suppresses cells with unweighted counts `n <= 10` along with complementary suppression.
6. **Subpopulation analysis protection.** Warns when data appears pre-filtered before survey design creation (`apply_analysis_exclusions()` subsets designs safely).
7. **Charge versus cost distinction.** Warns when raw hospital charges (`TOTCHG`) are analyzed without cost-to-charge ratio conversion.
8. **Discharge-not-patient messaging.** Reminds users at startup that NIS records represent hospitalizations rather than unique patients.

## Getting Started

```r
library(HCUPkit)

# See all available conditions in the built-in code library
list_conditions()

# Lookup ICD-10-CM codes for any AHRQ CCSR category
ccsr_to_icd10("INF006")

# Calculate Elixhauser comorbidities (Classic 30 or AHRQ CMR v2025.1)
data_elix <- calculate_elixhauser(your_data, version = "cmr", poa_mode = "nis_neutral")

# Create a survey design object
survey_obj <- create_survey_object(your_data)

# Compute weighted summaries with automatic DUA cell suppression
summaries <- calculate_survey_summaries(survey_obj, conditions = c("HIV", "PJP"))
```

See the package vignettes for complete workflows:

- `vignette("getting-started")` covers loading raw NIS files and computing your first weighted estimate.
- `vignette("rate-calculation-workflow")` covers population-based rate calculation.
- `vignette("survey-analysis-workflow")` covers survey design construction and subpopulation analysis.
- `vignette("trend-analysis-workflow")` covers survey-weighted trend modeling and visualization.

## Citation

If you use HCUPkit in your research, please cite:

> Bielick C (2026). HCUPkit: Tools for Working with HCUP Nationwide Inpatient Sample Data in R. R package version 1.1.2.9000. https://github.com/cgbielick/HCUPkit

## Note on Package Name

This package was formerly developed under the name HCUPtools. It was renamed to HCUPkit to avoid confusion with an unrelated CRAN package of that name. HCUPkit provides an end-to-end NIS analysis pipeline with methodological guardrails and AHRQ grouper implementations.

## HCUP Data Use Agreement

Users must comply with the HCUP Data Use Agreement. Key requirements include suppression of cells with `n <= 10` unweighted observations and no publication of state or hospital identifiers. HCUPkit enforces cell suppression automatically. See the full DUA from AHRQ for complete details.

No HCUP microdata or restricted supplemental files (including cost-to-charge ratio files) are distributed with this package. All bundled reference material comes from publicly available AHRQ/HCUP and CDC resources, and all test fixtures are synthetic (`data-raw/create_nis_synthetic.R`).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## License

MIT
