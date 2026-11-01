# =============================================================================
# Tests for AHRQ Prevention Quality Indicator (PQI) flagging in HCUPkit.
# Synthetic NIS-shaped data with known numerator and exclusion codes planted.
# Covers: per-no-exclusion-indicator firing, universal exclusions, IMMUNID
# override (cohort-level methodological choice per PQI-005), and the audit
# trail (_detected columns).
# =============================================================================

library(testthat)
library(data.table)

# Pick numerator codes that are in the respective AHRQ format blocks.
# These are verified codes from the v2025 ICD-10 lookup
# (inst/extdata/ahrq_pqi/pqi_formats_icd10.rds) — if any of these is removed
# from a future AHRQ release, update this file.
NUM_PQI01 <- "E11641"   # ACDIASD: type 2 DM with hypoglycemia w/coma
NUM_PQI03 <- "E1142"    # ACDIALD: type 2 DM with polyneuropathy
NUM_PQI14 <- "E11649"   # ACDIAUD: type 2 DM with hypoglycemia w/o coma
EXCL_IMMUNID <- "B20"   # IMMUNID: HIV disease (first entry)
EXCL_OBSTETRIC <- "O80" # MDC14PRINDX: encounter for full-term uncomplicated delivery

# Helper: build a small synthetic NIS-shaped data.table.
# Each row is one discharge. Caller supplies AGE, FEMALE, principal dx, etc.
make_synthetic <- function(rows) {
  d <- data.table::data.table(
    YEAR        = 2020L,
    HOSPID_final = seq_len(nrow(rows)),
    KEY_final   = seq_len(nrow(rows)),
    NIS_STRATUM = 1L,
    DISCWT      = 5.0,
    AGE         = rows$AGE,
    FEMALE      = rows$FEMALE,
    DRG         = ifelse(is.na(rows$DRG), 100L, rows$DRG),
    DQTR        = 1L,
    TRAN_IN     = ifelse(is.na(rows$TRAN_IN), 0L, rows$TRAN_IN),
    MDC         = 1L,
    I10_DX1     = rows$DX1,
    # Add a small number of secondary dx slots so flag_codes() has columns
    I10_DX2     = NA_character_,
    I10_DX3     = NA_character_,
    I10_PR1     = NA_character_,
    I10_PR2     = NA_character_
  )
  d
}

test_that("PQI 01 numerator fires on planted ACDIASD code", {
  d <- make_synthetic(data.frame(
    AGE = 45, FEMALE = 0, DX1 = NUM_PQI01, DRG = NA, TRAN_IN = NA
  ))
  compute_pqi_flags(d, indicators = 1L)
  expect_true("tapq01" %in% names(d))
  expect_true("tapq01_eligible" %in% names(d))
  expect_equal(sum(d$tapq01), 1L)
  expect_equal(sum(d$tapq01_eligible), 1L)
})

test_that("PQI 03 numerator fires on planted ACDIALD code", {
  d <- make_synthetic(data.frame(
    AGE = 55, FEMALE = 1, DX1 = NUM_PQI03, DRG = NA, TRAN_IN = NA
  ))
  compute_pqi_flags(d, indicators = 3L)
  expect_equal(sum(d$tapq03), 1L)
  expect_equal(sum(d$tapq03_eligible), 1L)
})

test_that("PQI 14 numerator fires on planted ACDIAUD code", {
  d <- make_synthetic(data.frame(
    AGE = 35, FEMALE = 0, DX1 = NUM_PQI14, DRG = NA, TRAN_IN = NA
  ))
  compute_pqi_flags(d, indicators = 14L)
  expect_equal(sum(d$tapq14), 1L)
  expect_equal(sum(d$tapq14_eligible), 1L)
})

test_that("Universal exclusion: transfer (TRAN_IN in 1, 2) excludes discharge", {
  d <- make_synthetic(data.frame(
    AGE = 45, FEMALE = 0, DX1 = NUM_PQI01, DRG = NA, TRAN_IN = 1L
  ))
  compute_pqi_flags(d, indicators = 1L)
  expect_true(d$excl_transfer)
  expect_true(d$excl_universal_any)
  expect_equal(sum(d$tapq01), 0L)        # numerator suppressed by ineligibility
  expect_equal(sum(d$tapq01_eligible), 0L)
})

