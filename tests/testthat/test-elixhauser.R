# test-elixhauser.R
# Tests for Elixhauser comorbidity calculation

# =============================================================================
# TEST FIXTURES
# =============================================================================

# Create synthetic ICD-10 data with known comorbidities
create_elix_test_data_icd10 <- function() {
  data.frame(
    KEY = 1:10,
    # Patient 1: HIV (B20) + CHF (I110 maps to HTN, I5020 to CHF)
    I10_DX1 = c("B20", "I5020", "E119", "J449", "N189", "B20", NA, "", "K7030", "C220"),
    I10_DX2 = c("I5020", "E119", NA, NA, NA, "I5020", NA, NA, NA, NA),
    I10_DX3 = c("F1020", NA, NA, NA, NA, "F329", NA, NA, NA, NA),
    stringsAsFactors = FALSE
  )
}

# Create synthetic ICD-9 data
create_elix_test_data_icd9 <- function() {
  data.frame(
    KEY = 1:5,
    DX1 = c("042", "4280", "25000", "4961", "5849"),
    DX2 = c("4280", "25000", NA, NA, NA),
    DX3 = c(NA, NA, NA, NA, NA),
    stringsAsFactors = FALSE
  )
}

# =============================================================================
# TESTS: calculate_elixhauser()
# =============================================================================

test_that("calculate_elixhauser returns correct structure with ICD-10", {
  skip_if_not(
    file.exists(system.file("extdata/elixhauser_icd10_lookup.rds", package = "HCUPkit")),
    "Elixhauser ICD-10 lookup not available"
  )

  test_data <- create_elix_test_data_icd10()

  result <- suppressMessages(
    calculate_elixhauser(test_data, dx_cols = paste0("I10_DX", 1:3), icd_version = "icd10")
  )

  # Should have original columns plus Elixhauser flags
  expect_true("elix_AIDS" %in% names(result))
  expect_true("elix_CHF" %in% names(result))
  expect_true("elix_total" %in% names(result))
  expect_true("elix_total_no_aids" %in% names(result))
  expect_true("elix_vw_score" %in% names(result))
  expect_equal(nrow(result), nrow(test_data))
})

test_that("calculate_elixhauser maps known ICD-10 codes correctly", {
  skip_if_not(
    file.exists(system.file("extdata/elixhauser_icd10_lookup.rds", package = "HCUPkit")),
    "Elixhauser ICD-10 lookup not available"
  )

  test_data <- create_elix_test_data_icd10()

  result <- suppressMessages(
    calculate_elixhauser(test_data, dx_cols = paste0("I10_DX", 1:3), icd_version = "icd10")
  )

  # B20 should flag AIDS
  expect_equal(result$elix_AIDS[1], 1L)
  # Patient 6 also has B20
  expect_equal(result$elix_AIDS[6], 1L)
  # Patients without B20 should not have AIDS
  expect_equal(result$elix_AIDS[3], 0L)
})

test_that("elix_total_no_aids excludes AIDS correctly", {
  skip_if_not(
    file.exists(system.file("extdata/elixhauser_icd10_lookup.rds", package = "HCUPkit")),
    "Elixhauser ICD-10 lookup not available"
  )

  test_data <- create_elix_test_data_icd10()

  result <- suppressMessages(
    calculate_elixhauser(test_data, dx_cols = paste0("I10_DX", 1:3), icd_version = "icd10")
  )

  # For patients with AIDS, total_no_aids should be exactly total - 1
  aids_patients <- which(result$elix_AIDS == 1L)
  expect_true(length(aids_patients) > 0, info = "Test data should include AIDS patients")
  for (i in aids_patients) {
    expect_equal(result$elix_total_no_aids[i], result$elix_total[i] - 1L,
                 info = paste("Patient", i, ": no-aids count should be exactly total - 1"))
  }
})

test_that("calculate_elixhauser auto-detects ICD version", {
  skip_if_not(
    file.exists(system.file("extdata/elixhauser_icd10_lookup.rds", package = "HCUPkit")),
    "Elixhauser ICD-10 lookup not available"
  )

  test_data <- create_elix_test_data_icd10()

  # Should auto-detect ICD-10 from I10_ prefix
  result <- suppressMessages(
    calculate_elixhauser(test_data, dx_cols = paste0("I10_DX", 1:3))
  )

  expect_true("elix_AIDS" %in% names(result))
})

