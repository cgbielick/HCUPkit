# =============================================================================
# Test Helper Functions and Fixtures
#
# This file is automatically sourced before any tests run.
# It provides:
#   - Functions to load synthetic test data
#   - Pre-computed expected values for validation
#   - Survey object creation helpers
#   - Skip condition helpers
#
# =============================================================================

# =============================================================================
# Fixture Loading Functions
# =============================================================================

#' Check if synthetic test data is available
#' @return Logical
has_test_fixture <- function() {
  path <- system.file("testdata", "nis_synthetic.parquet", package = "HCUPkit")
  file.exists(path) && path != ""
}

#' Load synthetic NIS test data
#' @return data.table with synthetic NIS data, or NULL if not available
#' @examples
#' data <- load_test_data()
#' if (!is.null(data)) {
#'   # run tests
#' }
load_test_data <- function() {
  path <- system.file("testdata", "nis_synthetic.parquet", package = "HCUPkit")

  # Fallback for development (not installed)
  if (!file.exists(path) || path == "") {
    path <- file.path("inst", "testdata", "nis_synthetic.parquet")
  }
  if (!file.exists(path)) {
    path <- file.path("..", "..", "inst", "testdata", "nis_synthetic.parquet")
  }

  if (!file.exists(path)) {
    return(NULL)
  }

  dt <- arrow::read_parquet(path)
  if (!"PJP" %in% names(dt)) {
    dt$PJP <- as.integer(
      (!is.na(dt$I10_DX1) & dt$I10_DX1 == "B59") |
      (!is.na(dt$I10_DX2) & dt$I10_DX2 == "B59") |
      (!is.na(dt$DX1) & dt$DX1 == "1363") |
      (!is.na(dt$DX2) & dt$DX2 == "1363")
    )
  }
  if (!"anyOI" %in% names(dt)) {
    dt$anyOI <- dt$PJP
  }
  dt
}

#' Load pre-computed expected values for test validation
#' @return List of expected values, or NULL if not available
load_expected_values <- function() {
  path <- system.file("testdata", "nis_synthetic_expected.rds", package = "HCUPkit")

  # Fallback for development
  if (!file.exists(path) || path == "") {
    path <- file.path("inst", "testdata", "nis_synthetic_expected.rds")
  }
  if (!file.exists(path)) {
    path <- file.path("..", "..", "inst", "testdata", "nis_synthetic_expected.rds")
  }

  if (!file.exists(path)) {
    return(NULL)
  }

  readRDS(path)
}

#' Create a survey design object from test data
#'
#' Wraps create_survey_object() with the synthetic test data.
#' Survey objects are created fresh each test run (not cached to disk).
#'
#' @param data Optional data.table. If NULL, loads test fixture.
#' @param verbose Logical. Print progress messages.
#' @return srvyr survey design object, or NULL if data unavailable
create_test_survey <- function(data = NULL, verbose = FALSE) {
  if (is.null(data)) {
    data <- load_test_data()
  }


  if (is.null(data)) {
    return(NULL)
  }

  # Use create_survey_object from the package
  # Suppress messages in tests unless verbose
  if (verbose) {
    create_survey_object(
      data = data,
      id_var = "HOSPID_final",
      weight_var = "DISCWT",
      strata_var = "NIS_STRATUM",
      nest = TRUE,
      lonely_psu = "adjust",
      validate_weights = TRUE,
      verbose = TRUE
    )
  } else {
    suppressWarnings(suppressMessages(
      create_survey_object(
        data = data,
        id_var = "HOSPID_final",
        weight_var = "DISCWT",
        strata_var = "NIS_STRATUM",
        nest = TRUE,
        lonely_psu = "adjust",
        validate_weights = TRUE,
        verbose = FALSE
      )
    ))
  }
}

# =============================================================================
# Skip Condition Helpers
# =============================================================================
#' Skip test if synthetic fixture is not available
skip_if_no_fixture <- function() {
  if (!has_test_fixture()) {
    testthat::skip("Synthetic test fixture not available")
  }
}

#' Skip test if running on CRAN and real NIS data is required
#' Use this for integration tests that need actual NIS files
skip_if_no_real_nis <- function(parquet_dir = NULL) {
  testthat::skip_on_cran()

  if (is.null(parquet_dir)) {
    # Default location
    parquet_dir <- file.path(dirname(getwd()), "Data", "NIS", "parquet")
  }

  if (!dir.exists(parquet_dir)) {
    testthat::skip("Real NIS parquet directory not available")
  }
}

#' Skip test if CDC denominator files are not available
skip_if_no_denominators <- function() {
  path <- system.file("extdata", "denominators", "AP_region.csv", package = "HCUPkit")

  # Fallback for development
  if (!file.exists(path) || path == "") {
    path <- file.path("inst", "extdata", "denominators", "AP_region.csv")
  }
  if (!file.exists(path)) {
    path <- file.path("..", "..", "inst", "extdata", "denominators", "AP_region.csv")
  }

  if (!file.exists(path)) {
    testthat::skip("CDC denominator files not available")
  }
}

# =============================================================================
# Test Data Subsets
# =============================================================================

#' Get test data for a specific year
#' @param year Integer year (2011, 2012, 2018, or 2020)
#' @return data.table subset for that year
get_test_year <- function(year) {
  data <- load_test_data()
  if (is.null(data)) return(NULL)
  data[data$YEAR == year, ]
}

#' Get only HIV-positive rows from test data
#' @return data.table of HIV+ rows
get_test_hiv_cases <- function() {
  data <- load_test_data()
  if (is.null(data)) return(NULL)
  data[data$HIV == 1, ]
}

# =============================================================================
# Expected Value Accessors
# =============================================================================

#' Get expected HIV count (for validation)
#' @param weighted Logical. Return weighted or unweighted count.
#' @return Numeric expected value
expected_hiv_count <- function(weighted = FALSE) {
  exp <- load_expected_values()
  if (is.null(exp)) return(NA)

  if (weighted) {
    exp$hiv_weighted_total
  } else {
    exp$hiv_count_total
  }
}

#' Get expected row count
#' @return Integer
expected_total_rows <- function() {
  exp <- load_expected_values()
  if (is.null(exp)) return(NA)
  exp$total_rows
}

# =============================================================================
# Denominator Helpers
# =============================================================================

#' Get path to bundled CDC denominator files
#' @param filename Character. Name of file (e.g., "AP_region.csv")
#' @return Full path to file, or NULL if not found
get_denominator_path <- function(filename = "AP_region.csv") {
  path <- system.file("extdata", "denominators", filename, package = "HCUPkit")

  # Fallback for development
  if (!file.exists(path) || path == "") {
    path <- file.path("inst", "extdata", "denominators", filename)
  }
  if (!file.exists(path)) {
    path <- file.path("..", "..", "inst", "extdata", "denominators", filename)
  }

  if (file.exists(path)) path else NULL
}

# =============================================================================
# Message at Load Time (helpful for debugging)
# =============================================================================

if (interactive()) {
  message("HCUPkit test helpers loaded")
  if (has_test_fixture()) {
    message("  Synthetic test fixture: AVAILABLE")
  } else {
    message("  Synthetic test fixture: NOT FOUND")
  }
}
