# =============================================================================
# Guardrail Tests
#
# Tests for NIS-specific guardrails that prevent common analytical mistakes:
#   - Startup message about discharge vs. patient interpretation
#   - State-level analysis prevention
#   - Subpopulation analysis warning
#   - Complementary cell suppression
#   - Charge vs. cost warning
#   - Uniform weight detection
# =============================================================================

test_that(".onAttach displays discharge reminder", {
  msg <- tryCatch(
    HCUPkit:::.onAttach(libname = "HCUPkit", pkgname = "HCUPkit"),
    packageStartupMessage = function(m) m$message
  )
  expect_match(msg, "hospitalization|discharge", ignore.case = TRUE)
  expect_match(msg, "not.*patient|not.*unique", ignore.case = TRUE)
})

# =============================================================================
# Task 10: State-level analysis prevention
# =============================================================================

test_that("state-level variables are rejected in by_vars", {
  expect_error(
    HCUPkit:::.check_state_level_vars(c("YEAR", "HOSPST")),
    "State-level analysis is not supported"
  )
  expect_error(
    HCUPkit:::.check_state_level_vars(c("HOSPSTCO", "REGION")),
    "State-level analysis is not supported"
  )
  expect_silent(HCUPkit:::.check_state_level_vars(c("YEAR", "REGION")))
  expect_silent(HCUPkit:::.check_state_level_vars(c("YEAR")))
})

# =============================================================================
# Task 11: Subpopulation analysis warning
# =============================================================================

test_that("warning when survey data appears pre-filtered (few strata)", {
  # Data with 20 strata (still < 50 threshold) — looks like someone pre-filtered
  prefiltered_data <- data.frame(
    NIS_STRATUM = rep(1:20, length.out = 50),
    HOSPID_final = rep(1:5, 10),
    DISCWT = runif(50, 15, 25),
    YEAR = rep(2020, 50)
  )
  expect_warning(
    create_survey_object(prefiltered_data, verbose = FALSE),
    "unique stratum value"
  )
})

# =============================================================================
# Task 12: Complementary cell suppression
# =============================================================================

test_that("complementary suppression flags second cell when one is suppressed", {
  # Create data where one cell within a condition group has n <= 10
  test_data <- data.frame(
    condition = c("PJP", "PJP", "PJP", "candida", "candida", "candida"),
    YEAR = c(2018, 2019, 2020, 2018, 2019, 2020),
    n_unweighted = c(5, 50, 100, 200, 300, 400),
    n_condition = c(25, 250, 500, 1000, 1500, 2000),
    n_condition_se = c(5, 25, 50, 100, 150, 200)
  )

  result <- check_dua_compliance(
    test_data,
    count_var = "n_unweighted",
    min_cell_size = 10,
    group_var = "condition",
    suppress = FALSE,
    verbose = FALSE
  )

  # PJP 2018 (n=5) should be flagged (primary suppression)
  expect_true(result$dua_flag[result$condition == "PJP" & result$YEAR == 2018])

  # PJP 2019 (n=50, next smallest) should also be flagged (complementary)
  expect_true(result$dua_flag[result$condition == "PJP" & result$YEAR == 2019])
  expect_true(result$dua_complementary[result$condition == "PJP" & result$YEAR == 2019])

  # Candida group (all > 10) should have no flags
  expect_false(any(result$dua_flag[result$condition == "candida"]))
})

test_that("no complementary suppression when no primary violations exist", {
  test_data <- data.frame(
    condition = c("PJP", "PJP", "PJP"),
    YEAR = c(2018, 2019, 2020),
    n_unweighted = c(50, 100, 200),
    n_condition = c(250, 500, 1000)
  )

  result <- check_dua_compliance(
    test_data,
    count_var = "n_unweighted",
    min_cell_size = 10,
    group_var = "condition",
    suppress = FALSE,
    verbose = FALSE
  )

  expect_false(any(result$dua_flag))
})

# =============================================================================
# Task 13: Charge vs. cost warning
# =============================================================================

test_that("warning when TOTCHG present without TOTCOST", {
  test_data <- data.frame(TOTCHG = c(10000, 20000), YEAR = c(2020, 2020))
  expect_warning(
    HCUPkit:::.check_charge_vs_cost(test_data),
    "TOTCHG.*charge|cost-to-charge"
  )
  test_data$TOTCOST <- c(5000, 10000)
  expect_silent(HCUPkit:::.check_charge_vs_cost(test_data))
})

# =============================================================================
# Task 14: Uniform weight detection
# =============================================================================

test_that("error when all weights are identical (suggests unweighted data)", {
  unweighted_data <- data.frame(
    NIS_STRATUM = rep(1:10, each = 10),
    HOSPID_final = rep(1:20, 5),
    DISCWT = rep(1, 100),
    YEAR = rep(2020, 100)
  )
  expect_error(
    create_survey_object(unweighted_data, verbose = FALSE),
    "identical|unweighted|constant"
  )
})

test_that("no error when weights vary (normal survey data)", {
  weighted_data <- data.frame(
    NIS_STRATUM = rep(1:60, length.out = 100),
    HOSPID_final = rep(1:20, 5),
    DISCWT = runif(100, 1, 5),
    YEAR = rep(2020, 100)
  )
  # 60 strata >= 50 threshold, so no warning expected
  expect_no_error(
    create_survey_object(weighted_data, verbose = FALSE)
  )
})
