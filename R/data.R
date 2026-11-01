#' ICD Code Library for Common Conditions
#'
#' A curated library of ICD-9-CM and ICD-10-CM diagnosis codes for common
#' conditions, including opportunistic infections, malignancies, and
#' neurological conditions. Each condition includes mappings to CCS
#' (Clinical Classifications Software) categories and CCSR (Clinical
#' Classifications Software Refined) codes where applicable.
#'
#' @format A named list where each element represents a condition and contains:
#' \describe{
#'   \item{icd9}{Character vector of ICD-9-CM codes}
#'   \item{icd10}{Character vector of ICD-10-CM codes}
#'   \item{ccs}{Numeric vector of CCS category codes (NULL if not applicable)}
#'   \item{ccsr}{Character vector of CCSR codes (NULL if not applicable)}
#'   \item{description}{Character string describing the condition}
#' }
#'
#' @details
#' ## Available Conditions
#'
#' \strong{Infectious Diseases:}
#' \itemize{
#'   \item \code{HIV}: Human immunodeficiency virus (HIV) disease
#'   \item \code{anyTB}: Tuberculosis (all forms, via CCS category 1)
#' }
#'
#' ## Usage
#'
#' The library can be used in three ways:
#'
#' 1. **Directly access codes:**
#' \preformatted{
#' library(HCUPkit)
#' icd_code_library$HIV$icd9   # ICD-9 codes for HIV
#' icd_code_library$HIV$icd10  # ICD-10 codes for HIV
#' }
#'
#' 2. **Use with flag_nis() manually:**
#' \preformatted{
#' flag_nis(
#'   dx_codes_9 = list(HIV = icd_code_library$HIV$icd9),
#'   dx_codes_10 = list(HIV = icd_code_library$HIV$icd10),
#'   ccs_codes_9 = list(HIV = icd_code_library$HIV$ccs),
#'   ...
#' )
#' }
#'
#' 3. **Use convenience wrapper (recommended):**
#' \preformatted{
#' flag_nis(
#'   parquet_dir = "data/parquet",
#'   output_dir = "data/flagged",
#'   years = 2011:2022,
#'   conditions = c("HIV", "anyTB")  # Just condition names!
#' )
#' }
#'
#' ## Exploring the Library
#'
#' Use helper functions to explore available conditions:
#' \preformatted{
#' list_conditions()              # List all condition names
#' get_condition("HIV")           # Get details for specific condition
#' print_library_summary()        # Print summary table
#' }
#'
#' @seealso
#' \itemize{
#'   \item \code{\link{flag_nis}} - Core flagging function
#'   \item \code{\link{list_conditions}} - List available conditions
#' }
#'
#' @examples
#' \dontrun{
#' # List all available conditions
#' names(icd_code_library)
#'
#' # View HIV codes and mappings
#' icd_code_library$HIV
#'
#' # Print summary of entire library
#' print_library_summary()
#'
#' # Use in flag_nis
#' flag_nis(
#'   parquet_dir = "Data/NIS/parquet",
#'   output_dir = "analysis/output",
#'   years = 2022,
#'   conditions = c("HIV", "anyTB")
#' )
#' }
#'
#' @source
#' ICD codes curated from HCUP Clinical Classifications Software (CCS) and
#' Clinical Classifications Software Refined (CCSR) documentation.
#'
"icd_code_library"

