# =============================================================================
# Test Suite for Survey Design Functions
#
# Tests create_survey_object() and related survey design functionality.
# Uses synthetic NIS fixture for CRAN-compatible testing.
#
# Key test areas:
#   - Survey object creation with correct structure
#   - Required column validation
#   - Weight validation and handling
#   - Lonely PSU option handling
#   - Year-specific variable handling (2012 redesign)
#
# =============================================================================

library(testthat)
library(srvyr)
library(survey)

# =============================================================================
# Basic Survey Object Creation
# =============================================================================

test_that("create_survey_object creates valid srvyr object", {
  skip_if_no_fixture()

  survey_obj <- create_test_survey()

  # Should be a tbl_svy object (srvyr's survey class)
  expect_s3_class(survey_obj, "tbl_svy")

  # Should also inherit from survey.design
  expect_true(inherits(survey_obj, "survey.design2") ||
              inherits(survey_obj, "survey.design"))
})

test_that("create_survey_object preserves all rows from fixture", {
  skip_if_no_fixture()

  data <- load_test_data()
  survey_obj <- create_test_survey(data)

  # Row count should match input (no invalid weights in synthetic data)
  expect_equal(nrow(survey_obj), nrow(data))
})

test_that("create_survey_object preserves expected column count", {
  skip_if_no_fixture()

  data <- load_test_data()
  survey_obj <- create_test_survey(data)

  # All original columns should be present in variables
  original_cols <- names(data)
  survey_cols <- names(survey_obj$variables)

  expect_true(all(original_cols %in% survey_cols))
})

# =============================================================================
# Required Column Validation
# =============================================================================

test_that("create_survey_object errors on missing cluster ID column", {
  skip_if_no_fixture()

  data <- load_test_data()
  data$HOSPID_final <- NULL  # Remove required column

  expect_error(
    suppressMessages(create_survey_object(data, verbose = FALSE)),
    "Missing required survey design variable"
  )
})

test_that("create_survey_object errors on missing weight column", {
  skip_if_no_fixture()

  data <- load_test_data()
  data$DISCWT <- NULL

  expect_error(
    suppressMessages(create_survey_object(data, verbose = FALSE)),
    "Missing required survey design variable"
  )
})

test_that("create_survey_object errors on missing strata column", {
  skip_if_no_fixture()

  data <- load_test_data()
  data$NIS_STRATUM <- NULL

  expect_error(
    suppressMessages(create_survey_object(data, verbose = FALSE)),
    "Missing required survey design variable"
  )
})

test_that("create_survey_object accepts custom column names", {
  skip_if_no_fixture()

  data <- load_test_data()
  # Rename columns
  names(data)[names(data) == "HOSPID_final"] <- "my_cluster"
  names(data)[names(data) == "DISCWT"] <- "my_weight"
  names(data)[names(data) == "NIS_STRATUM"] <- "my_strata"

  # Should work with custom names
  survey_obj <- suppressMessages(
    create_survey_object(
      data,
      id_var = "my_cluster",
      weight_var = "my_weight",
      strata_var = "my_strata",
      verbose = FALSE
    )
  )

  expect_s3_class(survey_obj, "tbl_svy")
})

# =============================================================================
# Weight Validation
# =============================================================================

test_that("create_survey_object removes zero weights", {
  skip_if_no_fixture()

  data <- load_test_data()
  n_original <- nrow(data)

  # Inject some zero weights
  data$DISCWT[1:5] <- 0

  survey_obj <- suppressMessages(
    create_survey_object(data, validate_weights = TRUE, verbose = FALSE)
  )

  # Should have 5 fewer rows

  expect_equal(nrow(survey_obj), n_original - 5)
})

test_that("create_survey_object removes NA weights", {
  skip_if_no_fixture()

  data <- load_test_data()
  n_original <- nrow(data)

  # Inject some NA weights
  data$DISCWT[1:3] <- NA

  survey_obj <- suppressMessages(suppressWarnings(
    create_survey_object(data, validate_weights = TRUE, verbose = FALSE)
  ))

  expect_equal(nrow(survey_obj), n_original - 3)
})