test_that("calculate_elixhauser auto-detects ICD-9 version", {
  skip_if_not(
    file.exists(system.file("extdata/elixhauser_icd9_lookup.rds", package = "HCUPkit")),
    "Elixhauser ICD-9 lookup not available"
  )

  test_data <- create_elix_test_data_icd9()

  result <- suppressMessages(
    calculate_elixhauser(test_data, dx_cols = paste0("DX", 1:3))
  )

  expect_true("elix_AIDS" %in% names(result))
  expect_equal(result$elix_AIDS[1], 1L, info = "ICD-9 042 should flag elix_AIDS")
})

test_that("calculate_elixhauser handles all-NA DX columns", {
  skip_if_not(
    file.exists(system.file("extdata/elixhauser_icd10_lookup.rds", package = "HCUPkit")),
    "Elixhauser ICD-10 lookup not available"
  )

  test_data <- data.frame(
    KEY = 1:3,
    I10_DX1 = c(NA, NA, NA),
    I10_DX2 = c(NA, NA, NA),
    stringsAsFactors = FALSE
  )

  result <- suppressMessages(
    calculate_elixhauser(test_data, dx_cols = paste0("I10_DX", 1:2), icd_version = "icd10")
  )

  # All should have zero comorbidities
  expect_true(all(result$elix_total == 0))
  expect_true(all(result$elix_vw_score == 0))
})

test_that("calculate_elixhauser handles codes with decimals", {
  skip_if_not(
    file.exists(system.file("extdata/elixhauser_icd10_lookup.rds", package = "HCUPkit")),
    "Elixhauser ICD-10 lookup not available"
  )

  test_data <- data.frame(
    KEY = 1:2,
    I10_DX1 = c("B20", "B20.0"),  # With decimal
    stringsAsFactors = FALSE
  )

  result <- suppressMessages(
    calculate_elixhauser(test_data, dx_cols = "I10_DX1", icd_version = "icd10")
  )

  # Both should be flagged (decimal handling)
  expect_equal(result$elix_AIDS[1], 1L)
  expect_equal(result$elix_AIDS[2], 1L,
               info = "Decimal-stripped B20.0 should match B20 in Elixhauser lookup")
})

test_that("codes mapping to multiple comorbidities set ALL their flags (ICD-10)", {
  skip_if_not(
    file.exists(system.file("extdata/elixhauser_icd10_lookup.rds", package = "HCUPkit")),
    "Elixhauser ICD-10 lookup not available"
  )

  # AHRQ maps the hypertensive heart/kidney disease family to MULTIPLE
  # comorbidities. Per the bundled lookup:
  #   I110 -> elix_CHF + elix_HTNCX
  #   I120 -> elix_HTNCX + elix_RENLFAIL
  #   I132 -> elix_CHF + elix_HTNCX + elix_RENLFAIL
  # A discharge carrying one of these codes must fire EVERY mapped flag,
  # not just the one that happened to be stored last in the lookup.
  test_data <- data.frame(
    I10_DX1 = c("I110", "I120", "I132"),
    stringsAsFactors = FALSE
  )

  result <- suppressMessages(
    calculate_elixhauser(test_data, dx_cols = "I10_DX1",
                         icd_version = "icd10", include_score = FALSE)
  )

  expect_equal(result$elix_CHF,      c(1L, 0L, 1L))
  expect_equal(result$elix_HTNCX,    c(1L, 1L, 1L))
  expect_equal(result$elix_RENLFAIL, c(0L, 1L, 1L))
})

test_that("codes mapping to multiple comorbidities set ALL their flags (ICD-9)", {
  skip_if_not(
    file.exists(system.file("extdata/elixhauser_icd9_lookup.rds", package = "HCUPkit")),
    "Elixhauser ICD-9 lookup not available"
  )

  # Per the bundled ICD-9 lookup:
  #   40201 -> elix_CHF + elix_HTNCX
  #   40301 -> elix_HTNCX + elix_RENLFAIL
  test_data <- data.frame(
    DX1 = c("40201", "40301"),
    stringsAsFactors = FALSE
  )

  result <- suppressMessages(
    calculate_elixhauser(test_data, dx_cols = "DX1",
                         icd_version = "icd9", include_score = FALSE)
  )

  expect_equal(result$elix_CHF,      c(1L, 0L))
  expect_equal(result$elix_HTNCX,    c(1L, 1L))
  expect_equal(result$elix_RENLFAIL, c(0L, 1L))
})

