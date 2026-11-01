# test-load_ascii.R
# Behavioral tests for the Stata-Do-driven fixed-width ASCII loader,
# using the bundled SYNTHETIC ASC fixtures (seeded random data; see
# data-raw provenance notes). No real NIS microdata is involved.

test_that("quarterly 2015 files load with YEAR = 2015, not NA", {
  do_path <- system.file(
    "extdata/load_programs_stata/StataLoad_NIS_2015Q1Q3_Severity.Do",
    package = "HCUPkit"
  )
  asc_path <- system.file("testdata/ASC/NIS_2015Q1Q3_Severity.ASC",
                          package = "HCUPkit")
  skip_if(do_path == "" || asc_path == "",
          "Bundled Do/ASC fixtures not available")

  out_dir <- file.path(tempdir(), "hcupkit_load_2015q")
  dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

  result <- suppressMessages(
    load_nis_data(do_path = do_path, asc_path = asc_path,
                  output_dir = out_dir, verbose = FALSE)
  )
  d <- fst::read_fst(result$data_path, as.data.table = TRUE)

  # The 2015 Q1-Q3 file is calendar year 2015; its rows must carry that
  # year, not NA from coercing the "2015Q1Q3" designation.
  expect_false(anyNA(d$YEAR))
  expect_true(all(d$YEAR == 2015L))
  expect_identical(result$year, 2015L)

  # The quarterly designation is preserved in the output filename so the
  # Q1-Q3 (ICD-9) and Q4 (ICD-10) eras stay distinct on disk.
  expect_match(basename(result$data_path), "2015Q1Q3", ignore.case = TRUE)
})

test_that("annual files load with the correct integer YEAR", {
  do_path <- system.file(
    "extdata/load_programs_stata/StataLoad_NIS_2019_Core_V2.Do",
    package = "HCUPkit"
  )
  asc_path <- system.file("testdata/ASC/NIS_2019_Core.ASC",
                          package = "HCUPkit")
  skip_if(do_path == "" || asc_path == "",
          "Bundled Do/ASC fixtures not available")

  out_dir <- file.path(tempdir(), "hcupkit_load_2019")
  dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

  result <- suppressMessages(
    load_nis_data(do_path = do_path, asc_path = asc_path,
                  output_dir = out_dir, verbose = FALSE)
  )
  d <- fst::read_fst(result$data_path, as.data.table = TRUE)

  expect_true(all(d$YEAR == 2019L))
  expect_identical(result$year, 2019L)
  expect_gt(nrow(d), 0)
})

test_that("read_nis_fst restores variable labels from bundled schemas", {
  skip_if_not_installed("yaml")

  do_path <- system.file(
    "extdata/load_programs_stata/StataLoad_NIS_2019_Core_V2.Do",
    package = "HCUPkit"
  )
  asc_path <- system.file("testdata/ASC/NIS_2019_Core.ASC",
                          package = "HCUPkit")
  skip_if(do_path == "" || asc_path == "",
          "Bundled Do/ASC fixtures not available")

  out_dir <- file.path(tempdir(), "hcupkit_labels")
  dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

  result <- suppressMessages(
    load_nis_data(do_path = do_path, asc_path = asc_path,
                  output_dir = out_dir, verbose = FALSE)
  )

  d <- suppressMessages(
    read_nis_fst(result$data_path, restore_labels = TRUE, verbose = FALSE)
  )

  # The per-year schema shipped in inst/extdata/schemas/ carries the HCUP
  # variable labels; restoration must actually find it in an installed copy.
  age_label <- attr(d$AGE, "label")
  expect_false(is.null(age_label))
  expect_gt(nchar(age_label), 0)
})