test_that("create_survey_object removes negative weights", {
  skip_if_no_fixture()

  data <- load_test_data()
  n_original <- nrow(data)

  # Inject negative weights
  data$DISCWT[1:2] <- -1

  survey_obj <- suppressMessages(suppressWarnings(
    create_survey_object(data, validate_weights = TRUE, verbose = FALSE)
  ))

  expect_equal(nrow(survey_obj), n_original - 2)
})

test_that("create_survey_object warns about invalid weights", {
  skip_if_no_fixture()

  data <- load_test_data()
  data$DISCWT[1:5] <- 0

  expect_message(
    create_survey_object(data, validate_weights = TRUE, verbose = TRUE),
    "Removing.*observations with"
  )
})

test_that("create_survey_object skips validation when disabled", {
  skip_if_no_fixture()

  data <- load_test_data()
  data$DISCWT[1:3] <- 0  # These would normally be removed

  # With validation off, zeros stay (survey package will error later, but that's expected)
  # This tests that our validation can be bypassed
  expect_error(
    suppressMessages(
      create_survey_object(data, validate_weights = FALSE, verbose = FALSE)
    ),
    NA  # Expect NO error from our code (survey might error, that's ok)
  )
})

# =============================================================================
# Lonely PSU Handling
# =============================================================================

test_that("create_survey_object sets lonely.psu option to adjust", {
  skip_if_no_fixture()

  # Reset option
  old_opt <- getOption("survey.lonely.psu")
  on.exit(options(survey.lonely.psu = old_opt))

  suppressMessages(
    create_survey_object(
      load_test_data(),
      lonely_psu = "adjust",
      verbose = FALSE
    )
  )

  expect_equal(getOption("survey.lonely.psu"), "adjust")
})

test_that("create_survey_object sets lonely.psu option to certainty", {
  skip_if_no_fixture()

  old_opt <- getOption("survey.lonely.psu")
  on.exit(options(survey.lonely.psu = old_opt))

  suppressMessages(
    create_survey_object(
      load_test_data(),
      lonely_psu = "certainty",
      verbose = FALSE
    )
  )

  expect_equal(getOption("survey.lonely.psu"), "certainty")
})

test_that("create_survey_object errors on invalid lonely_psu value", {
  skip_if_no_fixture()

  expect_error(
    suppressMessages(
      create_survey_object(
        load_test_data(),
        lonely_psu = "invalid_option",
        verbose = FALSE
      )
    ),
    "Invalid lonely_psu method"
  )
})

# =============================================================================
# Survey Calculations with Known Values
# =============================================================================

test_that("survey weighted sum matches expected value", {
  skip_if_no_fixture()

  survey_obj <- create_test_survey()
  expected <- load_expected_values()

  # Calculate weighted HIV count
  result <- survey_obj %>%
    srvyr::summarise(hiv_weighted = srvyr::survey_total(HIV, vartype = NULL))

  # Should match pre-computed expected value
  expect_equal(
    result$hiv_weighted,
    expected$hiv_weighted_total,
    tolerance = 0.01
  )
})

test_that("survey unweighted count matches expected value", {
  skip_if_no_fixture()

  survey_obj <- create_test_survey()
  expected <- load_expected_values()

  # Unweighted count - access the underlying data directly
  result_unweighted <- sum(survey_obj$variables$HIV)

  expect_equal(result_unweighted, expected$hiv_count_total)
})

test_that("survey calculations by year work correctly", {
  skip_if_no_fixture()

  survey_obj <- create_test_survey()
  expected <- load_expected_values()

  # Calculate by year
  result <- survey_obj %>%
    srvyr::group_by(YEAR) %>%
    srvyr::summarise(hiv_weighted = srvyr::survey_total(HIV, vartype = NULL)) %>%
    as.data.frame()

  # Each year should have expected weighted HIV count
  for (i in seq_len(nrow(expected$hiv_weighted_by_year))) {
    yr <- expected$hiv_weighted_by_year$YEAR[i]
    exp_val <- expected$hiv_weighted_by_year$hiv_weighted[i]
    actual <- result$hiv_weighted[result$YEAR == yr]

    expect_equal(actual, exp_val, tolerance = 0.01,
                 info = paste("Year", yr))
  }
})

# =============================================================================
# Year-Specific Variable Handling (2012 Redesign)
# =============================================================================

