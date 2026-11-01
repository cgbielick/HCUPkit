################################################################################
# Test Suite for CCSR Lookup Tables
################################################################################

library(testthat)

test_that("CCSR lookup files exist", {
  lookup_path <- system.file("extdata", "reference", "ccsr_to_icd10.rds",
                             package = "HCUPkit")
  labels_path <- system.file("extdata", "reference", "ccsr_icd10_labels.rds",
                              package = "HCUPkit")

  expect_true(file.exists(lookup_path))
  expect_true(file.exists(labels_path))
})

test_that("CCSR lookup has correct structure", {
  lookup_path <- system.file("extdata", "reference", "ccsr_to_icd10.rds",
                             package = "HCUPkit")
  ccsr_map <- readRDS(lookup_path)

  # Should be a named list
  expect_type(ccsr_map, "list")
  expect_true(!is.null(names(ccsr_map)))

  # Should have 500-600 CCSR codes
  expect_gt(length(ccsr_map), 500)
  expect_lt(length(ccsr_map), 600)
})

test_that("CCSR codes map to ICD-10 codes", {
  lookup_path <- system.file("extdata", "reference", "ccsr_to_icd10.rds",
                             package = "HCUPkit")
  ccsr_map <- readRDS(lookup_path)

  # Check known mappings
  expect_true("DIG001" %in% names(ccsr_map))
  expect_true("A000" %in% ccsr_map[["DIG001"]])
  expect_true("A000" %in% ccsr_map[["INF003"]])
})

test_that("CCSR labels have correct structure", {
  labels_path <- system.file("extdata", "reference", "ccsr_icd10_labels.rds",
                              package = "HCUPkit")
  labels <- readRDS(labels_path)

  # Should be a named character vector: names = CCSR codes, values = descriptions
  expect_type(labels, "character")
  expect_true(!is.null(names(labels)))
  expect_false(any(duplicated(names(labels)[!is.na(names(labels))])))
})

test_that("CCSR data has no missing or invalid values", {
  lookup_path <- system.file("extdata", "reference", "ccsr_to_icd10.rds",
                             package = "HCUPkit")
  ccsr_map <- readRDS(lookup_path)

  # No NA in CCSR code names
  expect_false(any(is.na(names(ccsr_map))))

  # No empty strings or whitespace-only CCSR codes
  ccsr_codes <- names(ccsr_map)
  expect_false(any(ccsr_codes == ""))
  expect_false(any(grepl("^\\s+$", ccsr_codes)))

  # Every CCSR maps to at least one ICD code
  code_lengths <- sapply(ccsr_map, length)
  expect_true(all(code_lengths > 0))

  # No NA values within ICD code vectors
  has_na <- sapply(ccsr_map, function(x) any(is.na(x)))
  expect_false(any(has_na))

  # No empty strings in ICD codes
  all_icd_codes <- unlist(ccsr_map, use.names = FALSE)
  expect_false(any(all_icd_codes == ""))
  expect_false(any(is.na(all_icd_codes)))
})
