# test-tables.R
# Tests for table generation functions in nis_tables.R

# =============================================================================
# TEST FIXTURES
# =============================================================================

# Create a minimal survey design object for testing
create_test_survey <- function() {
  set.seed(20241203)

  n <- 200
  df <- data.frame(
    NIS_STRATUM = rep(1:4, each = 50),
    HOSPID = rep(1:10, each = 20),
    DISCWT = runif(n, 1.5, 8),
    AGE_grp = sample(c("18-34", "35-49", "50-64", "65+"), n, replace = TRUE),
    FEMALE = sample(0:1, n, replace = TRUE),
    RACE = sample(c("White", "Black", "Hispanic", "Other"), n, replace = TRUE),
    PAY1 = sample(c("Medicare", "Medicaid", "Private", "Self-pay"), n, replace = TRUE),
    REGION = sample(c("Northeast", "Midwest", "South", "West"), n, replace = TRUE),
    DIED = sample(0:1, n, replace = TRUE, prob = c(0.95, 0.05)),
    LOS = rpois(n, 5),
    anyOI = sample(0:1, n, replace = TRUE, prob = c(0.7, 0.3)),
    stringsAsFactors = FALSE
  )

  # Make categorical variables factors
  df$AGE_grp <- factor(df$AGE_grp, levels = c("18-34", "35-49", "50-64", "65+"))
  df$FEMALE <- factor(df$FEMALE, levels = 0:1, labels = c("Male", "Female"))
  df$RACE <- factor(df$RACE)
  df$PAY1 <- factor(df$PAY1)
  df$REGION <- factor(df$REGION, levels = c("Northeast", "Midwest", "South", "West"))
  df$DIED <- factor(df$DIED, levels = 0:1, labels = c("No", "Yes"))
  df$anyOI <- factor(df$anyOI, levels = 0:1, labels = c("No OI", "OI"))

  svy <- srvyr::as_survey_design(
    df,
    ids = HOSPID,
    strata = NIS_STRATUM,
    weights = DISCWT,
    nest = TRUE
  )

  svy
}

# =============================================================================
# TESTS: make_table1()
# =============================================================================

test_that("make_table1 returns gtsummary object", {
  skip_if_not_installed("gtsummary")
  skip_if_not_installed("srvyr")

  svy <- create_test_survey()

  result <- suppressWarnings(suppressMessages(
    make_table1(svy, by = "anyOI", include = c("AGE_grp", "FEMALE"),
                check_dua = FALSE, verbose = FALSE)
  ))

  expect_true(inherits(result, "gtsummary"))
})

test_that("make_table1 works without by variable", {
  skip_if_not_installed("gtsummary")
  skip_if_not_installed("srvyr")

  svy <- create_test_survey()

  result <- suppressWarnings(suppressMessages(
    make_table1(svy, include = c("AGE_grp", "FEMALE"),
                check_dua = FALSE, verbose = FALSE)
  ))

  expect_true(inherits(result, "gtsummary"))
})

test_that("make_table1 stratification produces merged table", {
  skip_if_not_installed("gtsummary")
  skip_if_not_installed("srvyr")

  svy <- create_test_survey()

  result <- suppressWarnings(suppressMessages(
    make_table1(svy, by = "anyOI", include = c("AGE_grp", "FEMALE"),
                stratify_by = "REGION", check_dua = FALSE, verbose = FALSE)
  ))

  # Stratified tables return tbl_merge
  expect_true(inherits(result, "gtsummary"))
})

test_that("make_table1 validates survey input", {
  skip_if_not_installed("gtsummary")

  expect_error(
    make_table1(data.frame(x = 1), by = "x"),
    "tbl_svy"
  )
})

test_that("make_table1 validates by variable exists", {
  skip_if_not_installed("gtsummary")
  skip_if_not_installed("srvyr")

  svy <- create_test_survey()

  expect_error(
    make_table1(svy, by = "nonexistent_var"),
    "not found"
  )
})

test_that("make_table1 DUA warning triggers on small cells", {
  skip_if_not_installed("gtsummary")
  skip_if_not_installed("srvyr")

  # Create a small dataset that will have small cells
  set.seed(123)
  df <- data.frame(
    NIS_STRATUM = c(rep(1, 10), rep(2, 10)),
    HOSPID = rep(1:4, 5),
    DISCWT = rep(3, 20),
    RARE_VAR = factor(c(rep("common", 18), rep("rare", 2))),
    GROUP = factor(c(rep("A", 10), rep("B", 10)))
  )

  svy <- srvyr::as_survey_design(df, ids = HOSPID, strata = NIS_STRATUM,
                                   weights = DISCWT, nest = TRUE)

  expect_warning(
    suppressMessages(
      make_table1(svy, by = "GROUP", include = "RARE_VAR",
                  check_dua = TRUE, verbose = TRUE)
    ),
    "DUA"
  )
})

test_that("make_table1 DUA check runs even when verbose = FALSE", {
  skip_if_not_installed("gtsummary")
  skip_if_not_installed("srvyr")

  # The DUA compliance warning is a compliance feature, not a progress
  # message: quieting verbosity must never disable it.
  set.seed(123)
  df <- data.frame(
    NIS_STRATUM = c(rep(1, 10), rep(2, 10)),
    HOSPID = rep(1:4, 5),
    DISCWT = rep(3, 20),
    RARE_VAR = factor(c(rep("common", 18), rep("rare", 2))),
    GROUP = factor(c(rep("A", 10), rep("B", 10)))
  )

  svy <- srvyr::as_survey_design(df, ids = HOSPID, strata = NIS_STRATUM,
                                   weights = DISCWT, nest = TRUE)

  expect_warning(
    suppressMessages(
      make_table1(svy, by = "GROUP", include = "RARE_VAR",
                  check_dua = TRUE, verbose = FALSE)
    ),
    "DUA"
  )
})