test_that("dotted subcodes match after dot removal (I11.0 -> I110)", {
  skip_if_not(
    file.exists(system.file("extdata/elixhauser_icd10_lookup.rds", package = "HCUPkit")),
    "Elixhauser ICD-10 lookup not available"
  )

  # NIS data carries undotted codes, but user-supplied data may be dotted.
  # "I11.0" must match lookup entry "I110" (dot removal), not fail after
  # truncating to the stem "I11" (which is not itself a lookup entry).
  test_data <- data.frame(I10_DX1 = "I11.0", stringsAsFactors = FALSE)

  result <- suppressMessages(
    calculate_elixhauser(test_data, dx_cols = "I10_DX1",
                         icd_version = "icd10", include_score = FALSE)
  )

  expect_equal(result$elix_CHF[1], 1L)
  expect_equal(result$elix_HTNCX[1], 1L)
})

test_that("calculate_elixhauser group flags work", {
  skip_if_not(
    file.exists(system.file("extdata/elixhauser_icd10_lookup.rds", package = "HCUPkit")),
    "Elixhauser ICD-10 lookup not available"
  )

  test_data <- create_elix_test_data_icd10()

  result <- suppressMessages(
    calculate_elixhauser(test_data, dx_cols = paste0("I10_DX", 1:3),
                         icd_version = "icd10", elix_groups = "all")
  )

  # Should have group columns
  expect_true("elix_substance" %in% names(result))
  expect_true("elix_cardiovascular" %in% names(result))
  expect_true("elix_neuropsych" %in% names(result))
})

test_that("Van Walraven weights match the ORIGINAL published values (van Walraven 2009, Table 1)", {
  skip_if_not(
    file.exists(system.file("extdata/elixhauser_icd10_lookup.rds", package = "HCUPkit")),
    "Elixhauser ICD-10 lookup not available"
  )

  # Reference: van Walraven et al. 2009, Med Care 47(6):626-633 (PMID 19433995),
  # Table 1 "Points" column (range -19 to +89).

  # CHF = 7
  chf_data <- data.frame(I10_DX1 = "I5020", stringsAsFactors = FALSE)
  chf_result <- suppressMessages(calculate_elixhauser(chf_data, dx_cols = "I10_DX1", icd_version = "icd10"))
  expect_equal(chf_result$elix_vw_score[1], 7)

  # Psychosis = 0 (dropped from the multivariable model; Table 1 assigns 0)
  psych_data <- data.frame(I10_DX1 = "F200", stringsAsFactors = FALSE)
  psych_result <- suppressMessages(calculate_elixhauser(psych_data, dx_cols = "I10_DX1", icd_version = "icd10"))
  expect_equal(psych_result$elix_vw_score[1], 0)

  # Diabetes, complicated = 0
  dmcx_data <- data.frame(I10_DX1 = "E1165", stringsAsFactors = FALSE)
  dmcx_result <- suppressMessages(calculate_elixhauser(dmcx_data, dx_cols = "I10_DX1", icd_version = "icd10"))
  expect_equal(dmcx_result$elix_vw_score[1], 0)

  # Deficiency anemia = -2
  anemdef_data <- data.frame(I10_DX1 = "D509", stringsAsFactors = FALSE)
  anemdef_result <- suppressMessages(calculate_elixhauser(anemdef_data, dx_cols = "I10_DX1", icd_version = "icd10"))
  expect_equal(anemdef_result$elix_vw_score[1], -2)

  # Depression = -3 and drug abuse = -7 (unchanged anchors from the table)
  dep_data <- data.frame(I10_DX1 = "F329", stringsAsFactors = FALSE)
  dep_result <- suppressMessages(calculate_elixhauser(dep_data, dx_cols = "I10_DX1", icd_version = "icd10"))
  expect_equal(dep_result$elix_vw_score[1], -3)
})

test_that("calculate_elixhauser errors on no valid dx columns", {
  test_data <- data.frame(KEY = 1:3, OTHER_COL = c("A", "B", "C"))

  expect_error(
    suppressMessages(calculate_elixhauser(test_data, dx_cols = c("DX1", "DX2"))),
    "No valid diagnosis columns"
  )
})

# =============================================================================
# TESTS: get_elixhauser_names() and get_elixhauser_groups()
# =============================================================================

test_that("get_elixhauser_names returns 30 comorbidity names", {
  names <- get_elixhauser_names()

  expect_length(names, 30)
  expect_true(all(grepl("^elix_", names)))
  expect_true("elix_AIDS" %in% names)
  expect_true("elix_CHF" %in% names)
  expect_true("elix_WGHTLOSS" %in% names)
})

