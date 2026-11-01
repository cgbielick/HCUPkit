# =============================================================================
# Create Synthetic NIS Test Data
#
# Generates a small, reproducible NIS-like dataset for CRAN-compatible testing.
# This data is SYNTHETIC and NOT for research - it exists solely to validate
# that package functions work correctly.
#
# Key properties:
#   - Spans multiple years (2011, 2012, 2018, 2020) to test year transitions
#   - Contains known HIV cases with specific ICD codes
#   - Has pre-computed expected outputs for validation
#   - Small enough for fast tests (~200 rows total)
#
# Output:
#   - inst/testdata/nis_synthetic.parquet (main fixture)
#   - inst/testdata/nis_synthetic_expected.rds (pre-computed answers)
#
# Usage:
#   source("data-raw/create_nis_synthetic.R")
#
# =============================================================================

library(arrow)
library(data.table)

# CRITICAL: Set seed for reproducibility
# All "random" values are deterministic with this seed
set.seed(20241201)

message("Creating synthetic NIS test data...")

# =============================================================================
# Configuration
# =============================================================================

# Years to include (tests key transitions)
# 2011: Pre-redesign (KEY, HOSPID), ICD-9
# 2012: Post-redesign (KEY_NIS, HOSP_NIS), ICD-9
# 2018: Post-redesign, ICD-10
# 2020: Recent year, ICD-10
YEARS <- c(2011, 2012, 2018, 2020)
ROWS_PER_YEAR <- 50

# Number of known HIV cases per year (for validation)
HIV_CASES_PER_YEAR <- 5

# ICD codes we'll inject
HIV_ICD9 <- c("042", "V08", "07953")
HIV_ICD10 <- c("B20", "Z21", "B97.35")
OI_ICD9 <- c("1363", "1170")  # PJP, Cryptococcosis
OI_ICD10 <- c("B59", "B45.1")  # PJP, Cryptococcosis

# =============================================================================
# Helper Functions
# =============================================================================

