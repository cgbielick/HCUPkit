# =============================================================================
# Test Suite for Rate Calculation Functions
#
# Tests calculate_rate() and related rate calculation functionality.
# Includes both unit tests with known mathematical outputs and
# integration tests with the synthetic fixture.
#
# Key test areas:
#   - Core rate formula validation
#   - Confidence interval calculation
#   - Edge case handling (zero/NA denominators)
#   - Integration with survey summaries
#
# =============================================================================

library(testthat)
library(data.table)

# =============================================================================
# Unit Tests: calculate_rate() with Known Values
# =============================================================================

test_that("calculate_rate computes correct rate", {
  # Known values:
  # numerator = 100, denominator = 50000, multiplier = 100000
  # rate = (100 / 50000) * 100000 = 200 per 100k

  result <- calculate_rate(
    numerator = 100,
    numerator_se = 10,
    denominator = 50000,
    multiplier = 100000
  )

  expect_equal(result$rate, 200)
})

test_that("calculate_rate computes correct confidence interval", {
  # numerator = 100, se = 10, denominator = 50000, multiplier = 100000
  # rate = 200
  # se_rate = (10 / 50000) * 100000 = 20
  # 95% CI: 200 +/- 1.96 * 20 = 200 +/- 39.2
  # CI = (160.8, 239.2)

  result <- calculate_rate(
    numerator = 100,
    numerator_se = 10,
    denominator = 50000,
    multiplier = 100000,
    ci_level = 0.95
  )

  expect_equal(result$ci_lower, 160.8, tolerance = 0.1)
  expect_equal(result$ci_upper, 239.2, tolerance = 0.1)
})

test_that("calculate_rate forces non-negative lower CI", {
  # With high SE relative to rate, lower CI should be floored at 0
  # numerator = 10, se = 100, denominator = 50000, multiplier = 100000
  # rate = 20
  # se_rate = 200
  # naive CI_lower = 20 - 1.96 * 200 = -372 (negative!)
  # Should be forced to 0

  result <- calculate_rate(
    numerator = 10,
    numerator_se = 100,
    denominator = 50000,
    multiplier = 100000
  )

  expect_equal(result$ci_lower, 0)
  expect_true(result$ci_upper > result$rate)
})

test_that("calculate_rate returns NA for zero denominator", {
  result <- calculate_rate(
    numerator = 100,
    numerator_se = 10,
    denominator = 0,
    multiplier = 100000
  )

  expect_true(is.na(result$rate))
  expect_true(is.na(result$ci_lower))
  expect_true(is.na(result$ci_upper))
})

test_that("calculate_rate returns NA for NA denominator", {
  result <- calculate_rate(
    numerator = 100,
    numerator_se = 10,
    denominator = NA,
    multiplier = 100000
  )

  expect_true(is.na(result$rate))
  expect_true(is.na(result$ci_lower))
  expect_true(is.na(result$ci_upper))
})

test_that("calculate_rate returns NA for NA numerator", {
  result <- calculate_rate(
    numerator = NA,
    numerator_se = 10,
    denominator = 50000,
    multiplier = 100000
  )

  expect_true(is.na(result$rate))
})

test_that("calculate_rate returns NA for NA numerator_se", {
  result <- calculate_rate(
    numerator = 100,
    numerator_se = NA,
    denominator = 50000,
    multiplier = 100000
  )

  expect_true(is.na(result$rate))
})

test_that("calculate_rate respects custom multiplier", {
  # Rate per 1,000 instead of per 100,000
  result <- calculate_rate(
    numerator = 100,
    numerator_se = 10,
    denominator = 50000,
    multiplier = 1000
  )

  # rate = (100 / 50000) * 1000 = 2 per 1k
  expect_equal(result$rate, 2)
})