test_that("Universal exclusion: age < 18 excludes (non-obstetric)", {
  d <- make_synthetic(data.frame(
    AGE = 15, FEMALE = 1, DX1 = NUM_PQI01, DRG = NA, TRAN_IN = NA
  ))
  compute_pqi_flags(d, indicators = 1L)
  expect_true(d$excl_age_under_18)
  expect_equal(sum(d$tapq01_eligible), 0L)
})

test_that("Universal exclusion: DRG == 999 excludes", {
  d <- make_synthetic(data.frame(
    AGE = 45, FEMALE = 0, DX1 = NUM_PQI01, DRG = 999L, TRAN_IN = NA
  ))
  compute_pqi_flags(d, indicators = 1L)
  expect_true(d$excl_drg_invalid)
  expect_equal(sum(d$tapq01_eligible), 0L)
})

test_that("Universal obstetric exclusion (ICD-10 era) fires on $MDC14PRINDX principal dx", {
  d <- make_synthetic(data.frame(
    AGE = 28, FEMALE = 1, DX1 = EXCL_OBSTETRIC, DRG = NA, TRAN_IN = NA
  ))
  compute_pqi_flags(d, indicators = 1L)
  expect_true(d$excl_obstetric)
  expect_true(d$excl_universal_any)
})

test_that("IMMUNID override flips excl_IMMUNID to FALSE while preserving the detection flag", {
  # Discharge with B20 in principal dx; would normally fire IMMUNID exclusion.
  # PQI 11 numerator path requires ACSBACD in principal dx — we use a CAP code.
  # ACSBACD includes e.g. J13 (pneumococcal pneumonia). Put J13 in DX1 and
  # B20 in DX2 (any-position match for IMMUNID).
  d <- make_synthetic(data.frame(
    AGE = 50, FEMALE = 0, DX1 = "J13", DRG = NA, TRAN_IN = NA
  ))
  d[, I10_DX2 := "B20"]  # IMMUNID detected via any-position

  # Standard logic: excl_IMMUNID = TRUE -> not eligible for PQI 11.
  d_std <- copy(d)
  compute_pqi_flags(d_std, indicators = 11L,
                    include_intermediate_flags = TRUE)
  expect_true(d_std$excl_IMMUNID_detected)
  expect_true(d_std$excl_IMMUNID)        # not overridden -> final flag TRUE
  expect_equal(sum(d_std$tapq11_eligible), 0L)

  # Override: excl_IMMUNID -> FALSE, but _detected preserved for audit.
  d_ov <- copy(d)
  compute_pqi_flags(d_ov, indicators = 11L,
                    pqi_exclusion_overrides = c("IMMUNID"),
                    include_intermediate_flags = TRUE)
  expect_true(d_ov$excl_IMMUNID_detected)
  expect_false(d_ov$excl_IMMUNID)        # overridden -> final flag FALSE
  expect_equal(sum(d_ov$tapq11_eligible), 1L)
})

test_that("list_pqi_indicators returns the 10 active indicators with required columns", {
  m <- list_pqi_indicators()
  expect_s3_class(m, "data.frame")
  expect_setequal(m$pqi_num, c(1L, 3L, 5L, 7L, 8L, 11L, 12L, 14L, 15L, 16L))
  required_cols <- c("pqi_num", "pqi_name", "age_min", "age_max",
                     "dx_position", "in_composite",
                     "numerator_blocks", "exclusion_dx_blocks", "exclusion_pr_blocks")
  expect_true(all(required_cols %in% names(m)))
})

test_that("Unknown indicator number raises a clear error", {
  d <- make_synthetic(data.frame(
    AGE = 45, FEMALE = 0, DX1 = NUM_PQI01, DRG = NA, TRAN_IN = NA
  ))
  expect_error(compute_pqi_flags(d, indicators = 999L),
               "Unknown PQI indicator")
})