test_that("2011 data has KEY column (pre-redesign)", {
  skip_if_no_fixture()

  data <- get_test_year(2011)

  # 2011 should have KEY, not KEY_NIS
  expect_false(all(is.na(data$KEY)))
  expect_true(all(is.na(data$KEY_NIS)))
})

test_that("2012 data has KEY_NIS column (post-redesign)", {
  skip_if_no_fixture()

  data <- get_test_year(2012)

  # 2012 should have KEY_NIS, not KEY
  expect_false(all(is.na(data$KEY_NIS)))
  expect_true(all(is.na(data$KEY)))
})

test_that("KEY_final is populated for all years", {
  skip_if_no_fixture()

  data <- load_test_data()

  # KEY_final should never be NA (it's the standardized version)
  expect_false(any(is.na(data$KEY_final)))
})

test_that("HOSPID_final is populated for all years", {
  skip_if_no_fixture()

  data <- load_test_data()

  expect_false(any(is.na(data$HOSPID_final)))
})

# =============================================================================
# Survey Design Properties
# =============================================================================

test_that("survey object has correct number of strata", {
  skip_if_no_fixture()

  survey_obj <- create_test_survey()
  expected <- load_expected_values()

  n_strata <- length(unique(survey_obj$variables$NIS_STRATUM))
  expect_equal(n_strata, expected$n_strata)
})

test_that("survey object uses HOSPID_final as cluster ID", {
  skip_if_no_fixture()

  data <- load_test_data()
  survey_obj <- create_test_survey(data)

  # The cluster structure should reflect HOSPID_final
  n_clusters_in_data <- length(unique(data$HOSPID_final))
  n_clusters_in_survey <- length(unique(survey_obj$variables$HOSPID_final))

  expect_equal(n_clusters_in_survey, n_clusters_in_data)
})

# =============================================================================
# Edge Cases
# =============================================================================

test_that("create_survey_object handles character cluster ID", {
  skip_if_no_fixture()

  data <- load_test_data()
  # Convert to character (should be coerced back to numeric)
  data$HOSPID_final <- as.character(data$HOSPID_final)

  expect_message(
    survey_obj <- create_survey_object(data, verbose = TRUE),
    "Converting.*from character to numeric"
  )

  # Should still create valid survey
  expect_s3_class(survey_obj, "tbl_svy")
})

test_that("create_survey_object handles factor cluster ID", {
  skip_if_no_fixture()

  data <- load_test_data()
  data$HOSPID_final <- as.factor(data$HOSPID_final)

  expect_message(
    survey_obj <- create_survey_object(data, verbose = TRUE),
    "Converting.*from factor to numeric"
  )

  expect_s3_class(survey_obj, "tbl_svy")
})

test_that("create_survey_object converts strata to factor", {
  skip_if_no_fixture()

  data <- load_test_data()
  # Ensure strata is integer (not factor)
  data$NIS_STRATUM <- as.integer(data$NIS_STRATUM)

  survey_obj <- suppressMessages(
    create_survey_object(data, verbose = FALSE)
  )

  # Strata should be factor in the survey object
  expect_true(is.factor(survey_obj$variables$NIS_STRATUM))
})

# =============================================================================
# Behavioral Correctness — Weights and Design Effects
#
# These tests verify that the survey machinery actually WORKS, not just that
# it creates objects of the right shape. They catch the three most common
# NIS analytical errors:
#   1. Ignoring weights (unweighted = weighted would mean weights aren't applied)
#   2. Ignoring design effects (svyglm SE = glm SE would mean clustering is ignored)
#   3. Misspecifying strata (wrong strata = wrong variance)
# =============================================================================

test_that("weighted HIV total differs from unweighted count", {
  skip_if_no_fixture()

  data <- load_test_data()
  survey_obj <- create_test_survey(data)

  unweighted_count <- sum(data$HIV, na.rm = TRUE)
  weighted_result <- survey::svytotal(~HIV, survey_obj, na.rm = TRUE)
  weighted_total <- as.numeric(coef(weighted_result)[["HIV"]])

  # If these are equal, weights aren't being applied — the most common NIS error
  expect_false(
    abs(weighted_total - unweighted_count) < 1e-6,
    label = paste0(
      "Weighted total (", round(weighted_total, 2), ") must differ from ",
      "unweighted count (", unweighted_count, ") — ",
      "equality means weights are not applied"
    )
  )
})