test_that("calculate_rate respects custom CI level", {
  # 99% CI uses z = 2.576 instead of 1.96
  result_95 <- calculate_rate(100, 10, 50000, ci_level = 0.95)
  result_99 <- calculate_rate(100, 10, 50000, ci_level = 0.99)

  # 99% CI should be wider
  ci_width_95 <- result_95$ci_upper - result_95$ci_lower
  ci_width_99 <- result_99$ci_upper - result_99$ci_lower

  expect_true(ci_width_99 > ci_width_95)
})

test_that("calculate_rate handles very small numerators", {
  result <- calculate_rate(
    numerator = 1,
    numerator_se = 0.5,
    denominator = 100000,
    multiplier = 100000
  )

  # rate = (1 / 100000) * 100000 = 1 per 100k
  expect_equal(result$rate, 1)
  expect_true(result$ci_lower >= 0)  # Should not be negative
})

test_that("calculate_rate handles zero numerator", {
  result <- calculate_rate(
    numerator = 0,
    numerator_se = 0,
    denominator = 50000,
    multiplier = 100000
  )

  expect_equal(result$rate, 0)
  expect_equal(result$ci_lower, 0)
  expect_equal(result$ci_upper, 0)
})

# =============================================================================
# Unit Tests: Rate Formula Edge Cases
# =============================================================================

test_that("rate calculation is mathematically consistent", {
  # Test multiple combinations

  test_cases <- data.frame(
    num = c(50, 100, 200, 500, 1000),
    se = c(5, 10, 20, 50, 100),
    denom = c(10000, 20000, 40000, 100000, 200000),
    stringsAsFactors = FALSE
  )

  for (i in seq_len(nrow(test_cases))) {
    result <- calculate_rate(
      test_cases$num[i],
      test_cases$se[i],
      test_cases$denom[i],
      multiplier = 100000
    )

    # Verify rate formula
    expected_rate <- (test_cases$num[i] / test_cases$denom[i]) * 100000
    expect_equal(result$rate, expected_rate,
                 info = paste("Case", i))

    # Verify CI bounds make sense
    expect_true(result$ci_lower <= result$rate,
                info = paste("Case", i, "CI lower"))
    expect_true(result$ci_upper >= result$rate,
                info = paste("Case", i, "CI upper"))
  }
})

# =============================================================================
# Integration Tests: Rate Calculations with Survey Data
# =============================================================================

test_that("rate calculation integrates with survey summaries",
{
  skip_if_no_fixture()

  survey_obj <- create_test_survey()
  expected <- load_expected_values()

  # Calculate a survey-weighted total for HIV
  hiv_summary <- survey_obj %>%
    srvyr::summarise(
      n_hiv = srvyr::survey_total(HIV, vartype = "se")
    )

  # Use a hypothetical denominator for testing
  test_denominator <- 10000

  # Calculate rate
  rate_result <- calculate_rate(
    numerator = hiv_summary$n_hiv,
    numerator_se = hiv_summary$n_hiv_se,
    denominator = test_denominator,
    multiplier = 100000
  )

  # Rate should be positive and finite
  expect_true(rate_result$rate > 0)
  expect_true(is.finite(rate_result$rate))
  expect_true(rate_result$ci_lower >= 0)
  expect_true(rate_result$ci_upper > rate_result$ci_lower)
})

test_that("rate calculation by year produces consistent results", {
  skip_if_no_fixture()

  survey_obj <- create_test_survey()

  # Calculate HIV counts by year with SE
  year_summary <- survey_obj %>%
    srvyr::group_by(YEAR) %>%
    srvyr::summarise(
      n_hiv = srvyr::survey_total(HIV, vartype = "se")
    ) %>%
    as.data.frame()

  # Use same denominator for each year (for testing)
  year_summary$denominator <- 10000

  # Calculate rates
  year_summary$rate <- mapply(
    function(n, se, d) calculate_rate(n, se, d)$rate,
    year_summary$n_hiv,
    year_summary$n_hiv_se,
    year_summary$denominator
  )

  # All rates should be positive
  expect_true(all(year_summary$rate > 0))

  # Rates should vary by year (we have different HIV counts)
  expect_true(length(unique(round(year_summary$rate, 2))) > 1)
})

