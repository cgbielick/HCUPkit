# Test suite for NIS_proc_flags.R validation features
# Tests the new validation and auto-detection functionality
#
# NOTE: Tests limit parquet reads to 100,000 rows for performance
# This is sufficient to validate column detection, validation, and error handling
# without loading multi-million row files.

library(testthat)
library(arrow)
library(dplyr)

# Functions are loaded via devtools::load_all() when run with devtools::test()

# Helper: Get test data paths (falls back to synthetic parquet fixtures in tempdir)
get_test_parquet_dir <- function() {
  test_dir <- file.path(dirname(getwd()), "Data", "NIS", "parquet")
  if (dir.exists(test_dir)) {
    return(test_dir)
  }

  synth_dir <- file.path(tempdir(), "hcupkit_val_parquet")
  if (!file.exists(file.path(synth_dir, "NIS_2012_Core.parquet"))) {
    dir.create(synth_dir, recursive = TRUE, showWarnings = FALSE)
    d <- load_test_data()
    if (is.null(d)) {
      skip("Synthetic test data not found")
    }
    d <- as.data.frame(d)
    if (!"FEMALE" %in% names(d)) d$FEMALE <- ifelse(d$SEX == 1, 1L, 0L)

    d2011 <- d[d$YEAR == 2011, , drop = FALSE]
    d2011$KEY <- d2011$KEY_final
    d2011$HOSPID <- d2011$HOSPID_final
    arrow::write_parquet(d2011, file.path(synth_dir, "NIS_2011_Core.parquet"))

    d2012 <- d[d$YEAR == 2012, , drop = FALSE]
    d2012$KEY_NIS <- d2012$KEY_final
    d2012$HOSP_NIS <- d2012$HOSPID_final
    arrow::write_parquet(d2012, file.path(synth_dir, "NIS_2012_Core.parquet"))

    d2018 <- d[d$YEAR == 2018, , drop = FALSE]
    d2018$KEY_NIS <- d2018$KEY_final
    d2018$HOSP_NIS <- d2018$HOSPID_final
    arrow::write_parquet(d2018, file.path(synth_dir, "NIS_2018_Core.parquet"))
  }
  return(synth_dir)
}

get_data_dict_path <- function() {
  # Try installed package location first
  dict_path <- system.file("extdata/nis_data_dictionary.parquet", package = "HCUPkit")

  # If not found (e.g., running via source()), try development location
  if (!file.exists(dict_path) || dict_path == "") {
    dict_path <- file.path(getwd(), "inst", "extdata", "nis_data_dictionary.parquet")
  }
  if (!file.exists(dict_path)) {
    dict_path <- file.path("..", "..", "inst", "extdata", "nis_data_dictionary.parquet")
  }

  if (!file.exists(dict_path)) {
    skip("Data dictionary not found in package")
  }
  return(dict_path)
}

get_test_output_dir <- function() {
  output_dir <- file.path(tempdir(), "hcupkit_val_output", "flagged")
  if (!dir.exists(output_dir)) {
    dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  }
  return(output_dir)
}

