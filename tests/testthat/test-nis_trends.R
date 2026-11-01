# test-nis_trends.R
# Tests for trend analysis functions in nis_trends.R

# =============================================================================
# TEST FIXTURES
# =============================================================================

# Create reproducible test data with survey design
create_trend_survey_design <- function() {
  set.seed(20241203)

  n_per_group <- 120  # 12 years * 10 obs per year
  n_total <- n_per_group * 4

  df <- data.frame(
    YEAR = rep(rep(2011:2022, each = 10), 4),
    region = rep(c("Northeast", "Midwest", "South", "West"), each = n_per_group),
    condition = "PJP",
    NIS_STRATUM = rep(1:4, each = n_per_group),
    HOSPID = rep(1:20, length.out = n_total),
    DISCWT = runif(n_total, 1.5, 8),
    stringsAsFactors = FALSE
  )

  # Create rates that vary by group
  df$hosp_rate <- with(df, {
    base <- ifelse(region == "Northeast", 100,
            ifelse(region == "Midwest", 150,
            ifelse(region == "South", 120, 130)))
    slope <- ifelse(region == "Northeast", 3,
             ifelse(region == "Midwest", -2,
             ifelse(region == "South", 5, 0)))
    pmax(1, base + slope * (YEAR - 2011) + rnorm(n_total, 0, 5))
  })

  df$n_condition <- with(df, {
    base <- ifelse(region == "Northeast", 1000,
            ifelse(region == "Midwest", 1500,
            ifelse(region == "South", 1200, 1300)))
    slope <- ifelse(region == "Northeast", 30,
             ifelse(region == "Midwest", -20,
             ifelse(region == "South", 50, 0)))
    pmax(1, base + slope * (YEAR - 2011) + round(rnorm(n_total, 0, 50)))
  })

  svy <- survey::svydesign(
    ids = ~HOSPID,
    strata = ~NIS_STRATUM,
    weights = ~DISCWT,
    data = df,
    nest = TRUE
  )

  svy
}

# =============================================================================
# TESTS: test_trend()
# =============================================================================

test_that("test_trend returns correct structure", {
  svy <- create_trend_survey_design()

  # Subset to one region
  svy_ne <- subset(svy, svy$variables$region == "Northeast")

  result <- test_trend(svy_ne, "hosp_rate")

  expect_s3_class(result, "data.frame")
  expect_named(result, c("estimate", "std_error", "p_value", "trend",
                          "annual_pct_change", "dispersion", "method"))
  expect_type(result$estimate, "double")
  expect_type(result$trend, "character")
  expect_equal(result$method, "svyglm")
})

test_that("test_trend detects increasing trend", {
  svy <- create_trend_survey_design()
  svy_ne <- subset(svy, svy$variables$region == "Northeast")

  result <- test_trend(svy_ne, "hosp_rate")

  expect_true(result$estimate > 0)
  expect_equal(result$trend, "Increasing")
  expect_true(result$p_value < 0.05)
})

test_that("test_trend detects decreasing trend", {
  svy <- create_trend_survey_design()
  svy_mw <- subset(svy, svy$variables$region == "Midwest")

  result <- test_trend(svy_mw, "hosp_rate")

  expect_true(result$estimate < 0)
  expect_equal(result$trend, "Decreasing")
  expect_true(result$p_value < 0.05)
})

test_that("test_trend requires survey_design", {
  expect_error(
    test_trend(NULL, "hosp_rate"),
    "survey design"
  )
})

test_that("test_trend handles insufficient data", {
  # Create tiny survey with <4 years
  df <- data.frame(
    YEAR = rep(2020:2022, each = 5),
    hosp_rate = runif(15, 50, 150),
    NIS_STRATUM = rep(1:3, each = 5),
    HOSPID = rep(1:5, 3),
    DISCWT = rep(3, 15)
  )
  svy <- survey::svydesign(ids = ~HOSPID, strata = ~NIS_STRATUM,
                            weights = ~DISCWT, data = df, nest = TRUE)

  result <- test_trend(svy, "hosp_rate", min_years = 4)

  expect_true(is.na(result$estimate))
  expect_equal(result$trend, "Insufficient data")
})

test_that("test_trend handles missing outcome column", {
  svy <- create_trend_survey_design()

  expect_error(
    test_trend(svy, "nonexistent_column"),
    "not found in survey design"
  )
})

test_that("test_trend calculates annual_pct_change correctly", {
  svy <- create_trend_survey_design()
  svy_ne <- subset(svy, svy$variables$region == "Northeast")

  result <- test_trend(svy_ne, "hosp_rate")

  expected_pct <- (exp(result$estimate) - 1) * 100
  expect_equal(result$annual_pct_change, expected_pct)
})

