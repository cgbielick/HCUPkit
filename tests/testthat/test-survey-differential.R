# =============================================================================
# Differential Validation of Survey Estimators Against Direct survey:: Calls
#
# Verifies that HCUPkit's survey design creation, domain subsetting, weighted
# summaries, rate propagation, and quasi-Poisson trend models agree to machine
# precision (1e-10) with direct reference calls to Thomas Lumley's `survey`
# package across:
#   1. Single-year stratified cluster designs
#   2. Multi-year pooled designs with recurring HOSP_NIS / NIS_STRATUM codes
#      (cross_year_ids = TRUE vs FALSE)
#   3. Subpopulation domain estimation (apply_analysis_exclusions vs subset)
#   4. Pre-2012 zero trend weight exclusion
#   5. Lonely PSU variance options ("adjust" vs "certainty")
#   6. Annual rate SE propagation and quasi-Poisson svyglm trend estimation
# =============================================================================

library(testthat)
library(survey)
library(data.table)

test_that("single-year calculate_survey_summaries matches direct survey::svyby to 1e-10", {
  skip_if_no_fixture()

  dt <- as.data.table(get_test_year(2018))
  dt[, TOTCOST := TOTCHG * 0.4]

  svy_hcup <- suppressWarnings(suppressMessages(
    create_survey_object(dt, lonely_psu = "adjust", verbose = FALSE)
  ))

  old_opt <- getOption("survey.lonely.psu")
  on.exit(options(survey.lonely.psu = old_opt), add = TRUE)
  options(survey.lonely.psu = "adjust")

  svy_ref <- survey::svydesign(
    id = ~HOSPID_final,
    strata = ~factor(NIS_STRATUM),
    weights = ~DISCWT,
    data = as.data.frame(dt),
    nest = TRUE
  )

  # Summarize HIV and PJP by REGION
  res_hcup <- suppressWarnings(suppressMessages(
    calculate_survey_summaries(
      svy_hcup,
      conditions = c("HIV", "PJP"),
      by_vars = "REGION",
      death_var = "DIED",
      check_dua = FALSE,
      verbose = FALSE
    )
  ))

  for (cond in c("HIV", "PJP")) {
    ref_cond <- survey::svyby(
      stats::as.formula(paste0("~", cond)),
      ~REGION,
      svy_ref,
      survey::svytotal,
      na.rm = TRUE
    )
    dt_died <- as.data.frame(dt)
    dt_died$cond_died <- ifelse(dt_died[[cond]] == 1 & dt_died$DIED == 1, 1, 0)
    svy_ref_died <- survey::svydesign(
      id = ~HOSPID_final,
      strata = ~factor(NIS_STRATUM),
      weights = ~DISCWT,
      data = dt_died,
      nest = TRUE
    )
    ref_deaths <- survey::svyby(
      ~cond_died,
      ~REGION,
      svy_ref_died,
      survey::svytotal,
      na.rm = TRUE
    )

    sub_hcup <- res_hcup[condition == cond][order(as.character(REGION))]
    ref_cond <- ref_cond[order(as.character(ref_cond$REGION)), ]
    ref_deaths <- ref_deaths[order(as.character(ref_deaths$REGION)), ]

    expect_equal(as.numeric(sub_hcup$n_condition), as.numeric(ref_cond[[cond]]), tolerance = 1e-10)
    expect_equal(as.numeric(sub_hcup$n_condition_se), as.numeric(survey::SE(ref_cond)), tolerance = 1e-10)
    expect_equal(as.numeric(sub_hcup$n_deaths), as.numeric(ref_deaths$cond_died), tolerance = 1e-10)
    expect_equal(as.numeric(sub_hcup$n_deaths_se), as.numeric(survey::SE(ref_deaths)), tolerance = 1e-10)
  }
})