# ============================================================================
# Test get_year_columns() function
# ============================================================================
describe("get_year_columns", {

  test_that("returns columns for valid year from data dictionary", {
    skip_if_not(file.exists(get_data_dict_path()),
                "Data dictionary not available")

    # Test 2012 (transition year)
    cols_2012 <- get_year_columns(2012, file_type = "Core")

    expect_true(is.character(cols_2012))
    expect_true(length(cols_2012) > 0)
    expect_true("AGE" %in% cols_2012)
    expect_true("YEAR" %in% cols_2012)
    expect_true("DISCWT" %in% cols_2012)
    expect_true("KEY_NIS" %in% cols_2012)  # 2012+ uses KEY_NIS
    expect_true("HOSP_NIS" %in% cols_2012) # 2012+ uses HOSP_NIS
  })

  test_that("returns correct columns for 2018 (ICD-10 era)", {
    skip_if_not(file.exists(get_data_dict_path()),
                "Data dictionary not available")

    cols_2018 <- get_year_columns(2018, file_type = "Core")

    # Should have I10_DX columns, not DX columns
    i10_dx_cols <- grep("^I10_DX[0-9]+$", cols_2018, value = TRUE)
    dx9_cols <- grep("^DX[0-9]+$", cols_2018, value = TRUE)

    expect_true(length(i10_dx_cols) > 0)
    expect_equal(length(dx9_cols), 0)  # No ICD-9 DX columns in 2018
  })

  test_that("handles 2015 special case (Q1Q3)", {
    skip_if_not(file.exists(get_data_dict_path()),
                "Data dictionary not available")

    cols_2015 <- get_year_columns(2015, file_type = "Core")

    expect_true(is.character(cols_2015))
    expect_true(length(cols_2015) > 0)
    expect_true("AGE" %in% cols_2015)
  })

  test_that("throws error for invalid year", {
    skip_if_not(file.exists(get_data_dict_path()),
                "Data dictionary not available")

    expect_error(
      get_year_columns(2010, file_type = "Core"),
      "not found in data dictionary"
    )
  })
})

test_that("smart position limits select numeric DX and PR positions", {
  skip_if_not(file.exists(get_data_dict_path()),
              "Data dictionary not available")

  columns <- build_smart_columns(
    years = 2022,
    covariate_cols = character(),
    max_dx10 = 25,
    max_pr10 = 15
  )

  expect_identical(
    grep("^I10_DX[0-9]+$", columns, value = TRUE),
    paste0("I10_DX", 1:25)
  )
  expect_identical(
    grep("^I10_PR[0-9]+$", columns, value = TRUE),
    paste0("I10_PR", 1:15)
  )
})

test_that("process_year returns an explicit status for a processing failure", {
  testthat::local_mocked_bindings(
    read_year_data = function(...) stop("synthetic processing failure"),
    .package = "HCUPkit"
  )

  expect_message(
    result <- process_year(
      current_year = 2022,
      parquet_dir = tempdir(),
      output_dir = tempdir(),
      import_cols = character(),
      rename_mapping = list(),
      discwt_data = NULL,
      dx_codes_9 = NULL,
      dx_codes_10 = NULL,
      pr_codes_9 = NULL,
      pr_codes_10 = NULL,
      ccs_codes_9 = NULL,
      aggregate_flags = NULL,
      flag_type = "binary",
      old_weights = 1,
      weights_dir = NULL,
      num_cores = 1,
      dry_run = TRUE,
      icd_version = "both"
    ),
    "Error processing year 2022: synthetic processing failure"
  )

  expect_type(result, "list")
  expect_identical(result$year, "2022")
  expect_identical(result$status, "error")
  expect_match(result$error, "synthetic processing failure", fixed = TRUE)
})

# ============================================================================
# Test validate_mandatory_columns() function
# ============================================================================
describe("validate_mandatory_columns", {

  test_that("validates mandatory columns exist for 2012+ file", {
    test_dir <- get_test_parquet_dir()
    test_file <- file.path(test_dir, "NIS_2012_Core.parquet")

    skip_if_not(file.exists(test_file), "Test parquet file not found")

    # Should not throw error if all mandatory columns exist
    expect_silent({
      mandatory <- validate_mandatory_columns(test_file, 2012)
    })

    mandatory <- validate_mandatory_columns(test_file, 2012)

    expect_true("YEAR" %in% mandatory)
    expect_true("AGE" %in% mandatory)
    expect_true("DISCWT" %in% mandatory)
    expect_true("KEY_NIS" %in% mandatory)
    expect_true("HOSP_NIS" %in% mandatory)
  })

  test_that("validates mandatory columns exist for 2018 file", {
    test_dir <- get_test_parquet_dir()
    test_file <- file.path(test_dir, "NIS_2018_Core.parquet")

    skip_if_not(file.exists(test_file), "Test parquet file not found")

    mandatory <- validate_mandatory_columns(test_file, 2018)

    expect_true("YEAR" %in% mandatory)
    expect_true("AGE" %in% mandatory)
    expect_true("DISCWT" %in% mandatory)
    expect_true("KEY_NIS" %in% mandatory)
    expect_true("HOSP_NIS" %in% mandatory)
  })

  test_that("uses correct KEY/HOSP columns for pre-2012 years", {
    # For years <= 2011, should expect KEY and HOSPID instead of KEY_NIS/HOSP_NIS
    test_dir <- get_test_parquet_dir()
    test_file <- file.path(test_dir, "NIS_2011_Core.parquet")

    skip_if_not(file.exists(test_file), "Test parquet file not found")

    mandatory <- validate_mandatory_columns(test_file, 2011)

    expect_true("KEY" %in% mandatory)
    expect_true("HOSPID" %in% mandatory)
  })
})

