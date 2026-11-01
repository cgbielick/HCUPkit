# =============================================================================
# Test Suite for Survey Summary Functions (03 Domain)
#
# Tests calculate_survey_summaries(), check_dua_compliance(), and
# hcup_conditions() from nis_summaries.R
#
# Key test areas:
#   - Basic summary calculation with srvyr
#   - DUA compliance checking (cell suppression)
#   - Condition name helper function
#   - Error handling for invalid inputs
#
# =============================================================================

library(testthat)
library(srvyr)
library(data.table)

# =============================================================================
# hcup_conditions() Tests
# =============================================================================

test_that("hcup_conditions returns correct OI conditions", {
  oi <- hcup_conditions("oi")


  # Should include all expected conditions
  expect_true("PJP" %in% oi)
  expect_true("cryptococcosis" %in% oi)
  expect_true("toxoplasmosis" %in% oi)
  expect_true("candida_eso" %in% oi)
  expect_true("anyTB" %in% oi)
  expect_true("anyOI" %in% oi)

  # Should have 13 conditions total (12 specific + anyOI)
  expect_equal(length(oi), 13)
})

test_that("hcup_conditions returns fungal subset", {
  fungal <- hcup_conditions("oi_fungal", include_any = FALSE)

  expect_true("PJP" %in% fungal)
  expect_true("candida_lung" %in% fungal)
  expect_true("coccidioidomycosis" %in% fungal)
  expect_false("toxoplasmosis" %in% fungal)  # parasitic
  expect_false("anyTB" %in% fungal)  # bacterial
  expect_equal(length(fungal), 6)
})

test_that("hcup_conditions returns bacterial subset", {
  bacterial <- hcup_conditions("oi_bacterial", include_any = FALSE)

  expect_true("anyTB" %in% bacterial)
  expect_true("dissem_MAC" %in% bacterial)
  expect_equal(length(bacterial), 2)
})

test_that("hcup_conditions returns parasitic subset", {
  parasitic <- hcup_conditions("oi_parasitic", include_any = FALSE)

  expect_true("toxoplasmosis" %in% parasitic)
  expect_true("cryptosporidiosis" %in% parasitic)
  expect_true("isosporiasis" %in% parasitic)
  expect_equal(length(parasitic), 3)
})

test_that("hcup_conditions returns viral subset", {
  viral <- hcup_conditions("oi_viral", include_any = FALSE)

  expect_true("cytomegalovirus" %in% viral)
  expect_equal(length(viral), 1)
})

test_that("hcup_conditions include_any parameter works", {
  with_any <- hcup_conditions("oi", include_any = TRUE)
  without_any <- hcup_conditions("oi", include_any = FALSE)

  expect_true("anyOI" %in% with_any)
  expect_false("anyOI" %in% without_any)
  expect_equal(length(with_any), length(without_any) + 1)
})

test_that("hcup_conditions errors on invalid type", {
  expect_error(
    hcup_conditions("invalid_type"),
    "Unknown condition type"
  )
})

# =============================================================================
# hcup_conditions() Tests - NEURO
# =============================================================================

test_that("hcup_conditions returns correct NEURO conditions", {
  neuro <- hcup_conditions("neuro")

  expect_true("TIA" %in% neuro)
  expect_true("CVA_ischemic" %in% neuro)
  expect_true("HAND" %in% neuro)
  expect_true("neurosyphilis" %in% neuro)
  expect_true("anyNEURO" %in% neuro)

  # Should have 9 conditions total (8 specific + anyNEURO)
  expect_equal(length(neuro), 9)
})

test_that("hcup_conditions returns neuro vascular subset", {
  vascular <- hcup_conditions("neuro_vascular", include_any = FALSE)

  expect_true("TIA" %in% vascular)
  expect_true("CVA_ischemic" %in% vascular)
  expect_true("CVA_hem" %in% vascular)
  expect_equal(length(vascular), 3)
})