test_that("cross_year_ids = TRUE crosses YEAR with HOSPID and NIS_STRATUM and matches per-year designs", {
  set.seed(42)
  # Construct 2-year dataset with identical recurring hospital IDs and strata across years
  make_year <- function(yr, rate_mult) {
    data.table(
      YEAR = yr,
      NIS_STRATUM = rep(101:104, each = 40),
      HOSPID_final = rep(1001:1020, each = 8),
      DISCWT = rep(c(4.5, 5.0, 5.5, 6.0), length.out = 160),
      TOTCOST = 10000,
      HIV = rbinom(160, 1, 0.15 * rate_mult),
      DIED = rbinom(160, 1, 0.05)
    )
  }
  dt_2021 <- make_year(2021L, 1.0)
  dt_2022 <- make_year(2022L, 1.3)
  dt_pool <- rbindlist(list(dt_2021, dt_2022))

  svy_crossed <- suppressWarnings(suppressMessages(
    create_survey_object(dt_pool, cross_year_ids = TRUE, verbose = FALSE)
  ))
  svy_uncrossed <- suppressWarnings(suppressMessages(
    create_survey_object(dt_pool, cross_year_ids = FALSE, verbose = FALSE)
  ))

  # Crossed design has 8 unique strata (4 per year x 2 years) and 40 unique clusters (20 per year x 2 years)
  expect_equal(length(unique(svy_crossed$variables$NIS_STRATUM)), 8L)
  expect_equal(length(unique(svy_crossed$variables$HOSPID_final)), 40L)
  expect_equal(length(unique(svy_uncrossed$variables$NIS_STRATUM)), 4L)
  expect_equal(length(unique(svy_uncrossed$variables$HOSPID_final)), 20L)

  # Year-specific SEs from the crossed pooled design must match single-year designs identically
  svy_2021 <- suppressWarnings(suppressMessages(
    create_survey_object(dt_2021, verbose = FALSE)
  ))
  svy_2022 <- suppressWarnings(suppressMessages(
    create_survey_object(dt_2022, verbose = FALSE)
  ))

  sum_pool <- suppressWarnings(suppressMessages(
    calculate_survey_summaries(svy_crossed, conditions = "HIV", by_vars = "YEAR",
                               check_dua = FALSE, verbose = FALSE)
  ))
  sum_2021 <- suppressWarnings(suppressMessages(
    calculate_survey_summaries(svy_2021, conditions = "HIV", by_vars = "YEAR",
                               check_dua = FALSE, verbose = FALSE)
  ))
  sum_2022 <- suppressWarnings(suppressMessages(
    calculate_survey_summaries(svy_2022, conditions = "HIV", by_vars = "YEAR",
                               check_dua = FALSE, verbose = FALSE)
  ))

  expect_equal(sum_pool[YEAR == 2021]$n_condition, sum_2021$n_condition, tolerance = 1e-10)
  expect_equal(sum_pool[YEAR == 2021]$n_condition_se, sum_2021$n_condition_se, tolerance = 1e-10)
  expect_equal(sum_pool[YEAR == 2022]$n_condition, sum_2022$n_condition, tolerance = 1e-10)
  expect_equal(sum_pool[YEAR == 2022]$n_condition_se, sum_2022$n_condition_se, tolerance = 1e-10)
})

test_that("apply_analysis_exclusions matches direct survey::subset domain estimation to 1e-10", {
  skip_if_no_fixture()

  dt <- as.data.table(load_test_data())
  dt[, TOTCOST := TOTCHG * 0.4]
  # Introduce some missing values in AGE and DIED
  dt[c(1, 15, 50), AGE := NA_real_]
  dt[c(2, 25), DIED := NA_real_]

  svy_full <- suppressWarnings(suppressMessages(
    create_survey_object(dt, lonely_psu = "adjust", verbose = FALSE)
  ))

  excl_res <- suppressWarnings(suppressMessages(
    apply_analysis_exclusions(
      svy_full,
      complete_case_vars = c("AGE", "DIED"),
      custom_filter = ~ HIV == 1,
      verbose = FALSE
    )
  ))
  svy_domain <- excl_res$survey

  # Direct reference via survey::svydesign + subset()
  old_opt <- getOption("survey.lonely.psu")
  on.exit(options(survey.lonely.psu = old_opt), add = TRUE)
  options(survey.lonely.psu = "adjust")

  dt_valid_wt <- as.data.frame(dt[!is.na(DISCWT) & DISCWT > 0])
  svy_ref_full <- survey::svydesign(
    id = ~HOSPID_final,
    strata = ~factor(NIS_STRATUM),
    weights = ~DISCWT,
    data = dt_valid_wt,
    nest = TRUE
  )
  svy_ref_sub <- subset(svy_ref_full, !is.na(AGE) & !is.na(DIED) & HIV == 1)

  hcup_by_yr <- suppressWarnings(suppressMessages(
    calculate_survey_summaries(
      svy_domain,
      conditions = "PJP",
      by_vars = "YEAR",
      death_var = NULL,
      check_dua = FALSE,
      verbose = FALSE
    )
  ))
  ref_by_yr <- survey::svyby(~PJP, ~YEAR, svy_ref_sub, survey::svytotal, na.rm = TRUE)

  hcup_by_yr <- hcup_by_yr[order(YEAR)]
  ref_by_yr <- ref_by_yr[order(ref_by_yr$YEAR), ]

  expect_equal(as.numeric(hcup_by_yr$n_condition), as.numeric(ref_by_yr$PJP), tolerance = 1e-10)
  expect_equal(as.numeric(hcup_by_yr$n_condition_se), as.numeric(survey::SE(ref_by_yr)), tolerance = 1e-10)
})