# =============================================================================
# Tests for calculate_annual_rates() Function
# =============================================================================

test_that("calculate_annual_rates merges numerator and denominator correctly", {
  skip_if_no_fixture()
  skip_if_no_denominators()

  # Create mock numerator data
  numerator_data <- data.table(
    YEAR = c(2018, 2019, 2020),
    n_condition = c(100, 150, 200),
    n_condition_se = c(10, 15, 20)
  )

  # Create mock denominator data
  denominator_data <- data.table(
    year = c(2018, 2019, 2020),
    pwh_population = c(50000, 55000, 60000)
  )

  result <- calculate_annual_rates(
    numerator_data = numerator_data,
    denominator_data = denominator_data,
    strata_vars = "YEAR",
    numerator_var = "n_condition",
    se_var = "n_condition_se",
    denom_var = "pwh_population",
    calculate_mortality = FALSE
  )

  # Should have same number of rows as numerator data
  expect_equal(nrow(result), 3)

  # Should have rate columns
  expect_true("hosp_rate" %in% names(result))
  expect_true("hosp_rate_ci_lower" %in% names(result))
  expect_true("hosp_rate_ci_upper" %in% names(result))

  # Verify first year rate
  # rate = (100 / 50000) * 100000 = 200
  rate_2018 <- result$hosp_rate[result$YEAR == 2018]
  # Handle both list and vector returns (data.table quirk)
  if (is.list(rate_2018)) rate_2018 <- unlist(rate_2018)
  expect_equal(rate_2018, 200, tolerance = 0.1)
})

test_that("calculate_annual_rates handles missing denominator values", {
  # Numerator has year that's not in denominator
  numerator_data <- data.table(
    YEAR = c(2018, 2019, 2020, 2021),  # 2021 not in denominator
    n_condition = c(100, 150, 200, 250),
    n_condition_se = c(10, 15, 20, 25)
  )

  denominator_data <- data.table(
    year = c(2018, 2019, 2020),  # No 2021
    pwh_population = c(50000, 55000, 60000)
  )

  result <- suppressWarnings(
    calculate_annual_rates(
      numerator_data = numerator_data,
      denominator_data = denominator_data,
      strata_vars = "YEAR",
      calculate_mortality = FALSE
    )
  )

  # 2021 should have NA rate (no denominator)
  rate_2021 <- result$hosp_rate[result$YEAR == 2021]

  # Either the row is excluded or rate is NA
  expect_true(length(rate_2021) == 0 || is.na(rate_2021))
})

# =============================================================================
# Tests for Rate Output Structure
# =============================================================================

test_that("calculate_rate returns correctly named list", {
  result <- calculate_rate(100, 10, 50000)

  expect_type(result, "list")
  expect_named(result, c("rate", "ci_lower", "ci_upper"))
})

test_that("calculate_rate returns correct types", {
  result <- calculate_rate(100, 10, 50000)

  expect_type(result$rate, "double")
  expect_type(result$ci_lower, "double")
  expect_type(result$ci_upper, "double")
})

# =============================================================================
# Precision and Numerical Stability Tests
# =============================================================================

test_that("rate calculation handles very large numbers", {
  # Large numerator and denominator (national scale)
  result <- calculate_rate(
    numerator = 5000000,  # 5 million
    numerator_se = 50000,
    denominator = 330000000,  # US population
    multiplier = 100000
  )

  # rate = (5M / 330M) * 100k = 1515.15 per 100k
  expect_equal(result$rate, 1515.15, tolerance = 1)
  expect_true(is.finite(result$rate))
  expect_true(is.finite(result$ci_upper))
})

test_that("rate calculation handles very small numbers", {
  # Rare event
  result <- calculate_rate(
    numerator = 0.5,  # Sub-integer (from survey weighting)
    numerator_se = 0.25,
    denominator = 100000,
    multiplier = 100000
  )

  expect_equal(result$rate, 0.5)
  expect_true(is.finite(result$rate))
})

