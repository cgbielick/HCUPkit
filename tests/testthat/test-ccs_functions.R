# Tests for CCS and CCSR lookup functions against bundled AHRQ reference files.

# Reference codes for CCS category 5 from AHRQ $dxref 2015.csv
# (SHA-256: 1ea61ec6161076266287e77596023aab89cbfd334f851ec9ea7ea25bc5a0f70b).
ccs5_original <- c("042", "0420", "0421", "0422", "0429", "0430", "0431",
                   "0432", "0433", "0439", "0440", "0449", "07953", "27910",
                   "27919", "79571", "7958", "V08")

test_that("required CCS and CCSR reference files ship with the package", {
  for (name in c("ccs_to_icd9.rds", "ccs_icd9_labels.rds", "ccsr_to_icd10.rds", "ccsr_icd10_labels.rds")) {
    path <- system.file("extdata", "reference", name, package = "HCUPkit")
    expect_true(nzchar(path) && file.exists(path), info = paste("Missing bundled reference:", name))
  }
})

test_that("CCS category 5 matches every code in the original AHRQ mapping", {
  expect_setequal(ccs_to_icd9(5), ccs5_original)
  expect_identical(ccs_to_icd9(5), ccs_to_icd9("5"))
  expect_true("042" %in% ccs_to_icd9(5))
  expect_false("42" %in% ccs_to_icd9(5))
})

test_that("combined CCS categories preserve the union of their mappings", {
  expect_setequal(ccs_to_icd9(c(1, 2, 5)), c(ccs_to_icd9(1), ccs_to_icd9(2), ccs5_original))
  expect_warning(missing <- ccs_to_icd9(99999), "No ICD-9 codes found")
  expect_length(missing, 0)
  expect_warning(empty <- ccs_to_icd9(numeric()), "No ICD-9 codes found")
  expect_length(empty, 0)
})

test_that("label aliases use the same shipped tables without duplicate code-label pairs", {
  expect_identical(get_ccs_labels("ccs"), get_ccs_labels("icd9"))
  expect_identical(get_ccs_labels("ccsr"), get_ccs_labels("icd10"))
  expect_identical(unname(get_ccs_labels("ccs")["5"]), "HIV infectn")
  for (version in c("ccs", "ccsr")) {
    labels <- get_ccs_labels(version)
    expect_type(labels, "character")
    expect_true(length(labels) > 0)
    expect_false(anyNA(labels))
    # The original ICD-9 table contains two historical labels for category 2.
    # Keep those searchable aliases; reject only duplicate code-label pairs.
    expect_false(anyDuplicated(paste(names(labels), labels, sep = "\r")) > 0)
    expect_true(all(nzchar(names(labels))))
  }
})

test_that("browsing uses current return columns and is case insensitive", {
  capture.output(lower <- suppressMessages(browse_ccs_labels("hiv")))
  capture.output(upper <- suppressMessages(browse_ccs_labels("HIV")))
  expect_equal(lower, upper)
  expect_named(lower, c("CCS", "Label"))
  expect_true("5" %in% lower$CCS)
  capture.output(all <- suppressMessages(browse_ccs_labels()))
  expect_equal(nrow(all), length(get_ccs_labels("ccs")))
  expect_message(none <- browse_ccs_labels("ZZZNONSENSEXYZ"), "No categories found")
  expect_null(none)
})

test_that("label resolution supports exact matches, vectors and aliases", {
  expect_identical(label_to_ccs("HIV infectn", partial_match = FALSE), "5")
  expect_identical(label_to_ccs("hiv"), label_to_ccs("HIV"))
  expect_identical(label_to_ccs("HIV", version = "icd9"), "5")
  labels <- get_ccs_labels("ccs")
  expect_setequal(label_to_ccs(unname(labels[c("1", "5")]), partial_match = FALSE), c("1", "5"))
  expect_warning(none <- label_to_ccs("ZZZNONSENSEXYZ"), "No category found")
  expect_length(none, 0)
})

test_that("format checks preserve code strings and report invalid formats", {
  expect_warning(result <- validate_icd9_codes(c(" 042 ", "V08", "07953", "BAD", "000000")), "invalid ICD-9")
  expect_identical(result$valid_codes, c("042", "V08", "07953"))
  expect_identical(result$invalid_codes, c("BAD", "000000"))
  expect_equal(c(result$n_valid, result$n_invalid), c(3, 2))
  expect_warning(result <- validate_icd10_codes(c(" B20 ", "Z21", "123")), "invalid ICD-10")
  expect_identical(result$valid_codes, c("B20", "Z21"))
  expect_identical(result$invalid_codes, "123")
  expect_equal(validate_icd9_codes(character())$n_valid, 0)
})