# ============================================================================
# Test safe_read_parquet() function
# ============================================================================
describe("safe_read_parquet", {

  test_that("reads parquet file with all requested columns", {
    test_dir <- get_test_parquet_dir()
    test_file <- file.path(test_dir, "NIS_2012_Core.parquet")

    skip_if_not(file.exists(test_file), "Test parquet file not found")

    cols_to_read <- c("AGE", "YEAR", "DISCWT", "KEY_NIS", "HOSP_NIS")

    df <- safe_read_parquet(test_file, cols_to_read, 2012, n_max = 100000)

    expect_true(is.data.frame(df))
    expect_true(all(cols_to_read %in% names(df)))
    expect_true(nrow(df) > 0)
    expect_lte(nrow(df), 100000)
  })

  test_that("auto-includes mandatory columns even if not requested", {
    test_dir <- get_test_parquet_dir()
    test_file <- file.path(test_dir, "NIS_2012_Core.parquet")

    skip_if_not(file.exists(test_file), "Test parquet file not found")

    # Request only FEMALE, but mandatory columns should be auto-added
    cols_to_read <- c("FEMALE")

    df <- safe_read_parquet(test_file, cols_to_read, 2012, n_max = 100000)

    expect_true("AGE" %in% names(df))
    expect_true("YEAR" %in% names(df))
    expect_true("DISCWT" %in% names(df))
    expect_true("KEY_NIS" %in% names(df))
    expect_true("HOSP_NIS" %in% names(df))
    expect_true("FEMALE" %in% names(df))
    expect_lte(nrow(df), 100000)
  })

  test_that("warns about missing non-DX/PR columns", {
    test_dir <- get_test_parquet_dir()
    test_file <- file.path(test_dir, "NIS_2012_Core.parquet")

    skip_if_not(file.exists(test_file), "Test parquet file not found")

    # Request columns that don't exist (not DX/PR related)
    cols_to_read <- c("AGE", "FAKE_COLUMN_123", "ANOTHER_FAKE_COL")

    expect_warning(
      df <- safe_read_parquet(test_file, cols_to_read, 2012, n_max = 100000),
      "not found"
    )

    # Should still return data with available columns
    expect_true(is.data.frame(df))
    expect_true("AGE" %in% names(df))
    expect_lte(nrow(df), 100000)
  })

  test_that("handles missing DX columns gracefully (expected variation)", {
    test_dir <- get_test_parquet_dir()
    test_file <- file.path(test_dir, "NIS_2012_Core.parquet")

    skip_if_not(file.exists(test_file), "Test parquet file not found")

    # 2012 has DX1-25, request DX1-40 (some won't exist)
    cols_to_read <- c("AGE", paste0("DX", 1:40))

    # Should not throw error, just read available DX columns
    df <- safe_read_parquet(test_file, cols_to_read, 2012, n_max = 100000)

    expect_true(is.data.frame(df))
    expect_true("AGE" %in% names(df))

    # Should have some DX columns
    dx_cols <- grep("^DX[0-9]+$", names(df), value = TRUE)
    expect_true(length(dx_cols) > 0)
    expect_lte(nrow(df), 100000)
  })

  test_that("throws error if file missing mandatory columns", {
    # Create a temporary parquet file missing mandatory columns
    temp_dir <- tempdir()
    temp_file <- file.path(temp_dir, "test_invalid.parquet")

    # Create minimal data frame without mandatory columns
    test_data <- data.frame(
      FAKE_COL = 1:10,
      ANOTHER_COL = letters[1:10]
    )

    arrow::write_parquet(test_data, temp_file)

    expect_error(
      safe_read_parquet(temp_file, c("FAKE_COL"), 2012, n_max = 100000),
      "missing required NIS columns"
    )

    # Cleanup
    unlink(temp_file)
  })
})

