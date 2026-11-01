# =============================================================================
# test-benchmarks.R
# Unit and integrity tests for get_hcupkit_benchmarks() and
# summarize_hcupkit_benchmarks()
# =============================================================================

test_that("get_hcupkit_benchmarks() returns complete 10-domain catalog with zero failures", {
  bm <- get_hcupkit_benchmarks()

  expect_s3_class(bm, "data.frame")
  expect_gt(nrow(bm), 3000L)

  expected_cols <- c(
    "domain", "subdomain", "year", "metric_id", "metric_label",
    "hcupkit_value", "ahrq_reference_value", "abs_diff",
    "agreement_pct", "status", "ahrq_source", "notes"
  )
  expect_true(all(expected_cols %in% names(bm)))

  expected_domains <- c(
    "structural_and_survey_totals",
    "nis_2021_continuous_elements",
    "nis_2021_univariate_moments",
    "nis_2021_categorical_distributions",
    "ascii_loader_and_stata_schemas",
    "static_ahrq_crosswalks",
    "discharge_cmr_validation",
    "discharge_dxccsr_validation",
    "discharge_ccs_icd9_validation",
    "pqi_and_survey_benchmarks"
  )
  expect_setequal(unique(bm$domain), expected_domains)
  expect_equal(sum(bm$status == "FAIL"), 0L)
})

test_that("get_hcupkit_benchmarks() filters by domain, year, and status", {
  cont_bm <- get_hcupkit_benchmarks(domain = "nis_2021_continuous_elements")
  expect_equal(nrow(cont_bm), 366L)
  expect_true(all(cont_bm$status == "PASS"))

  cat_bm <- get_hcupkit_benchmarks(domain = "nis_2021_categorical_distributions")
  expect_equal(nrow(cat_bm), 1036L)
  expect_true(all(cat_bm$status == "PASS"))

  yr_bm <- get_hcupkit_benchmarks(year = 2022, status = "PASS")
  expect_gt(nrow(yr_bm), 600L)
  expect_true(all(yr_bm$year == "2022"))
  expect_true(all(yr_bm$status == "PASS"))

  expect_error(
    get_hcupkit_benchmarks(domain = "nonexistent_domain"),
    "Unknown benchmark domain"
  )
})

test_that("summarize_hcupkit_benchmarks() supports full 10-domain and compact 6-pillar views", {
  all_bm <- get_hcupkit_benchmarks()
  sum_all <- summarize_hcupkit_benchmarks(view = "all")
  sum_joss <- summarize_hcupkit_benchmarks(view = "joss_summary")

  expect_equal(nrow(sum_all), 10L)
  expect_equal(sum(sum_all$n_benchmarks), nrow(all_bm))
  expect_equal(sum(sum_all$n_fail), 0L)

  expect_equal(nrow(sum_joss), 6L)
  expect_equal(sum(sum_joss$n_benchmarks), nrow(all_bm))
  expect_equal(sum(sum_joss$n_fail), 0L)
  expect_true(all(sum_joss$pass_or_vintage_explained_pct == 100))
})

test_that("benchmark catalog enforces HCUP DUA cell-suppression rules on discharge counts", {
  dua_domains <- c(
    "nis_2021_categorical_distributions",
    "discharge_cmr_validation",
    "discharge_dxccsr_validation",
    "discharge_ccs_icd9_validation"
  )
  bm_dua <- get_hcupkit_benchmarks(domain = dua_domains)

  hv_num <- suppressWarnings(as.numeric(bm_dua$hcupkit_value))
  rv_num <- suppressWarnings(as.numeric(bm_dua$ahrq_reference_value))
  ad_num <- suppressWarnings(as.numeric(bm_dua$abs_diff))

  expect_false(any(!is.na(hv_num) & hv_num >= 1 & hv_num <= 10))
  expect_false(any(!is.na(rv_num) & rv_num >= 1 & rv_num <= 10))
  expect_false(any(!is.na(ad_num) & ad_num >= 1 & ad_num <= 10))
})
