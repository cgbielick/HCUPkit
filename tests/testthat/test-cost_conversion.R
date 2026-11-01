# =============================================================================
# Tests for cost-to-charge ratio conversion
#
# Real HCUP CCR files are DUA-restricted and not bundled with the package.
# Tests that need CCR data use a small synthetic fixture written to tempdir,
# mirroring the real post-2012 file format (single-quoted header and IDs).
# =============================================================================

make_test_ccr_dir <- function() {
  d <- file.path(tempdir(), "hcupkit_test_ccr")
  dir.create(d, showWarnings = FALSE, recursive = TRUE)
  writeLines(
    c("'HOSP_NIS','YEAR','CCR_NIS','WAGEINDEX'",
      "'99999',2020,0.25 ,1.0",
      "'1',2020,0.5 ,1.0"),
    file.path(d, "cc2020NIS.csv")
  )
  d
}

test_that("apply_cost_conversion validates required columns", {
  ccr <- make_test_ccr_dir()

  # Missing TOTCHG
  bad_data <- data.frame(YEAR = 2020, HOSPID_final = 1)
  expect_error(apply_cost_conversion(bad_data, ccr_dir = ccr), "TOTCHG")

  # Missing YEAR
  bad_data2 <- data.frame(TOTCHG = 1000, HOSPID_final = 1)
  expect_error(apply_cost_conversion(bad_data2, ccr_dir = ccr), "YEAR")

  # Missing hospital ID
  bad_data3 <- data.frame(TOTCHG = 1000, YEAR = 2020)
  expect_error(apply_cost_conversion(bad_data3, ccr_dir = ccr), "HOSPID_final or HOSP_NIS")
})

test_that("apply_cost_conversion accepts both HOSPID_final and HOSP_NIS", {
  ccr <- make_test_ccr_dir()

  # Test with HOSPID_final
  data1 <- data.frame(
    YEAR = 2020, HOSPID_final = 99999, TOTCHG = 50000
  )
  result1 <- suppressWarnings(
    apply_cost_conversion(data1, ccr_dir = ccr, verbose = FALSE)
  )
  expect_true("TOTCOST" %in% names(result1))
  expect_equal(result1$TOTCOST, 50000 * 0.25)

  # Test with HOSP_NIS
  data2 <- data.frame(
    YEAR = 2020, HOSP_NIS = 99999, TOTCHG = 50000
  )
  result2 <- suppressWarnings(
    apply_cost_conversion(data2, ccr_dir = ccr, verbose = FALSE)
  )
  expect_true("TOTCOST" %in% names(result2))
  expect_equal(result2$TOTCOST, 50000 * 0.25)
})

test_that("apply_cost_conversion errors on bad CCR directory", {
  test_data <- data.frame(
    YEAR = 2020, HOSPID_final = 1, TOTCHG = 50000
  )
  expect_error(
    apply_cost_conversion(test_data, ccr_dir = "/nonexistent/path"),
    "CCR directory not found"
  )
})

test_that("apply_cost_conversion verbose parameter works", {
  ccr <- make_test_ccr_dir()
  test_data <- data.frame(
    YEAR = 2020, HOSPID_final = 99999, TOTCHG = 50000
  )

  # verbose = FALSE should produce no messages
  expect_silent(
    suppressWarnings(
      apply_cost_conversion(test_data, ccr_dir = ccr, verbose = FALSE)
    )
  )
})

test_that("apply_cost_conversion uses package CCR files by default", {
  ccr_dir <- system.file("extdata", "CCR", package = "HCUPkit")
  skip_if(ccr_dir == "", "CCR files not found in package")

  # Create test data with a known hospital
  test_data <- data.frame(
    YEAR = 2020,
    HOSP_NIS = 1,  # May or may not exist
    TOTCHG = 50000
  )

  result <- apply_cost_conversion(test_data, verbose = FALSE)
  expect_true("TOTCOST" %in% names(result))
  expect_equal(nrow(result), 1)

  # Note: With a fabricated HOSP_NIS, the CCR merge may produce all-NA TOTCOST

  # because the hospital ID doesn't match any real CCR record. A stronger test
  # would require actual CCR data with a matching hospital ID. To verify the
  # conversion logic itself produces non-NA values when a CCR match exists,
  # we would need real or fixture CCR files with known hospital IDs.
})

test_that("apply_cost_conversion produces non-NA values with matching CCR data", {
  ccr_dir <- file.path(tempdir(), "hcupkit_test_ccr_match")
  dir.create(ccr_dir, showWarnings = FALSE, recursive = TRUE)
  writeLines(
    c("'HOSP_NIS','YEAR','CCR_NIS','WAGEINDEX'",
      "'10001',2020,0.40 ,1.0"),
    file.path(ccr_dir, "cc2020NIS.csv")
  )

  test_data <- data.frame(
    YEAR = 2020L,
    HOSP_NIS = 10001L,
    TOTCHG = 50000
  )

  result <- suppressWarnings(apply_cost_conversion(test_data, ccr_dir = ccr_dir, verbose = FALSE))
  expect_true("TOTCOST" %in% names(result))
  expect_equal(as.numeric(result$TOTCOST[1]), 20000, tolerance = 1e-6)
})

test_that("apply_cost_conversion refuses duplicated hospital-year CCR rows", {
  d <- file.path(tempdir(), "hcupkit_test_ccr_dup")
  dir.create(d, showWarnings = FALSE, recursive = TRUE)
  writeLines(
    c("'HOSP_NIS','YEAR','CCR_NIS','WAGEINDEX'",
      "'99999',2020,0.25 ,1.0",
      "'99999',2020,0.30 ,1.0"),
    file.path(d, "cc2020NIS.csv")
  )

  test_data <- data.frame(YEAR = 2020, HOSP_NIS = 99999, TOTCHG = 50000)

  # A duplicated hospital-year row in a CCR file would silently MULTIPLY
  # discharge rows in the left join, inflating every downstream weighted
  # total. Corrupt CCR input must fail loud, not join quiet.
  expect_error(
    suppressWarnings(
      apply_cost_conversion(test_data, ccr_dir = d, verbose = FALSE)
    ),
    "duplicat"
  )
})