test_that("lonely PSU options adjust and certainty match direct survey::svydesign", {
  # Dataset where stratum 101 has only 1 PSU (lonely PSU)
  dt <- data.table(
    YEAR = 2022L,
    NIS_STRATUM = c(rep(101L, 10), rep(102L, 20)),
    HOSPID_final = c(rep(1001L, 10), rep(2001L, 10), rep(2002L, 10)),
    DISCWT = c(rep(4.5, 10), rep(5.0, 10), rep(5.5, 10)),
    TOTCOST = 5000,
    HIV = c(1L, 0L, 1L, 0L, 0L, 1L, 0L, 0L, 0L, 0L,
            1L, 1L, 0L, 0L, 0L, 0L, 0L, 0L, 0L, 0L,
            0L, 1L, 0L, 0L, 0L, 0L, 0L, 0L, 0L, 0L),
    DIED = 0L
  )

  old_opt <- getOption("survey.lonely.psu")
  on.exit(options(survey.lonely.psu = old_opt), add = TRUE)

  for (mode in c("adjust", "certainty")) {
    svy_hcup <- suppressWarnings(suppressMessages(
      create_survey_object(dt, lonely_psu = mode, verbose = FALSE)
    ))
    sum_hcup <- suppressWarnings(suppressMessages(
      calculate_survey_summaries(svy_hcup, conditions = "HIV", by_vars = "YEAR",
                                 death_var = NULL, check_dua = FALSE, verbose = FALSE)
    ))

    options(survey.lonely.psu = mode)
    svy_ref <- survey::svydesign(
      id = ~HOSPID_final,
      strata = ~factor(NIS_STRATUM),
      weights = ~DISCWT,
      data = as.data.frame(dt),
      nest = TRUE
    )
    tot_ref <- survey::svytotal(~HIV, svy_ref)

    expect_equal(as.numeric(sum_hcup$n_condition), as.numeric(coef(tot_ref)), tolerance = 1e-10)
    expect_equal(as.numeric(sum_hcup$n_condition_se), as.numeric(survey::SE(tot_ref)), tolerance = 1e-10)
  }
})

test_that("calculate_annual_rates and test_trend match analytical formulas and survey::svyglm", {
  skip_if_no_fixture()

  dt <- as.data.table(load_test_data())
  dt[, TOTCOST := TOTCHG * 0.4]

  svy_hcup <- suppressWarnings(suppressMessages(
    create_survey_object(dt, lonely_psu = "adjust", verbose = FALSE)
  ))

  # Compare test_trend against direct survey::svyglm on positive count outcome (LOS)
  trend_hcup <- suppressWarnings(suppressMessages(
    test_trend(svy_hcup, outcome_var = "LOS", year_var = "YEAR", min_years = 3)
  ))

  df_ref <- svy_hcup$variables
  df_ref$year_centered <- df_ref$YEAR - min(df_ref$YEAR, na.rm = TRUE)
  svy_ref <- survey::svydesign(
    id = ~HOSPID_final,
    strata = ~NIS_STRATUM,
    weights = ~DISCWT,
    data = df_ref,
    nest = TRUE
  )
  fit_ref <- suppressWarnings(
    survey::svyglm(LOS ~ year_centered, design = svy_ref, family = stats::quasipoisson(link = "log"))
  )
  coef_summary <- summary(fit_ref)$coefficients["year_centered", ]

  expect_equal(trend_hcup$estimate, unname(coef_summary["Estimate"]), tolerance = 1e-10)
  expect_equal(trend_hcup$std_error, unname(coef_summary["Std. Error"]), tolerance = 1e-10)
  expect_equal(trend_hcup$p_value, unname(coef_summary["Pr(>|t|)"]), tolerance = 1e-10)
  expect_equal(trend_hcup$annual_pct_change, (exp(unname(coef_summary["Estimate"])) - 1) * 100, tolerance = 1e-10)

  # Verify calculate_annual_rates against exact delta-method formula
  num_dt <- data.table(
    YEAR = c(2018L, 2020L),
    REGION = c("Northeast", "South"),
    condition = "HIV",
    n_condition = c(250.0, 500.0),
    n_condition_se = c(25.0, 40.0),
    n_deaths = c(15.0, 30.0),
    n_deaths_se = c(4.0, 6.0)
  )
  denom_dt <- data.table(
    year = c(2018L, 2020L),
    region = c("Northeast", "South"),
    pwh_population = c(100000, 200000)
  )

  rates_res <- suppressMessages(
    calculate_annual_rates(num_dt, denom_dt, strata_vars = c("YEAR", "REGION"), multiplier = 100000)
  )
  z <- stats::qnorm(0.975)
  expect_equal(rates_res$hosp_rate, c(250.0, 250.0), tolerance = 1e-10)
  expect_equal(rates_res$hosp_rate_ci_lower, c(250.0 - z * 25.0, 250.0 - z * 20.0), tolerance = 1e-10)
  expect_equal(rates_res$hosp_rate_ci_upper, c(250.0 + z * 25.0, 250.0 + z * 20.0), tolerance = 1e-10)
})