#' Synthetic NIS Test Data
#'
#' A small, reproducible synthetic dataset mimicking NIS structure for testing.
#' This data is SYNTHETIC and NOT for research - it exists solely to validate
#' that package functions work correctly.
#'
#' @format A parquet file located at \code{inst/testdata/nis_synthetic.parquet}
#' with 200 rows (50 per year) and the following structure:
#' \describe{
#'   \item{YEAR}{Integer year: 2011, 2012, 2018, or 2020}
#'   \item{KEY/KEY_NIS}{Unique record identifier (year-dependent)}
#'   \item{HOSPID/HOSP_NIS}{Hospital identifier (year-dependent)}
#'   \item{KEY_final}{Standardized key (works for all years)}
#'   \item{HOSPID_final}{Standardized hospital ID (works for all years)}
#'   \item{NIS_STRATUM}{Stratification variable (1-10)}
#'   \item{DISCWT}{Discharge weight (1.5-8.0)}
#'   \item{AGE}{Age in years (18-85)}
#'   \item{FEMALE}{Sex indicator (0/1)}
#'   \item{RACE}{Race category (1-6)}
#'   \item{PAY1}{Primary payer (1-6)}
#'   \item{ZIPINC_QRTL}{Income quartile (1-4)}
#'   \item{DIED}{In-hospital mortality (0/1)}
#'   \item{LOS}{Length of stay in days}
#'   \item{TOTCHG}{Total charges}
#'   \item{DQTR}{Discharge quarter (1-4)}
#'   \item{DX1-DX25}{ICD-9 diagnosis codes (2011-2012 only)}
#'   \item{I10_DX1-I10_DX40}{ICD-10 diagnosis codes (2018-2020 only)}
#'   \item{HIV}{Pre-computed HIV flag (0/1)}
#' }
#'
#' @details
#' The synthetic data is generated with a fixed random seed (20241201) for
#' reproducibility. It includes:
#' \itemize{
#'   \item 5 known HIV cases per year (20 total)
#'   \item 3 opportunistic infection cases per year
#'   \item Year-specific column structures (2012 redesign, ICD-10 transition)
#'   \item Pre-computed expected values for test validation
#' }
#'
#' Use \code{arrow::read_parquet(system.file("testdata", "nis_synthetic.parquet",
#' package = "HCUPkit"))} to load the data directly.
#'
#' Expected values are stored in \code{inst/testdata/nis_synthetic_expected.rds}.
#'
#' @section Testing Use:
#' This data enables CRAN-compatible testing without requiring real NIS data.
#' Tests use helper functions from \code{tests/testthat/helper-fixtures.R}:
#' \itemize{
#'   \item \code{load_test_data()} - Load the synthetic parquet
#'   \item \code{load_expected_values()} - Load pre-computed validation values
#'   \item \code{create_test_survey()} - Create survey object from fixture
#'   \item \code{skip_if_no_fixture()} - Skip tests if fixture unavailable
#' }
#'
#' @note
#' NOT FOR RESEARCH USE. This data is purely synthetic and does not represent
#' real patient information or valid statistical estimates.
#'
#' @source Generated by \code{data-raw/create_nis_synthetic.R}
#' @name nis_synthetic
NULL


#' Condition Labels for Display
#'
#' A named character vector mapping internal condition codes to publication-ready
#' display names. Useful for generating tables, figures, and reports.
#'
#' @format A named character vector with condition codes as names and display
#'   labels as values. Includes both current CCS-based names and legacy names
#'   for backward compatibility.
#'
#' @details
#' Current condition names (CCS-based):
#' \itemize{
#'   \item \code{anyOI}: Any Opportunistic Infection
#'   \item \code{candida_lung}: Pulmonary Candidiasis
#'   \item \code{candida_eso}: Esophageal Candidiasis
#'   \item \code{coccidioidomycosis}: Coccidioidomycosis
#'   \item \code{cryptococcosis}: Cryptococcosis
#'   \item \code{cryptosporidiosis}: Cryptosporidiosis
#'   \item \code{cytomegalovirus}: Cytomegalovirus Disease
#'   \item \code{dissem_MAC}: Disseminated MAC
#'   \item \code{histoplasmosis}: Histoplasmosis
#'   \item \code{isosporiasis}: Isosporiasis
#'   \item \code{PJP}: Pneumocystis jirovecii Pneumonia
#'   \item \code{anyTB}: Tuberculosis
#'   \item \code{toxoplasmosis}: Toxoplasmosis
#' }
#'
#' Legacy names (backward compatibility):
#' \itemize{
#'   \item \code{candLung}, \code{candEso}, \code{cocci}, \code{crypto},
#'     \code{cmv}, \code{cryptospor}, \code{histo}, \code{isospor},
#'     \code{toxo}, \code{anyTB}, \code{pulmTB} (legacy alias for anyTB)
#' }
#'
#' @examples
#' # Get display name for a condition
#' condition_labels["PJP"]
#' # "Pneumocystis jirovecii Pneumonia"
#'
#' # Use in table generation
#' conditions <- c("anyOI", "PJP", "candida_eso")
#' display_names <- condition_labels[conditions]
#'
#' @seealso
#' \itemize{
#'   \item \code{\link{condition_groups}} - Predefined groupings for tables
#'   \item \code{\link{make_trend_table}} - Uses labels for table generation
#' }
#'
#' @source Generated by \code{data-raw/create_condition_labels.R}
"condition_labels"