test_that("test_trend reports dispersion parameter", {
  svy <- create_trend_survey_design()
  svy_ne <- subset(svy, svy$variables$region == "Northeast")

  result <- test_trend(svy_ne, "hosp_rate")

  expect_true(!is.na(result$dispersion))
  expect_true(result$dispersion > 0)
})

# =============================================================================
# TESTS: format_pval()
# =============================================================================

test_that("format_pval formats values correctly", {
  expect_equal(format_pval(0.0001), "<0.001")
  expect_equal(format_pval(0.045), "0.045")
  expect_equal(format_pval(0.5), "0.500")
  expect_equal(format_pval(NA), "")
})

test_that("format_pval handles vector input", {
  result <- format_pval(c(0.0001, 0.03, 0.5, NA))

  expect_length(result, 4)
  expect_equal(result[1], "<0.001")
  expect_equal(result[4], "")
})

test_that("format_pval respects custom threshold", {
  expect_equal(format_pval(0.005, threshold = 0.01), "<0.01")
  expect_equal(format_pval(0.015, threshold = 0.01), "0.015")
})

# =============================================================================
# TESTS: format_rate_ci()
# =============================================================================

test_that("format_rate_ci produces correct format", {
  result <- format_rate_ci(1286.2, 1168.5, 1403.9)

  expect_type(result, "character")
  expect_match(result, "1,286\\.2")
  expect_match(result, "\\(.*-.*\\)")
})

test_that("format_rate_ci handles NA values", {
  expect_equal(format_rate_ci(NA, 100, 200), "")
})

test_that("format_rate_ci respects digits parameter", {
  result <- format_rate_ci(100.123, 90.456, 110.789, digits = 2)

  expect_match(result, "100\\.12")
})

# =============================================================================
# TESTS: format_count_ci()
# =============================================================================

test_that("format_count_ci produces correct format", {
  result <- format_count_ci(15000, 1200)

  expect_type(result, "character")
  expect_match(result, "15,000")
  expect_match(result, "\\(.*-.*\\)")
})

test_that("format_count_ci forces non-negative lower bound", {
  result <- format_count_ci(100, 200)

  expect_match(result, "\\(0-")
})

# =============================================================================
# TESTS: compare_trends()
# =============================================================================

test_that("compare_trends returns correct structure", {
  svy <- create_trend_survey_design()

  result <- compare_trends(
    survey_design = svy,
    outcome_var = "hosp_rate",
    group_var = "region",
    group1 = "South",
    group2 = "Northeast"
  )

  expect_s3_class(result, "data.frame")
  expect_named(result, c(
    "group1", "group2",
    "group1_estimate", "group2_estimate",
    "group1_annual_pct", "group2_annual_pct",
    "interaction_estimate", "interaction_se", "interaction_p",
    "conclusion", "method"
  ))
  expect_equal(result$method, "svyglm")
})

test_that("compare_trends requires survey design", {
  expect_error(
    compare_trends(NULL, "hosp_rate", group_var = "region",
                   group1 = "A", group2 = "B"),
    "survey design"
  )
})

# =============================================================================
# TESTS: plot_trend()
# =============================================================================

test_that("plot_trend returns ggplot object", {
  skip_if_not_installed("ggplot2")

  test_data <- data.table::data.table(
    YEAR = 2011:2022,
    hosp_rate = 100 + 0:11 * 3,
    hosp_rate_ci_lower = 90 + 0:11 * 3,
    hosp_rate_ci_upper = 110 + 0:11 * 3
  )

  result <- plot_trend(test_data)

  expect_s3_class(result, "ggplot")
})

test_that("plot_trend handles color_by parameter", {
  skip_if_not_installed("ggplot2")

  test_data <- data.table::data.table(
    YEAR = rep(2011:2022, 4),
    region = rep(c("NE", "MW", "S", "W"), each = 12),
    hosp_rate = runif(48, 50, 200),
    hosp_rate_ci_lower = runif(48, 40, 100),
    hosp_rate_ci_upper = runif(48, 150, 250)
  )

  result <- plot_trend(test_data, color_by = "region")

  expect_s3_class(result, "ggplot")
  expect_true("colour" %in% names(result$mapping) ||
              "color" %in% names(result$mapping))
})

test_that("plot_trend works without CI", {
  skip_if_not_installed("ggplot2")

  test_data <- data.table::data.table(
    YEAR = 2011:2022,
    hosp_rate = 100 + 0:11 * 3
  )

  result <- plot_trend(test_data, show_ci = FALSE)

  expect_s3_class(result, "ggplot")
})

test_that("plot_trend validates required columns", {
  skip_if_not_installed("ggplot2")

  bad_data <- data.table::data.table(
    YEAR = 2011:2022,
    wrong_col = 1:12
  )

  expect_error(
    plot_trend(bad_data),
    "Required columns not found"
  )
})