test_that("hcup_conditions returns neuro inflammatory subset", {
  inflammatory <- hcup_conditions("neuro_inflammatory", include_any = FALSE)

  expect_true("HAND" %in% inflammatory)
  expect_true("CIDP" %in% inflammatory)
  expect_true("mono_plex" %in% inflammatory)
  expect_true("vacuolar" %in% inflammatory)
  expect_equal(length(inflammatory), 4)
})

# =============================================================================
# hcup_conditions() Tests - HEME
# =============================================================================

test_that("hcup_conditions returns correct HEME conditions", {
  heme <- hcup_conditions("heme")

  expect_true("kaposi" %in% heme)
  expect_true("PCNSL" %in% heme)
  expect_true("DLBCL" %in% heme)
  expect_true("cervical" %in% heme)
  expect_true("anyHEME" %in% heme)

  # Should have 7 conditions total (6 specific + anyHEME)
  expect_equal(length(heme), 7)
})

test_that("hcup_conditions returns heme lymphoma subset", {
  lymphoma <- hcup_conditions("heme_lymphoma", include_any = FALSE)

  expect_true("PCNSL" %in% lymphoma)
  expect_true("DLBCL" %in% lymphoma)
  expect_true("burkitt" %in% lymphoma)
  expect_equal(length(lymphoma), 3)
})

test_that("hcup_conditions returns heme other subset", {
  other <- hcup_conditions("heme_other", include_any = FALSE)

  expect_true("kaposi" %in% other)
  expect_true("cervical" %in% other)
  expect_true("analCA" %in% other)
  expect_equal(length(other), 3)
})

# =============================================================================
# check_dua_compliance() Tests
# =============================================================================

test_that("check_dua_compliance flags small cells", {
  # Create test data with known cell sizes
  test_data <- data.table(
    YEAR = c(2018, 2018, 2019, 2019),
    condition = c("PJP", "anyTB", "PJP", "anyTB"),
    n_unweighted = c(5, 15, 10, 20),  # 5 and 10 should be flagged
    n_condition = c(100, 300, 200, 400)
  )

  result <- check_dua_compliance(
    test_data,
    count_var = "n_unweighted",
    min_cell_size = 10,
    suppress = FALSE,
    verbose = FALSE
  )

  # Should add dua_flag column
  expect_true("dua_flag" %in% names(result))

  # Cells with n <= 10 should be flagged
  expect_true(result$dua_flag[result$n_unweighted == 5])
  expect_true(result$dua_flag[result$n_unweighted == 10])
  expect_false(result$dua_flag[result$n_unweighted == 15])
  expect_false(result$dua_flag[result$n_unweighted == 20])
})

test_that("check_dua_compliance suppresses flagged values", {
  test_data <- data.table(
    n_unweighted = c(5, 15),
    n_condition = c(100, 300),
    n_condition_se = c(10, 30)
  )

  result <- check_dua_compliance(
    test_data,
    count_var = "n_unweighted",
    min_cell_size = 10,
    suppress = TRUE,
    verbose = FALSE
  )

  # Small cell values should be NA
  expect_true(is.na(result$n_condition[result$dua_flag == TRUE]))
  expect_true(is.na(result$n_condition_se[result$dua_flag == TRUE]))

  # Large cell values should be preserved
  expect_equal(result$n_condition[result$dua_flag == FALSE], 300)
})

test_that("check_dua_compliance warns on violations", {
  test_data <- data.table(
    n_unweighted = c(5, 15),
    n_condition = c(100, 300)
  )

  expect_warning(
    check_dua_compliance(test_data, verbose = TRUE),
    "HCUP DUA VIOLATION"
  )
})

test_that("check_dua_compliance passes when all cells valid", {
  test_data <- data.table(
    n_unweighted = c(50, 100, 200),
    n_condition = c(1000, 2000, 4000)
  )

  expect_message(
    check_dua_compliance(test_data, verbose = TRUE),
    "DUA compliance check passed"
  )
})

test_that("check_dua_compliance handles missing count variable", {
  test_data <- data.table(
    n_condition = c(100, 200)
  )

  expect_warning(
    check_dua_compliance(test_data, count_var = "n_unweighted", verbose = TRUE),
    "not found"
  )
})