#' Generate a single year of synthetic NIS data
#' @param year Integer year
#' @param n_rows Number of rows
#' @param n_hiv Number of guaranteed HIV cases
#' @return data.table with NIS-like structure
generate_year <- function(year, n_rows = 50, n_hiv = 5) {

  is_pre_2012 <- year < 2012
  is_icd10 <- year >= 2016

  # Base identifiers
  dt <- data.table(
    YEAR = year,
    # Sequential unique keys
    KEY_temp = seq_len(n_rows) + (year - 2011) * 10000
  )

  # Year-specific key column names
  if (is_pre_2012) {
    dt[, KEY := KEY_temp]
    dt[, HOSPID := sample(100:150, n_rows, replace = TRUE)]
    dt[, KEY_NIS := NA_integer_]
    dt[, HOSP_NIS := NA_integer_]
  } else {
    dt[, KEY_NIS := KEY_temp]
    dt[, HOSP_NIS := sample(100:150, n_rows, replace = TRUE)]
    dt[, KEY := NA_integer_]
    dt[, HOSPID := NA_integer_]
  }
  dt[, KEY_temp := NULL]

  # Standardized columns (as created by flag_nis)
  dt[, KEY_final := fifelse(is.na(KEY_NIS), KEY, KEY_NIS)]
  dt[, HOSPID_final := fifelse(is.na(HOSP_NIS), HOSPID, HOSP_NIS)]

  # Survey design variables
  dt[, NIS_STRATUM := sample(1:10, n_rows, replace = TRUE)]
  dt[, DISCWT := round(runif(n_rows, min = 1.5, max = 8.0), 4)]

  # Demographics
  dt[, AGE := sample(18:85, n_rows, replace = TRUE)]
  dt[, FEMALE := sample(0:1, n_rows, replace = TRUE)]
  dt[, RACE := sample(1:6, n_rows, replace = TRUE,
                      prob = c(0.5, 0.2, 0.15, 0.05, 0.05, 0.05))]
  dt[, PAY1 := sample(1:6, n_rows, replace = TRUE,
                      prob = c(0.35, 0.25, 0.20, 0.10, 0.05, 0.05))]
  dt[, ZIPINC_QRTL := sample(1:4, n_rows, replace = TRUE)]

  # Clinical outcomes
  dt[, DIED := sample(0:1, n_rows, replace = TRUE, prob = c(0.95, 0.05))]
  dt[, LOS := pmax(1, round(rlnorm(n_rows, meanlog = 1.5, sdlog = 0.8)))]
  dt[, TOTCHG := round(rlnorm(n_rows, meanlog = 10, sdlog = 0.8), 2)]

  # Time variables
  dt[, DQTR := sample(1:4, n_rows, replace = TRUE)]
  dt[, AMONTH := sample(1:12, n_rows, replace = TRUE)]

  # Region (derived from stratum in real NIS, simplified here)
  dt[, REGION := fcase(
    NIS_STRATUM <= 3, "Northeast",
    NIS_STRATUM <= 5, "Midwest",
    NIS_STRATUM <= 8, "South",
    default = "West"
  )]

  # Initialize diagnosis columns with blanks
  if (is_icd10) {
    # ICD-10 era: I10_DX1-I10_DX40
    for (i in 1:40) {
      col_name <- paste0("I10_DX", i)
      dt[, (col_name) := ""]
    }
    # Also include empty ICD-9 columns for schema consistency
    for (i in 1:25) {
      col_name <- paste0("DX", i)
      dt[, (col_name) := ""]
    }
  } else {
    # ICD-9 era: DX1-DX25
    for (i in 1:25) {
      col_name <- paste0("DX", i)
      dt[, (col_name) := ""]
    }
    # Also include empty ICD-10 columns for schema consistency
    for (i in 1:40) {
      col_name <- paste0("I10_DX", i)
      dt[, (col_name) := ""]
    }
  }

  # Inject known HIV cases in first n_hiv rows
  # These will have DETERMINISTIC codes for test validation
  hiv_rows <- 1:n_hiv
  oi_rows <- (n_hiv + 1):(n_hiv + 3)  # 3 OI cases per year

  if (is_icd10) {
    # Inject HIV ICD-10 codes
    dt[hiv_rows, I10_DX1 := HIV_ICD10[1]]  # B20
    dt[hiv_rows[1:2], I10_DX2 := HIV_ICD10[2]]  # Z21 for first 2

    # Inject OI ICD-10 codes (some with HIV, some without)
    dt[oi_rows[1], I10_DX1 := HIV_ICD10[1]]  # HIV + OI
    dt[oi_rows[1], I10_DX2 := OI_ICD10[1]]   # PJP
    dt[oi_rows[2], I10_DX1 := OI_ICD10[2]]   # OI only (no HIV)
    dt[oi_rows[3], I10_DX1 := HIV_ICD10[1]]  # HIV + different OI
    dt[oi_rows[3], I10_DX3 := OI_ICD10[2]]   # Crypto in DX3

    # Add some random common diagnoses to non-HIV rows
    common_dx <- c("I10", "E11.9", "J18.9", "N17.9", "K92.0")
    non_hiv_rows <- setdiff(seq_len(n_rows), c(hiv_rows, oi_rows))
    dt[non_hiv_rows, I10_DX1 := sample(common_dx, length(non_hiv_rows), replace = TRUE)]

  } else {
    # Inject HIV ICD-9 codes
    dt[hiv_rows, DX1 := HIV_ICD9[1]]  # 042
    dt[hiv_rows[1:2], DX2 := HIV_ICD9[2]]  # V08 for first 2

    # Inject OI ICD-9 codes
    dt[oi_rows[1], DX1 := HIV_ICD9[1]]
    dt[oi_rows[1], DX2 := OI_ICD9[1]]  # PJP
    dt[oi_rows[2], DX1 := OI_ICD9[2]]  # OI only
    dt[oi_rows[3], DX1 := HIV_ICD9[1]]
    dt[oi_rows[3], DX3 := OI_ICD9[2]]

    # Add some random common diagnoses
    common_dx <- c("4019", "25000", "486", "5849", "5780")
    non_hiv_rows <- setdiff(seq_len(n_rows), c(hiv_rows, oi_rows))
    dt[non_hiv_rows, DX1 := sample(common_dx, length(non_hiv_rows), replace = TRUE)]
  }

  # Create HIV flag (what flag_nis would produce)
  if (is_icd10) {
    i10_cols <- paste0("I10_DX", 1:40)
    dt[, HIV := as.integer(rowSums(sapply(.SD, function(x) x %in% HIV_ICD10)) > 0),
       .SDcols = i10_cols]
  } else {
    dx_cols <- paste0("DX", 1:25)
    dt[, HIV := as.integer(rowSums(sapply(.SD, function(x) x %in% HIV_ICD9)) > 0),
       .SDcols = dx_cols]
  }

  return(dt)
}

