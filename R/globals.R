# Declarations for R CMD check: base-package functions used unqualified, and
# non-standard-evaluation column names referenced inside data.table/dplyr/ggplot2
# calls. These produce no runtime behavior; they only silence false-positive
# "no visible binding" / "no visible global function" NOTEs.

#' @importFrom dplyr %>%
#' @importFrom rlang .data
#' @importFrom stats approx end predict qnorm relevel reshape sd setNames start time
#' @importFrom utils modifyList object.size tail
#' @importFrom data.table data.table
NULL

utils::globalVariables(c(
  ".", "..keep_cols", ".death_flag",
  "AGE", "AGE_grp", "APICC", "CCR", "Cases", "DIED", "DISCWT", "DIVISION",
  "GAPICC", "Geography", "HOSPID_merge", "Indicator", "NIS_STRATUM",
  "PAY1", "PAY1_recoded", "PL_NCHS_final", "PL_NCHS_numeric", "RACE",
  "REGION", "REGION_num", "SEX", "TOTCHG", "TOTCOST", "URBAN", "URBAN_val",
  "X1", "YEAR", "YEAR_ALL", "Year", "ZIPINC_QRTL",
  "condition", "condition_labels", "icd_code_library",
  "dua_complementary", "dua_flag",
  "CMR_CBVD", "CMR_CBVD_POA", "CMR_CBVD_SQLA",
  "CMR_Index_Mortality", "CMR_Index_Readmission",
  "cmr_total", "cmr_total_no_aids",
  "elix_total", "elix_total_no_aids", "elix_vw_score",
  "excl_age_under_18", "excl_drg_invalid", "excl_missing_demog",
  "excl_obstetric", "excl_transfer", "excl_universal_any",
  "hosp_rate", "hosp_rate_ci_lower", "hosp_rate_ci_upper", "hosp_rate_results",
  "i", "interpolated", "is_2011minus", "is_2012plus",
  "mortality_rate", "mortality_rate_ci_lower", "mortality_rate_ci_upper",
  "mortality_rate_results", "n_deaths", "n_deaths_low", "n_deaths_se",
  "n_deaths_upp", "n_unweighted", "ns",
  "pwh_population", "quarter", "quarterly_pwh", "quarterly_value",
  "r_type", "rate", "readr_type", "row_type", "stata_type",
  "width", "year", "year_numeric"
))