# ============================================================================
# Test directory validation in main function
# ============================================================================
describe("flag_nis directory validation", {

  test_that("throws error if parquet_dir doesn't exist", {
    fake_dir <- "/path/that/does/not/exist/nowhere"

    expect_error(
      flag_nis(
        parquet_dir = fake_dir,
        output_dir = tempdir(),
        years = 2012,
        dx_codes_10 = list(test = c("B20"))
      ),
      "Parquet directory not found"
    )
  })

  test_that("provides helpful error message for missing directory", {
    fake_dir <- "/fake/directory"

    expect_error(
      flag_nis(
        parquet_dir = fake_dir,
        output_dir = tempdir(),
        years = 2012,
        dx_codes_10 = list(test = c("B20"))
      ),
      "NIS_YYYY_Core.parquet"
    )
  })
})

# ============================================================================
# Test file naming error messages
# ============================================================================
describe("file not found error messages", {

  test_that("provides helpful error when parquet file missing", {
    test_dir <- get_test_parquet_dir()

    # Create temporary output directory
    temp_output <- file.path(tempdir(), "nis_test_output")
    dir.create(temp_output, showWarnings = FALSE, recursive = TRUE)

    # Try to process a valid data-dictionary year that doesn't have a parquet file in test_dir
    expect_error(
      suppressWarnings(flag_nis(
        parquet_dir = test_dir,
        output_dir = temp_output,
        years = 2013,  # Valid year in dictionary without a parquet file in test_dir
        dx_codes_9 = list(test = c("042"))
      )),
      "Parquet file not found"
    )

    # Cleanup
    unlink(temp_output, recursive = TRUE)
  })
})