# =============================================================================
# Generate Data
# =============================================================================

message("Generating data for years: ", paste(YEARS, collapse = ", "))

all_years <- rbindlist(
  lapply(YEARS, function(yr) {
    generate_year(yr, n_rows = ROWS_PER_YEAR, n_hiv = HIV_CASES_PER_YEAR)
  }),
  use.names = TRUE,
  fill = TRUE
)

message("Total rows: ", nrow(all_years))
message("Total HIV cases: ", sum(all_years$HIV))

# =============================================================================
# Compute Expected Values for Test Validation
# =============================================================================

message("\nComputing expected values for test validation...")

expected <- list(
  # Basic counts
  total_rows = nrow(all_years),
  rows_per_year = table(all_years$YEAR),

  # HIV counts (unweighted)
  hiv_count_total = sum(all_years$HIV),
  hiv_count_by_year = all_years[, .(hiv_count = sum(HIV)), by = YEAR],

  # Weighted HIV counts
  hiv_weighted_total = sum(all_years$HIV * all_years$DISCWT),
  hiv_weighted_by_year = all_years[, .(hiv_weighted = sum(HIV * DISCWT)), by = YEAR],

  # Survey design info
  n_strata = length(unique(all_years$NIS_STRATUM)),
  n_clusters_by_year = all_years[, .(n_clusters = uniqueN(HOSPID_final)), by = YEAR],

  # Year-specific structure tests
  year_2011_has_KEY = !all(is.na(all_years[YEAR == 2011, KEY])),
  year_2012_has_KEY_NIS = !all(is.na(all_years[YEAR == 2012, KEY_NIS])),

  # Weight summary
  weight_range = range(all_years$DISCWT),
  weight_sum = sum(all_years$DISCWT),

  # Rate calculation test values
  # For year 2020: calculate what rate should be
  rate_test_2020 = {
    yr_data <- all_years[YEAR == 2020]
    list(
      numerator = sum(yr_data$HIV * yr_data$DISCWT),
      # SE approximation (simplified for test)
      denominator_example = 10000,  # Example PWH population
      expected_rate = (sum(yr_data$HIV * yr_data$DISCWT) / 10000) * 100000
    )
  },

  # Metadata
  seed_used = 20241201,
  created_date = Sys.Date(),
  r_version = R.version.string
)

# Print summary
message("\n--- Expected Values Summary ---")
message("Total rows: ", expected$total_rows)
message("Total HIV (unweighted): ", expected$hiv_count_total)
message("Total HIV (weighted): ", round(expected$hiv_weighted_total, 2))
message("Strata: ", expected$n_strata)
message("Year 2011 has KEY: ", expected$year_2011_has_KEY)
message("Year 2012 has KEY_NIS: ", expected$year_2012_has_KEY_NIS)

# =============================================================================
# Save Outputs
# =============================================================================

# Create output directory
output_dir <- "inst/testdata"
if (!dir.exists(output_dir)) {
  dir.create(output_dir, recursive = TRUE)
  message("Created directory: ", output_dir)
}

# Save parquet file
parquet_path <- file.path(output_dir, "nis_synthetic.parquet")
arrow::write_parquet(all_years, parquet_path)
message("\nSaved: ", parquet_path, " (", file.size(parquet_path), " bytes)")

# Save expected values
expected_path <- file.path(output_dir, "nis_synthetic_expected.rds")
saveRDS(expected, expected_path)
message("Saved: ", expected_path)

# =============================================================================
# Validation
# =============================================================================

message("\n--- Validation ---")

# Read back and verify
verify_data <- arrow::read_parquet(parquet_path)
verify_expected <- readRDS(expected_path)

stopifnot(nrow(verify_data) == verify_expected$total_rows)
stopifnot(sum(verify_data$HIV) == verify_expected$hiv_count_total)

message("Validation passed!")
message("\nSynthetic test data created successfully.")
message("Run tests with: devtools::test()")