test_that("flag building supports categories, labels and direct code vectors", {
  from_code <- suppressMessages(build_ccs_flags(list(HIV = 5)))
  from_label <- suppressMessages(build_ccs_flags(list(HIV = "HIV infectn")))
  expect_setequal(from_code$HIV, ccs5_original)
  expect_identical(from_code, from_label)
  direct <- suppressMessages(build_ccs_flags(list(custom = c("042", "V08"))))
  expect_identical(direct, list(custom = c("042", "V08")))
  expect_warning(filtered <- suppressMessages(build_ccs_flags(list(custom = c("042", "INVALID")))), "invalid ICD-9")
  expect_identical(filtered, list(custom = "042"))
  unchecked <- suppressMessages(build_ccs_flags(list(custom = c("042", "INVALID")), validate = FALSE))
  expect_identical(unchecked$custom, c("042", "INVALID"))
  expect_error(build_ccs_flags(list(custom = TRUE)), "Invalid type")
})

test_that("malformed flag names cannot silently discard or replace a specification", {
  bad <- list(list(5), setNames(list(5, 2), c("HIV", "")),
              setNames(list(5), NA_character_), setNames(list(5), "  "),
              setNames(list(5, 2), c("condition", "condition")))
  for (spec in bad) {
    expect_error(build_ccs_flags(spec), "names|named list")
    expect_error(resolve_ccs_codes(ccs_codes = spec), "names|named list")
    expect_error(resolve_ccs_codes(ccsr_codes = spec), "names|named list")
    expect_error(merge_flag_specs(spec), "names|named list")
  }
  expect_error(build_ccs_flags(c(5, 2)), "named list")
  expect_error(resolve_ccs_codes(ccs_codes = "5"), "named list")
  expect_error(resolve_ccs_codes(ccsr_codes = 123), "named list")
})

test_that("malformed exclusion names cannot be silently ignored", {
  for (exclusions in list(list("042"), setNames(list("042"), ""),
                          setNames(list("042", "V08"), c("HIV", "HIV")))) {
    expect_error(resolve_ccs_codes(ccs_codes = list(HIV = 5), exclude_icd9 = exclusions), "names|named list")
    expect_error(resolve_ccs_codes(ccsr_codes = list(HIV = "INF006"), exclude_icd10 = exclusions), "names|named list")
  }
})

test_that("merge unions overlapping specifications without losing other flags", {
  a <- list(HIV = c("042", "V08"), custom = "07953")
  b <- list(HIV = c("V08", "79571"))
  expect_identical(merge_flag_specs(a, b), list(HIV = c("042", "V08", "79571"), custom = "07953"))
  expect_error(merge_flag_specs(a, b, allow_overlap = FALSE), "Duplicate flag")
  expect_identical(merge_flag_specs(), list())
  expect_identical(merge_flag_specs(list(), a), a)
})

test_that("resolution handles both ICD eras and excludes only requested codes", {
  full <- suppressMessages(resolve_ccs_codes(ccs_codes = list(HIV = 5), ccsr_codes = list(HIV = "INF006")))
  expect_setequal(full$dx_codes_9$HIV, ccs5_original)
  expect_setequal(full$dx_codes_10$HIV, ccsr_to_icd10("INF006"))
  exclude10 <- full$dx_codes_10$HIV[1]
  less <- suppressMessages(resolve_ccs_codes(ccs_codes = list(HIV = 5), ccsr_codes = list(HIV = "INF006"),
                     exclude_icd9 = list(HIV = "042"), exclude_icd10 = list(HIV = exclude10)))
  expect_setequal(less$dx_codes_9$HIV, setdiff(ccs5_original, "042"))
  expect_setequal(less$dx_codes_10$HIV, setdiff(full$dx_codes_10$HIV, exclude10))
  expect_error(suppressMessages(resolve_ccs_codes(ccs_codes = list(HIV = 5), exclude_icd9 = list(HIV = ccs5_original))), "resolved to zero")
  expect_identical(resolve_ccs_codes(), list(dx_codes_9 = list(), dx_codes_10 = list()))
  expect_identical(resolve_ccs_codes(ccs_codes = list(), ccsr_codes = list()), resolve_ccs_codes())
})