# =============================================================================
# Tests for interpolate_quarterly_denominators() Function
# =============================================================================

test_that("interpolate_quarterly_denominators returns correct structure", {
  skip_if_no_denominators()

  # Create mock annual denominator data
  annual_data <- data.table(
    year = 2018:2022,
    pwh_population = c(100000, 105000, 110000, 115000, 120000)
  )

  result <- suppressMessages(
    interpolate_quarterly_denominators(
      annual_data = annual_data,
      year_col = "year",
      value_col = "pwh_population",
      method = "spline"
    )
  )

  # Should return data.table with expected columns
  expect_true(inherits(result, "data.table"))
  expect_true("year" %in% names(result))
  expect_true("quarter" %in% names(result))
  expect_true("quarterly_value" %in% names(result))
})

test_that("interpolate_quarterly_denominators creates 4 quarters per year", {
  skip_if_no_denominators()

  annual_data <- data.table(
    year = 2018:2022,
    pwh_population = c(100000, 105000, 110000, 115000, 120000)
  )

  result <- suppressMessages(
    interpolate_quarterly_denominators(
      annual_data = annual_data,
      year_col = "year",
      value_col = "pwh_population"
    )
  )

  # Should have 4 quarters × 5 years = 20 rows
  expect_equal(nrow(result), 20)

  # Each year should have exactly 4 quarters
  quarters_per_year <- result[, .N, by = year]
  expect_true(all(quarters_per_year$N == 4))
})

test_that("interpolate_quarterly_denominators quarters are 1-4", {
  skip_if_no_denominators()

  annual_data <- data.table(
    year = 2018:2022,
    pwh_population = c(100000, 105000, 110000, 115000, 120000)
  )

  result <- suppressMessages(
    interpolate_quarterly_denominators(annual_data)
  )

  expect_true(all(result$quarter %in% 1:4))
})

test_that("interpolate_quarterly_denominators spline produces reasonable values", {
  skip_if_no_denominators()

  annual_data <- data.table(
    year = 2018:2022,
    pwh_population = c(100000, 105000, 110000, 115000, 120000)
  )

  result <- suppressMessages(
    interpolate_quarterly_denominators(
      annual_data = annual_data,
      method = "spline"
    )
  )

  # Interpolated values should be within reasonable range of input data
  expect_true(all(result$quarterly_value >= 90000))  # Allow some extrapolation

  expect_true(all(result$quarterly_value <= 130000))

  # Values should be monotonically increasing (since annual data is increasing)
  result_sorted <- result[order(year, quarter)]
  diffs <- diff(result_sorted$quarterly_value)
  # Allow for small variations in spline
  expect_true(sum(diffs < -1000) == 0)  # No major decreases
})

test_that("interpolate_quarterly_denominators linear produces reasonable values", {
  skip_if_no_denominators()

  annual_data <- data.table(
    year = 2018:2022,
    pwh_population = c(100000, 105000, 110000, 115000, 120000)
  )

  result <- suppressMessages(
    interpolate_quarterly_denominators(
      annual_data = annual_data,
      method = "linear"
    )
  )

  # Linear interpolation should be between annual values
  expect_true(all(result$quarterly_value >= 100000))
  expect_true(all(result$quarterly_value <= 120000))
})

test_that("interpolate_quarterly_denominators errors on invalid method", {
  annual_data <- data.table(
    year = 2018:2022,
    pwh_population = c(100000, 105000, 110000, 115000, 120000)
  )

  expect_error(
    interpolate_quarterly_denominators(annual_data, method = "invalid"),
    "must be 'spline' or 'linear'"
  )
})

test_that("interpolate_quarterly_denominators errors on missing column", {
  annual_data <- data.table(
    year = 2018:2022,
    pwh_population = c(100000, 105000, 110000, 115000, 120000)
  )

  expect_error(
    interpolate_quarterly_denominators(annual_data, value_col = "nonexistent"),
    "not found"
  )
})