test_that("survey design SE differs from naive glm SE", {
  skip_if_no_fixture()

  data <- load_test_data()
  survey_obj <- create_test_survey(data)

  # Fit survey-weighted model
  survey_fit <- survey::svyglm(
    HIV ~ YEAR, design = survey_obj, family = quasibinomial()
  )

  # Fit naive (non-survey) model on same data
  naive_fit <- glm(
    HIV ~ YEAR, data = data, family = quasibinomial()
  )

  survey_se <- sqrt(diag(vcov(survey_fit)))
  naive_se <- sqrt(diag(vcov(naive_fit)))

  # If SEs are identical, the complex survey design isn't affecting variance
  expect_false(
    all(abs(survey_se - naive_se) < 1e-10),
    label = paste0(
      "Survey SEs (", paste(round(survey_se, 6), collapse=", "), ") must differ from ",
      "naive SEs (", paste(round(naive_se, 6), collapse=", "), ") — ",
      "equality means clustering/stratification is ignored"
    )
  )
})

test_that("misspecified strata produce different variance estimates", {
  skip_if_no_fixture()

  data <- load_test_data()

  # Correct survey design
  correct_design <- create_test_survey(data)
  se_correct <- as.numeric(
    SE(survey::svytotal(~HIV, correct_design, na.rm = TRUE))
  )

  # Wrong strata — shuffle them randomly
  data_wrong <- data
  set.seed(42)
  data_wrong$NIS_STRATUM <- sample(data_wrong$NIS_STRATUM)
  wrong_design <- suppressMessages(
    create_survey_object(
      data_wrong,
      id_var = "HOSPID_final",
      weight_var = "DISCWT",
      strata_var = "NIS_STRATUM",
      nest = TRUE,
      lonely_psu = "adjust",
      validate_weights = TRUE,
      verbose = FALSE
    )
  )
  se_wrong <- as.numeric(
    SE(survey::svytotal(~HIV, wrong_design, na.rm = TRUE))
  )

  # If SEs are identical, strata specification doesn't matter — which would be a bug
  expect_false(
    abs(se_correct - se_wrong) < 1e-10,
    label = paste0(
      "Correct SE (", round(se_correct, 4), ") must differ from ",
      "misspecified SE (", round(se_wrong, 4), ") — ",
      "equality means strata don't affect variance"
    )
  )
})

# =============================================================================
# Summary
# =============================================================================

if (interactive()) {
  message("\n=============================================================")
  message("Survey Design Test Suite Complete")
  message("=============================================================")
  message("Tests cover:")
  message("  - Basic survey object creation")
  message("  - Required column validation")
  message("  - Weight validation and cleaning")
  message("  - Lonely PSU option handling")
  message("  - Known-value survey calculations")
  message("  - 2012 redesign variable handling")
  message("  - Edge cases (type coercion)")
  message("=============================================================\n")
}

test_that("load_parquet_files filters years by filename, not directory path", {
  fixture <- system.file("testdata/nis_synthetic.parquet", package = "HCUPkit")
  skip_if(fixture == "", "Synthetic parquet fixture not available")

  # Directory name deliberately contains a year-like string.
  base <- file.path(tempdir(), "nis2016data")
  unlink(base, recursive = TRUE)
  dir.create(base, recursive = TRUE, showWarnings = FALSE)

  d <- arrow::read_parquet(fixture)
  arrow::write_parquet(d[d$YEAR == 2018, ], file.path(base, "NIS_2018_Core.parquet"))
  arrow::write_parquet(d[d$YEAR == 2020, ], file.path(base, "NIS_2020_Core.parquet"))

  # Requesting 2016 must NOT match every file via the "2016" in the
  # directory path; no 2016 file exists, so this is an error.
  expect_error(
    suppressMessages(load_parquet_files(base, years = 2016, verbose = FALSE)),
    "No parquet files found for years"
  )

  # And a legitimate year request returns only that year.
  out <- suppressMessages(load_parquet_files(base, years = 2020, verbose = FALSE))
  expect_equal(unique(out$YEAR), 2020)
})
