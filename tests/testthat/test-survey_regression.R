# =============================================================================
# Tests for survey-weighted regression
# =============================================================================

# Helper: build a minimal survey design with YEAR and an outcome
make_survey <- function(years = 2015:2022, outcome_values = NULL, region = NULL) {
  n_years <- length(years)
  recs_per_year <- 25
  n <- n_years * recs_per_year

  if (is.null(outcome_values)) {
    outcome_values <- rep(seq(100, 155, length.out = n_years), each = recs_per_year)
  }

  df <- data.frame(
    YEAR    = rep(years, each = recs_per_year),
    hosp_rate = outcome_values,
    HOSPID  = rep(1:25, n_years),
    DISCWT  = runif(n, 1, 10),
    STRATUM = rep(1:5, length.out = n)
  )

  if (!is.null(region)) {
    df$region <- region
  }

  survey::svydesign(
    ids     = ~HOSPID,
    strata  = ~STRATUM,
    weights = ~DISCWT,
    data    = df,
    nest    = TRUE
  )
}

test_that("test_trend works with survey design object", {
  skip_if_not_installed("survey")
  set.seed(42)

  svy <- make_survey()
  result <- test_trend(svy, "hosp_rate")

  expect_s3_class(result, "data.frame")
  expect_true("method" %in% names(result))
  expect_equal(result$method, "svyglm")
  expect_true(!is.na(result$p_value))
  expect_true(!is.na(result$estimate))
  expect_true(!is.na(result$annual_pct_change))
})

test_that("test_trend errors when NULL survey_design provided", {
  expect_error(
    test_trend(NULL, "hosp_rate"),
    "survey design"
  )
})

test_that("test_trend errors when plain data.frame provided", {
  test_data <- data.frame(YEAR = 2015:2022, hosp_rate = 100:107)
  expect_error(
    test_trend(test_data, "hosp_rate"),
    "survey.design or tbl_svy"
  )
})

test_that("test_trend returns 'Insufficient data' for few years", {
  skip_if_not_installed("survey")
  set.seed(42)

  svy <- make_survey(years = 2020:2022)
  result <- test_trend(svy, "hosp_rate", min_years = 4)

  expect_equal(result$trend, "Insufficient data")
})

test_that("compare_trends works with survey design object", {
  skip_if_not_installed("survey")
  set.seed(42)

  n_years <- 8
  recs <- 25
  n <- n_years * recs * 2
  df <- data.frame(
    YEAR      = rep(rep(2015:2022, each = recs), 2),
    hosp_rate = c(
      rep(seq(100, 170, length.out = n_years), each = recs),  # South: increasing
      rep(seq(200, 165, length.out = n_years), each = recs)   # Northeast: decreasing
    ),
    region    = rep(c("South", "Northeast"), each = n_years * recs),
    HOSPID    = rep(1:25, length.out = n),
    DISCWT    = runif(n, 1, 10),
    STRATUM   = rep(1:5, length.out = n)
  )

  svy <- survey::svydesign(
    ids     = ~HOSPID,
    strata  = ~STRATUM,
    weights = ~DISCWT,
    data    = df,
    nest    = TRUE
  )

  result <- suppressWarnings(
    compare_trends(svy, "hosp_rate",
                   group_var = "region",
                   group1 = "South", group2 = "Northeast")
  )

  expect_s3_class(result, "data.frame")
  expect_true("method" %in% names(result))
  expect_true(!is.na(result$interaction_p))
})

test_that("compare_trends errors when NULL survey_design provided", {
  expect_error(
    compare_trends(NULL, "hosp_rate",
                   group_var = "region", group1 = "A", group2 = "B"),
    "survey design"
  )
})

test_that("fit_survey_model works", {
  skip_if_not_installed("survey")
  set.seed(42)

  svy <- make_survey()
  model <- fit_survey_model(hosp_rate ~ YEAR, design = svy)
  expect_s3_class(model, "svyglm")
})

test_that("fit_survey_model rejects non-survey objects", {
  expect_error(
    fit_survey_model(y ~ x, design = data.frame(x = 1:10, y = 1:10)),
    "survey.design or tbl_svy"
  )
})