test_that("interpolate_quarterly_denominators handles NA values", {
  annual_data <- data.table(
    year = c(2018, 2019, NA, 2021, 2022),
    pwh_population = c(100000, 105000, 110000, NA, 120000)
  )

  # Should handle NAs gracefully (filter them out)
  result <- suppressMessages(
    interpolate_quarterly_denominators(annual_data)
  )

  # Should not have NAs in result
  expect_true(all(!is.na(result$quarterly_value)))
})

# =============================================================================
# Tests for calculate_quarterly_rates() Function
# =============================================================================

test_that("calculate_quarterly_rates returns correct structure", {
  skip_if_no_denominators()

  # Create mock quarterly summaries
  quarterly_summaries <- data.table(
    YEAR = rep(2018:2020, each = 4),
    DQTR = rep(1:4, 3),
    condition = "test",
    n_condition = c(100, 110, 105, 95, 120, 130, 125, 115, 140, 150, 145, 135),
    n_condition_se = c(10, 11, 10.5, 9.5, 12, 13, 12.5, 11.5, 14, 15, 14.5, 13.5)
  )

  # Create mock annual denominators
  annual_denom <- data.table(
    year = 2018:2020,
    pwh_population = c(100000, 110000, 120000)
  )

  result <- suppressMessages(
    calculate_quarterly_rates(
      quarterly_summaries = quarterly_summaries,
      annual_denominators = annual_denom,
      interpolation_method = "linear",
      calculate_mortality = FALSE
    )
  )

  # Check structure
  expect_true(inherits(result, "data.table"))
  expect_true("YEAR" %in% names(result))
  expect_true("DQTR" %in% names(result))
  expect_true("quarterly_pwh" %in% names(result))
  expect_true("hosp_rate" %in% names(result))
  expect_true("hosp_rate_ci_lower" %in% names(result))
  expect_true("hosp_rate_ci_upper" %in% names(result))
})

test_that("calculate_quarterly_rates computes valid rates", {
  skip_if_no_denominators()

  quarterly_summaries <- data.table(
    YEAR = rep(2018:2020, each = 4),
    DQTR = rep(1:4, 3),
    condition = "test",
    n_condition = rep(100, 12),
    n_condition_se = rep(10, 12)
  )

  annual_denom <- data.table(
    year = 2018:2020,
    pwh_population = rep(100000, 3)
  )

  result <- suppressMessages(
    calculate_quarterly_rates(
      quarterly_summaries = quarterly_summaries,
      annual_denominators = annual_denom,
      interpolation_method = "linear",
      multiplier = 100000,
      calculate_mortality = FALSE
    )
  )

  # With constant numerator and denominator, rates should be around 100 per 100k
  expect_true(all(result$hosp_rate > 50))
  expect_true(all(result$hosp_rate < 200))

  # CIs should make sense
  expect_true(all(result$hosp_rate_ci_lower <= result$hosp_rate))
  expect_true(all(result$hosp_rate_ci_upper >= result$hosp_rate))
})

test_that("calculate_quarterly_rates handles mortality columns", {
  skip_if_no_denominators()

  quarterly_summaries <- data.table(
    YEAR = rep(2018:2020, each = 4),
    DQTR = rep(1:4, 3),
    condition = "test",
    n_condition = rep(100, 12),
    n_condition_se = rep(10, 12),
    n_deaths = rep(10, 12),
    n_deaths_se = rep(3, 12)
  )

  annual_denom <- data.table(
    year = 2018:2020,
    pwh_population = rep(100000, 3)
  )

  result <- suppressMessages(
    calculate_quarterly_rates(
      quarterly_summaries = quarterly_summaries,
      annual_denominators = annual_denom,
      calculate_mortality = TRUE
    )
  )

  # Should have mortality columns
  expect_true("mortality_rate" %in% names(result))
  expect_true("mortality_rate_ci_lower" %in% names(result))
  expect_true("mortality_rate_ci_upper" %in% names(result))

  # Mortality rates should be positive
  expect_true(all(result$mortality_rate > 0))
})