#' Condition Groups for Table Organization
#'
#' A named list defining logical groupings of conditions for use in
#' publication tables. Separates main conditions from supplementary ones.
#'
#' @format A named list with the following elements:
#' \describe{
#'   \item{oi_main}{Character vector of main OI conditions for primary tables}
#'   \item{oi_supplementary}{Character vector of supplementary OI conditions}
#'   \item{malignancies}{Character vector of AIDS-defining malignancies}
#'   \item{neurological}{Character vector of neurological conditions}
#' }
#'
#' @examples
#' # Get main OI conditions for Table 2
#' condition_groups$oi_main
#'
#' \dontrun{
#' # Create main and supplementary tables (needs a prepared NIS data frame)
#' main_table <- make_trend_table(data, conditions = condition_groups$oi_main)
#' supp_table <- make_trend_table(data, conditions = condition_groups$oi_supplementary)
#' }
#'
#' @seealso \code{\link{condition_labels}}
#' @source Generated by \code{data-raw/create_condition_labels.R}
"condition_groups"


#' Standard Region Ordering
#'
#' A character vector defining the standard ordering of U.S. Census regions
#' for consistent display in tables and figures.
#'
#' @format A character vector: \code{c("Northeast", "Midwest", "South", "West")}
#'
#' @examples
#' # The standard region ordering
#' region_order
#'
#' \dontrun{
#' # Use for ordering factor levels (needs a prepared NIS data frame)
#' data$region <- factor(data$region, levels = region_order)
#' make_trend_table(data, regions = region_order)
#' }
#'
#' @source Generated by \code{data-raw/create_condition_labels.R}
"region_order"


#' AHRQ Prevention Quality Indicator (PQI) Definition Map
#'
#' A lookup table mapping each supported AHRQ Prevention Quality Indicator (PQI)
#' to the specification needed to flag it in NIS data: eligible age range,
#' required diagnosis position, composite membership, and the AHRQ format code
#' blocks used for the numerator and exclusions.
#'
#' @format A data frame with 10 rows (one per supported PQI) and 9 columns:
#' \describe{
#'   \item{pqi_num}{Integer AHRQ PQI number (e.g., 1, 3, 5)}
#'   \item{pqi_name}{Character indicator name}
#'   \item{age_min}{Integer minimum eligible age (\code{NA} if none)}
#'   \item{age_max}{Integer maximum eligible age (\code{NA} if none)}
#'   \item{dx_position}{Character required diagnosis position (e.g., "principal")}
#'   \item{in_composite}{Character AHRQ composite memberships (e.g., "90,92")}
#'   \item{numerator_blocks}{Character AHRQ format block(s) defining the numerator}
#'   \item{exclusion_dx_blocks}{Character AHRQ diagnosis-exclusion format block(s)}
#'   \item{exclusion_pr_blocks}{Character AHRQ procedure-exclusion format block(s)}
#' }
#'
#' @source AHRQ Quality Indicators, Prevention Quality Indicators technical
#'   specifications. Generated by \code{data-raw/build_pqi_formats.R}.
"pqi_indicator_map"