test_that("get_elixhauser_groups returns valid group definitions", {
  groups <- get_elixhauser_groups()

  expect_type(groups, "list")
  expect_true("substance" %in% names(groups))
  expect_true("cardiovascular" %in% names(groups))

  # substance should include ALCOHOL and DRUG
  expect_equal(groups$substance, c("elix_ALCOHOL", "elix_DRUG"))

  # All group members should be valid Elixhauser names
  all_names <- get_elixhauser_names()
  for (grp_name in names(groups)) {
    expect_true(all(groups[[grp_name]] %in% all_names),
                info = paste("Group", grp_name, "has invalid members"))
  }
})

test_that("AHRQ hierarchy: only the more severe comorbidity is counted", {
  skip_if_not(
    file.exists(system.file("extdata/elixhauser_icd10_lookup.rds", package = "HCUPkit")),
    "Elixhauser ICD-10 lookup not available"
  )

  # Ground truth: AHRQ Elixhauser Comorbidity Software v3.7 analysis program
  # (comoanaly2012-2015.txt), "Set up code to only count the more severe
  # comorbidity": IF HTNCX THEN HTN = 0; IF METS THEN TUMOR = 0;
  # IF DMCX THEN DM = 0.
  test_data <- data.frame(
    # Row 1: uncomplicated + complicated diabetes -> only DMCX counts
    # Row 2: uncomplicated HTN + complicated HTN (I120 also maps RENLFAIL)
    # Row 3: solid tumor + metastatic cancer -> only METS counts
    # Row 4: uncomplicated forms alone stay flagged
    I10_DX1 = c("E119", "I10",  "C3490", "E119"),
    I10_DX2 = c("E1165", "I120", "C787",  "I10"),
    stringsAsFactors = FALSE
  )

  result <- suppressMessages(
    calculate_elixhauser(test_data, dx_cols = c("I10_DX1", "I10_DX2"),
                         icd_version = "icd10")
  )

  expect_equal(result$elix_DM,    c(0L, 0L, 0L, 1L))
  expect_equal(result$elix_DMCX,  c(1L, 0L, 0L, 0L))
  expect_equal(result$elix_HTN,   c(0L, 0L, 0L, 1L))
  expect_equal(result$elix_HTNCX, c(0L, 1L, 0L, 0L))
  expect_equal(result$elix_TUMOR, c(0L, 0L, 0L, 0L))
  expect_equal(result$elix_METS,  c(0L, 0L, 1L, 0L))

  # elix_total counts the hierarchy-resolved flags:
  # row 1 = DMCX only (1); row 2 = HTNCX + RENLFAIL (2);
  # row 3 = METS only (1); row 4 = DM + HTN (2)
  expect_equal(result$elix_total, c(1, 2, 1, 2))
})

test_that("flag_elixhauser matches calculate_elixhauser on hierarchy and dotted codes", {
  dt <- data.table::data.table(
    I10_DX1 = c("E11.9", "I10", "C34.90", "B20"),
    I10_DX2 = c("E11.65", "I12.0", "C78.7", "F10.20")
  )
  elix_lkp <- HCUPkit:::.load_elix_lookup("icd10")
  dt_flag <- HCUPkit:::flag_elixhauser(data.table::copy(dt), c("I10_DX1", "I10_DX2"), elix_lkp)

  dt_calc <- suppressMessages(
    calculate_elixhauser(dt, dx_cols = c("I10_DX1", "I10_DX2"), icd_version = "icd10")
  )

  for (col in get_elixhauser_names("classic")) {
    expect_equal(as.integer(dt_flag[[col]]), as.integer(dt_calc[[col]]),
                 info = paste("Mismatch in", col))
  }
  expect_equal(as.numeric(dt_flag$elix_total), as.numeric(dt_calc$elix_total))
})