test_that("check_dua_compliance converts data.frame to data.table", {
  test_df <- data.frame(
    n_unweighted = c(50, 100),
    n_condition = c(1000, 2000)
  )

  result <- check_dua_compliance(test_df, verbose = FALSE)

  expect_s3_class(result, "data.table")
  expect_true("dua_flag" %in% names(result))
})

# =============================================================================
# calculate_survey_summaries() Tests
# =============================================================================

test_that("calculate_survey_summaries requires srvyr object", {
  # Create a regular data.frame (not a survey object)
  fake_data <- data.frame(HIV = c(1, 0, 1), YEAR = c(2018, 2018, 2019))

  expect_error(
    calculate_survey_summaries(fake_data, "HIV", "YEAR"),
    "must be an srvyr tbl_svy object"
  )
})

test_that("calculate_survey_summaries errors on missing conditions", {
  skip_if_no_fixture()

  survey_obj <- create_test_survey()

  expect_error(
    suppressMessages(
      calculate_survey_summaries(
        survey_obj,
        conditions = c("NONEXISTENT_CONDITION"),
        by_vars = "YEAR",
        verbose = FALSE
      )
    ),
    "Conditions not found"
  )
})

test_that("calculate_survey_summaries errors on missing by_vars", {
  skip_if_no_fixture()

  survey_obj <- create_test_survey()

  expect_error(
    suppressMessages(
      calculate_survey_summaries(
        survey_obj,
        conditions = "HIV",
        by_vars = c("YEAR", "NONEXISTENT_VAR"),
        verbose = FALSE
      )
    ),
    "Stratification variables not found"
  )
})

test_that("calculate_survey_summaries returns data.table", {
  skip_if_no_fixture()

  survey_obj <- create_test_survey()

  result <- suppressMessages(suppressWarnings(
    calculate_survey_summaries(
      survey_obj,
      conditions = "HIV",
      by_vars = "YEAR",
      check_dua = FALSE,
      verbose = FALSE
    )
  ))

  expect_s3_class(result, "data.table")
})

test_that("calculate_survey_summaries returns expected columns", {
  skip_if_no_fixture()

  survey_obj <- create_test_survey()

  result <- suppressMessages(suppressWarnings(
    calculate_survey_summaries(
      survey_obj,
      conditions = "HIV",
      by_vars = "YEAR",
      death_var = "DIED",
      include_unweighted = TRUE,
      check_dua = FALSE,
      verbose = FALSE
    )
  ))

  # Should have these columns
  expect_true("YEAR" %in% names(result))
  expect_true("condition" %in% names(result))
  expect_true("n_condition" %in% names(result))
  expect_true("n_condition_se" %in% names(result))
  expect_true("n_unweighted" %in% names(result))
  expect_true("n_deaths" %in% names(result))
  expect_true("n_deaths_se" %in% names(result))
})

test_that("calculate_survey_summaries handles multiple conditions", {
  skip_if_no_fixture()

  survey_obj <- create_test_survey()

  # Get conditions that exist in the synthetic data
  available_conds <- intersect(
    c("HIV", "anyOI"),
    names(survey_obj$variables)
  )

  skip_if(length(available_conds) < 2, "Need at least 2 conditions in test data")

  result <- suppressMessages(suppressWarnings(
    calculate_survey_summaries(
      survey_obj,
      conditions = available_conds,
      by_vars = "YEAR",
      check_dua = FALSE,
      verbose = FALSE
    )
  ))

  # Should have rows for each condition
  expect_true(all(available_conds %in% result$condition))
})

test_that("calculate_survey_summaries skips death calc when death_var is NULL", {
  skip_if_no_fixture()

  survey_obj <- create_test_survey()

  result <- suppressMessages(suppressWarnings(
    calculate_survey_summaries(
      survey_obj,
      conditions = "HIV",
      by_vars = "YEAR",
      death_var = NULL,  # Skip mortality
      check_dua = FALSE,
      verbose = FALSE
    )
  ))

  # Should NOT have death columns
  expect_false("n_deaths" %in% names(result))
  expect_false("n_deaths_se" %in% names(result))
})