test_that("calculate_quarterly_rates respects interpolation_method", {
  skip_if_no_denominators()

  quarterly_summaries <- data.table(
    YEAR = rep(2018:2022, each = 4),
    DQTR = rep(1:4, 5),
    condition = "test",
    n_condition = rep(100, 20),
    n_condition_se = rep(10, 20)
  )

  # Steeply increasing denominators
  annual_denom <- data.table(
    year = 2018:2022,
    pwh_population = c(100000, 120000, 140000, 160000, 180000)
  )

  result_spline <- suppressMessages(
    calculate_quarterly_rates(
      quarterly_summaries = quarterly_summaries,
      annual_denominators = annual_denom,
      interpolation_method = "spline",
      calculate_mortality = FALSE
    )
  )

  result_linear <- suppressMessages(
    calculate_quarterly_rates(
      quarterly_summaries = quarterly_summaries,
      annual_denominators = annual_denom,
      interpolation_method = "linear",
      calculate_mortality = FALSE
    )
  )

  # Both should produce results
  expect_equal(nrow(result_spline), nrow(result_linear))

  # Spline and linear may differ slightly (but both should be reasonable)
  expect_true(cor(result_spline$hosp_rate, result_linear$hosp_rate) > 0.9)
})

test_that("calculate_quarterly_rates handles multiple conditions", {
  skip_if_no_denominators()

  quarterly_summaries <- data.table(
    YEAR = rep(rep(2018:2020, each = 4), 2),
    DQTR = rep(rep(1:4, 3), 2),
    condition = rep(c("condition_A", "condition_B"), each = 12),
    n_condition = rep(100, 24),
    n_condition_se = rep(10, 24)
  )

  annual_denom <- data.table(
    year = 2018:2020,
    pwh_population = rep(100000, 3)
  )

  result <- suppressMessages(
    calculate_quarterly_rates(
      quarterly_summaries = quarterly_summaries,
      annual_denominators = annual_denom,
      calculate_mortality = FALSE
    )
  )

  # Should have both conditions
  expect_true("condition_A" %in% result$condition)
  expect_true("condition_B" %in% result$condition)
  expect_equal(nrow(result), 24)
})

test_that("calculate_quarterly_rates filters to available denominator years", {
  skip_if_no_denominators()

  # Quarterly data has years 2018-2022
  quarterly_summaries <- data.table(
    YEAR = rep(2018:2022, each = 4),
    DQTR = rep(1:4, 5),
    condition = "test",
    n_condition = rep(100, 20),
    n_condition_se = rep(10, 20)
  )

  # Denominators only for 2019-2021
  annual_denom <- data.table(
    year = 2019:2021,
    pwh_population = rep(100000, 3)
  )

  result <- suppressMessages(
    calculate_quarterly_rates(
      quarterly_summaries = quarterly_summaries,
      annual_denominators = annual_denom,
      calculate_mortality = FALSE
    )
  )

  # Should only have years where denominators exist
  result_years <- unique(result$YEAR)
  expect_true(all(result_years %in% 2019:2021))
})

# =============================================================================
# Summary
# =============================================================================

if (interactive()) {
  message("\n=============================================================")
  message("Rate Calculation Test Suite Complete")
  message("=============================================================")
  message("Tests cover:")
  message("  - Core rate formula verification")
  message("  - Confidence interval calculation")
  message("  - Zero/NA handling for numerators and denominators")
  message("  - Custom multiplier and CI levels")
  message("  - Integration with survey summaries")
  message("  - Year-by-year rate calculations")
  message("  - Numerator/denominator merging")
  message("  - Numerical stability with large/small values")
  message("  - Quarterly denominator interpolation (spline/linear)")
  message("  - Quarterly rate calculations")
  message("  - Multiple conditions handling")
  message("  - Mortality rate calculations")
  message("=============================================================\n")
}