test_that("CMR v2025.1 nis_neutral mode implements AHRQ rules, combination codes, and hierarchies", {
  test_data <- data.frame(
    # Row 1: I110 in DX1 (excluded) vs I110 in DX3 (combination code HTN_CX + HF; only HTN_CX is POA-neutral)
    # Row 2: Uncomplicated + complicated diabetes and HTN in secondary slots -> hierarchies clear UNCX
    # Row 3: Solid tumor + in-situ + metastatic cancer in secondary slots -> only CMR_CANCER_METS = 1
    # Row 4: HIV (B20) in DX1 (principal DX excluded!) vs F11159 in DX2 (DRUG_ABUSE + PSYCHOSES combo; DRUG_ABUSE is POA-neutral)
    I10_DX1 = c("I110", "J189", "J189", "B20"),
    I10_DX2 = c("I10",  "E119", "C3490", "F11159"),
    I10_DX3 = c("I110", "E1122", "D0590", NA_character_),
    I10_DX4 = c(NA_character_, "I10", "C787", NA_character_),
    I10_DX5 = c(NA_character_, "I129", NA_character_, NA_character_),
    stringsAsFactors = FALSE
  )

  res <- suppressMessages(
    calculate_elixhauser(
      test_data,
      dx_cols = paste0("I10_DX", 1:5),
      icd_version = "icd10",
      version = "cmr",
      poa_mode = "nis_neutral"
    )
  )

  cmr_cols <- get_elixhauser_names(version = "cmr", poa_mode = "nis_neutral")
  expect_length(cmr_cols, 20)
  expect_true(all(cmr_cols %in% names(res)))
  expect_false("CMR_Index_Mortality" %in% names(res))

  # Row 1: I110 in DX3 sets CMR_HTN_CX = 1, clearing CMR_HTN_UNCX (from I10 in DX2) to 0
  expect_equal(res$CMR_HTN_CX[1], 1L)
  expect_equal(res$CMR_HTN_UNCX[1], 0L)

  # Row 2: E1122 sets CMR_DIAB_CX = 1 & CMR_RENLFL_MOD = 1 (not in nis_neutral), clears CMR_DIAB_UNCX = 0;
  # I129 sets CMR_HTN_CX = 1, clears CMR_HTN_UNCX = 0
  expect_equal(res$CMR_DIAB_CX[2], 1L)
  expect_equal(res$CMR_DIAB_UNCX[2], 0L)
  expect_equal(res$CMR_HTN_CX[2], 1L)
  expect_equal(res$CMR_HTN_UNCX[2], 0L)

  # Row 3: C787 sets CMR_CANCER_METS = 1, clearing CMR_CANCER_SOLID and CMR_CANCER_NSITU to 0
  expect_equal(res$CMR_CANCER_METS[3], 1L)
  expect_equal(res$CMR_CANCER_SOLID[3], 0L)
  expect_equal(res$CMR_CANCER_NSITU[3], 0L)

  # Row 4: B20 in DX1 is excluded because DX1 is principal diagnosis; F11159 in DX2 sets CMR_DRUG_ABUSE = 1
  expect_equal(res$CMR_AIDS[4], 0L)
  expect_equal(res$CMR_DRUG_ABUSE[4], 1L)
})

test_that("CMR v2025.1 assume_poa mode computes all 38 measures and exact AHRQ indices", {
  test_data <- data.frame(
    I10_DX1 = c("J189", "J189"),
    # Row 1: I509 (HF, mortality wt +14, readm wt +7) + I639 (CBVD_POA -> CMR_CBVD = 1, mortality wt +5, readm wt 0)
    # Row 2: K7010 (ALCOHOLLIVER_MLD -> ALCOHOL + LIVER_MLD) + K7290 (LIVER_SEV -> clears LIVER_MLD = 0)
    I10_DX2 = c("I509", "K7010"),
    I10_DX3 = c("I639", "K7290"),
    stringsAsFactors = FALSE
  )

  res <- suppressMessages(
    calculate_elixhauser(
      test_data,
      dx_cols = c("I10_DX1", "I10_DX2", "I10_DX3"),
      icd_version = "icd10",
      version = "cmr",
      poa_mode = "assume_poa"
    )
  )

  cmr_cols <- get_elixhauser_names(version = "cmr", poa_mode = "assume_poa")
  expect_length(cmr_cols, 38)
  expect_true(all(cmr_cols %in% names(res)))

  # Row 1: HF (1) + CBVD (1), Mortality index = 14 + 5 = 19, Readmission index = 7 + 0 = 7
  expect_equal(res$CMR_HF[1], 1L)
  expect_equal(res$CMR_CBVD[1], 1L)
  expect_equal(res$CMR_Index_Mortality[1], 19L)
  expect_equal(res$CMR_Index_Readmission[1], 7L)

  # Row 2: ALCOHOL (1) + LIVER_SEV (1), LIVER_MLD cleared to 0 by hierarchy
  expect_equal(res$CMR_ALCOHOL[2], 1L)
  expect_equal(res$CMR_LIVER_SEV[2], 1L)
  expect_equal(res$CMR_LIVER_MLD[2], 0L)
  # Mortality: ALCOHOL (-1) + LIVER_SEV (16) = 15; Readmission: ALCOHOL (3) + LIVER_SEV (10) = 13
  expect_equal(res$CMR_Index_Mortality[2], 15L)
  expect_equal(res$CMR_Index_Readmission[2], 13L)

  groups_cmr <- get_elixhauser_groups(version = "cmr")
  expect_true(all(unlist(groups_cmr) %in% cmr_cols))
})