test_that("make_table1 uses gtsummary auto test selection (no manual overrides)", {
  skip_if_not_installed("gtsummary")
  skip_if_not_installed("srvyr")

  svy <- create_test_survey()

  # This should not error - gtsummary selects appropriate tests automatically
  result <- suppressWarnings(suppressMessages(
    make_table1(svy, by = "anyOI", include = c("AGE_grp", "FEMALE"),
                add_p = TRUE, check_dua = FALSE, verbose = FALSE)
  ))

  expect_true(inherits(result, "gtsummary"))
})

# =============================================================================
# TESTS: check_table1_dua()
# =============================================================================

test_that("check_table1_dua returns data.frame with expected columns", {
  skip_if_not_installed("srvyr")

  svy <- create_test_survey()

  result <- suppressMessages(
    check_table1_dua(svy, by = "anyOI", include = c("AGE_grp", "RACE"))
  )

  expect_s3_class(result, "data.frame")
  expect_true("variable" %in% names(result))
  expect_true("n_unweighted" %in% names(result))
  expect_true("dua_flag" %in% names(result))
})

# =============================================================================
# TESTS: make_rate_table()
# =============================================================================

make_rates_fixture <- function(mortality = TRUE) {
  df <- expand.grid(
    condition = c("HIV", "PJP"),
    YEAR = 2016:2019,
    stringsAsFactors = FALSE
  )
  df <- df[order(df$condition, df$YEAR), ]
  df$hosp_rate <- c(100, 110, 120, 130,   # HIV
                    50, 49, 48, 47)       # PJP
  df$hosp_rate_ci_lower <- df$hosp_rate - 10
  df$hosp_rate_ci_upper <- df$hosp_rate + 10
  if (mortality) {
    df$mortality_rate <- df$hosp_rate / 10
    df$mortality_rate_ci_lower <- df$mortality_rate - 1
    df$mortality_rate_ci_upper <- df$mortality_rate + 1
  }
  df
}

test_that("make_rate_table refuses to compute trend p-values itself", {
  rates <- make_rates_fixture()

  # Trend p-values must come from the survey-design path (test_trend /
  # calculate_trends), never from a non-survey glm on aggregated rates.
  expect_error(
    make_rate_table(rates, include_trend = TRUE, format = "data.frame"),
    "test_trend|trend_data"
  )
})

test_that("make_rate_table attaches design-based trend p-values via trend_data", {
  rates <- make_rates_fixture()
  trends <- data.frame(
    condition = c("HIV", "PJP"),
    p_value = c(0.0004, 0.2),
    stringsAsFactors = FALSE
  )

  out <- make_rate_table(rates, rate_type = "hospitalization",
                         trend_data = trends, format = "data.frame")

  expect_true("trend_p" %in% names(out))
  expect_equal(out$trend_p[out$condition == "HIV"], "<0.001")
  expect_equal(out$trend_p[out$condition == "PJP"], "0.200")
})

test_that("condition-only trend_data is refused for a mixed-rate-type table", {
  rates <- make_rates_fixture()
  trends <- data.frame(
    condition = c("HIV", "PJP"),
    p_value = c(0.0004, 0.2),
    stringsAsFactors = FALSE
  )

  # A 'both' table has hospitalization AND mortality rows per condition.
  # A per-condition p-value (typically a hospitalization trend) must not be
  # silently stamped onto the mortality rows.
  expect_error(
    make_rate_table(rates, rate_type = "both",
                    trend_data = trends, format = "data.frame"),
    "rate_type"
  )
})

test_that("make_rate_table does not add a trend column by default", {
  rates <- make_rates_fixture()

  out <- make_rate_table(rates, format = "data.frame")

  expect_false("trend_p" %in% names(out))
})

test_that("make_rate_table rate_type = 'mortality' returns mortality rates", {
  rates <- make_rates_fixture()

  out <- make_rate_table(rates, rate_type = "mortality", format = "data.frame")

  # HIV 2016 mortality: 10 (9-11)
  hiv_2016 <- out[out$condition == "HIV", "2016"]
  expect_match(hiv_2016, "^10\\.0")
  expect_match(hiv_2016, "9\\.0-11\\.0")
})

test_that("make_rate_table rate_type = 'both' returns both rate types", {
  rates <- make_rates_fixture()

  out <- make_rate_table(rates, rate_type = "both", format = "data.frame")

  expect_true("rate_type" %in% names(out))
  expect_setequal(unique(out$rate_type), c("Hospitalization", "Mortality"))
  expect_equal(nrow(out), 4)  # 2 conditions x 2 rate types
})

test_that("make_rate_table 'both' without mortality columns falls back to hospitalization", {
  rates <- make_rates_fixture(mortality = FALSE)

  expect_message(
    out <- make_rate_table(rates, rate_type = "both", format = "data.frame"),
    "[Mm]ortality"
  )
  expect_false("rate_type" %in% names(out))
  expect_equal(nrow(out), 2)
})