test_that("calculate_survey_summaries warns on missing death_var", {
  skip_if_no_fixture()

  survey_obj <- create_test_survey()

  expect_warning(
    suppressMessages(
      calculate_survey_summaries(
        survey_obj,
        conditions = "HIV",
        by_vars = "YEAR",
        death_var = "NONEXISTENT_DEATH_VAR",
        check_dua = FALSE,
        verbose = FALSE
      )
    ),
    "not found"
  )
})

test_that("calculate_survey_summaries integrates DUA checking", {
  skip_if_no_fixture()

  survey_obj <- create_test_survey()

  # This may or may not warn depending on cell sizes in synthetic data
  result <- suppressMessages(suppressWarnings(
    calculate_survey_summaries(
      survey_obj,
      conditions = "HIV",
      by_vars = "YEAR",
      check_dua = TRUE,
      suppress_small_cells = FALSE,
      verbose = FALSE
    )
  ))

  # Should have dua_flag column when check_dua = TRUE
  expect_true("dua_flag" %in% names(result))
})

test_that("calculate_survey_summaries respects include_unweighted = FALSE", {
  skip_if_no_fixture()

  survey_obj <- create_test_survey()

  result <- suppressMessages(suppressWarnings(
    calculate_survey_summaries(
      survey_obj,
      conditions = "HIV",
      by_vars = "YEAR",
      include_unweighted = FALSE,
      check_dua = FALSE,
      verbose = FALSE
    )
  ))

  # Should NOT have unweighted column
  expect_false("n_unweighted" %in% names(result))
})

# =============================================================================
# Integration: calculate_survey_summaries with hcup_conditions
# =============================================================================

test_that("calculate_survey_summaries works with hcup_conditions output",
{
  skip_if_no_fixture()

  survey_obj <- create_test_survey()

  # Get conditions that exist in synthetic data
  oi_conds <- hcup_conditions("oi")
  available_conds <- intersect(oi_conds, names(survey_obj$variables))

  skip_if(length(available_conds) == 0, "No OI conditions in test data")

  result <- suppressMessages(suppressWarnings(
    calculate_survey_summaries(
      survey_obj,
      conditions = available_conds,
      by_vars = "YEAR",
      check_dua = FALSE,
      verbose = FALSE
    )
  ))

  expect_s3_class(result, "data.table")
  expect_true(nrow(result) > 0)
})

# =============================================================================
# Edge Cases
# =============================================================================

test_that("calculate_survey_summaries handles single year", {
  skip_if_no_fixture()

  survey_obj <- create_test_survey()

  # Subset to single year (subset() preserves survey design)
  min_year <- min(survey_obj$variables$YEAR)
  single_year <- subset(survey_obj, YEAR == min_year)

  result <- suppressMessages(suppressWarnings(
    calculate_survey_summaries(
      single_year,
      conditions = "HIV",
      by_vars = "YEAR",
      check_dua = FALSE,
      verbose = FALSE
    )
  ))

  # Should still work with single stratum
  expect_s3_class(result, "data.table")
  expect_equal(nrow(result), 1)
})

test_that("check_dua_compliance handles boundary cases", {
  # Test exactly at boundary (n = 10 should be flagged)
  test_data <- data.table(
    n_unweighted = c(9, 10, 11),
    n_condition = c(100, 200, 300)
  )

  result <- check_dua_compliance(test_data, min_cell_size = 10, verbose = FALSE)

  expect_true(result$dua_flag[result$n_unweighted == 9])   # Below
  expect_true(result$dua_flag[result$n_unweighted == 10])  # At boundary (<=10)
  expect_false(result$dua_flag[result$n_unweighted == 11]) # Above
})

# =============================================================================
# Summary
# =============================================================================

if (interactive()) {
  message("\n=============================================================")
  message("Survey Summary Test Suite Complete (03 Domain)")
  message("=============================================================")
  message("Tests cover:")
  message("  - hcup_conditions() helper function")
  message("  - check_dua_compliance() cell suppression")
  message("  - calculate_survey_summaries() basic functionality")
  message("  - Error handling and edge cases")
  message("  - Integration between functions")
  message("=============================================================\n")
}