# ============================================================================
# Integration test: Full workflow with auto-detection
# ============================================================================
describe("Integration: auto-detection workflow", {

  test_that("processes year with auto-detected columns and creates valid output", {
    test_dir <- get_test_parquet_dir()
    test_file <- file.path(test_dir, "NIS_2012_Core.parquet")

    skip_if_not(file.exists(test_file), "Test parquet file not found")
    skip_if_not(file.exists(get_data_dict_path()),
                "Data dictionary not available")

    # Use dedicated test output directory parallel to parquet directory
    test_output <- get_test_output_dir()

    # Clean any existing test output files
    existing_files <- list.files(dirname(test_output), pattern = "core_2012.*\\.parquet$",
                                  full.names = TRUE, recursive = TRUE)
    if (length(existing_files) > 0) {
      unlink(existing_files)
    }

    # Run with import_cols = NULL to trigger auto-detection
    # Using n_max = 100000 to limit rows for performance
    # Turn off dry_run to actually write and validate output
    result <- suppressWarnings(suppressMessages(
      flag_nis(
        parquet_dir = test_dir,
        output_dir = test_output,
        years = 2012,
        dx_codes_9 = list(HIV = c("042")),
        import_cols = NULL,  # Trigger auto-detection
        convert_costs = FALSE,
        icd_version = "9",
        num_cores = 1,
        n_max = 100000,      # Limit rows for testing
        dry_run = FALSE      # Actually write output
      )
    ))

    # Function should report an explicit successful per-year status.
    expect_type(result, "list")
    expect_identical(result[["2012"]]$status, "ok")

    # Validate output files were created
    full_output <- file.path(test_output, "core_2012_full.parquet")
    lean_output <- file.path(dirname(test_output), "flagged_lean", "core_2012_lean.parquet")

    expect_true(file.exists(full_output))
    expect_true(file.exists(lean_output))

    # Read and validate the full output
    full_data <- arrow::read_parquet(full_output)

    expect_true(is.data.frame(full_data))
    expect_lte(nrow(full_data), 100000)  # Should respect n_max row limit
    expect_gt(nrow(full_data), 0)  # Should have processed some rows

    # Verify mandatory columns exist
    expect_true("YEAR" %in% names(full_data))
    expect_true("AGE" %in% names(full_data))
    expect_true("DISCWT" %in% names(full_data))
    expect_true("KEY_final" %in% names(full_data))
    expect_true("HOSPID_final" %in% names(full_data))

    # Verify HIV flag was created
    expect_true("HIV" %in% names(full_data))  # HIV flag column should be created

    # Verify HIV flag has valid values (0 or 1 for binary flags)
    expect_true(all(full_data$HIV %in% c(0, 1)))  # HIV flag should only contain 0 or 1

    # Verify at least some records were flagged (042 is ICD-9 for HIV)
    # With 100k rows from 2012, we should have at least some HIV cases
    expect_gt(sum(full_data$HIV), 0)  # Should flag at least some HIV cases

    # Read and validate lean output
    lean_data <- arrow::read_parquet(lean_output)

    expect_true(is.data.frame(lean_data))
    expect_equal(nrow(lean_data), nrow(full_data))  # Lean and full should have same number of rows

    # Lean should have fewer columns than full
    expect_lt(ncol(lean_data), ncol(full_data))  # Lean output should have fewer columns than full

    # Lean should still have key columns and flags
    expect_true("HIV" %in% names(lean_data))
    expect_true("YEAR" %in% names(lean_data))
    expect_true("KEY_final" %in% names(lean_data))
  })
})

# Print test summary
message("\n=== Test suite: test-nis_proc_flags_validation.R ===")
message("Tests cover:")
message("  - get_year_columns() auto-detection")
message("  - validate_mandatory_columns() checking")
message("  - safe_read_parquet() with validation (100K row limit)")
message("  - Directory validation")
message("  - File naming error messages")
message("  - Integration test with auto-detection")

test_that("flag_nis writes the lean file when convert_costs = FALSE", {
  fixture <- system.file("testdata/nis_synthetic.parquet", package = "HCUPkit")
  skip_if(fixture == "", "Synthetic parquet fixture not available")

  base <- file.path(tempdir(), "hcupkit_leanfix")
  unlink(base, recursive = TRUE)
  parquet_dir <- file.path(base, "parquet")
  output_dir <- file.path(base, "flagged")
  dir.create(parquet_dir, recursive = TRUE, showWarnings = FALSE)

  d <- arrow::read_parquet(fixture)
  arrow::write_parquet(d[d$YEAR == 2012, ],
                       file.path(parquet_dir, "NIS_2012_Core.parquet"))

  # Without cost conversion nothing downstream converts the bind_rows tibble
  # to a data.table, so the lean-file extraction must not depend on that
  # side effect.
  result <- suppressWarnings(suppressMessages(
    flag_nis(
      parquet_dir = parquet_dir,
      output_dir = output_dir,
      years = 2012,
      dx_codes_9 = list(HIV = c("042")),
      convert_costs = FALSE,
      icd_version = "9",
      num_cores = 1
    )
  ))

  expect_type(result, "list")
  expect_identical(result[["2012"]]$status, "ok")

  full_file <- file.path(output_dir, "core_2012_full.parquet")
  lean_file <- file.path(dirname(output_dir), "flagged_lean",
                         "core_2012_lean.parquet")

  expect_true(file.exists(full_file))
  expect_true(file.exists(lean_file))

  lean <- arrow::read_parquet(lean_file)
  expect_false(any(grepl("^DX[0-9]+$", names(lean))))
  expect_true("HIV" %in% names(lean))
})
