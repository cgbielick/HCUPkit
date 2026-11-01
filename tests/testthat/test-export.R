# test-export.R
# Tests for export functions in nis_export.R

# =============================================================================
# TESTS: export_table() - CSV
# =============================================================================

test_that("export_table creates CSV file", {
  df <- data.frame(x = 1:5, y = letters[1:5])
  tmp <- tempfile(fileext = ".csv")
  on.exit(unlink(tmp), add = TRUE)

  result <- suppressMessages(export_table(df, tmp))

  expect_true(file.exists(tmp))
  expect_equal(result, tmp)

  # Read back and verify
  read_back <- utils::read.csv(tmp)
  expect_equal(nrow(read_back), 5)
  expect_equal(names(read_back), c("x", "y"))
})

# =============================================================================
# TESTS: export_table() - HTML
# =============================================================================

test_that("export_table creates HTML file from data.frame", {
  df <- data.frame(x = 1:3, y = c("a", "b", "c"))
  tmp <- tempfile(fileext = ".html")
  on.exit(unlink(tmp), add = TRUE)

  result <- suppressMessages(export_table(df, tmp))

  expect_true(file.exists(tmp))
  content <- readLines(tmp)
  expect_true(any(grepl("<table>", content)) || any(grepl("gt_table", content)))
})

# =============================================================================
# TESTS: export_table() - Format detection
# =============================================================================

test_that("export_table detects format from extension", {
  df <- data.frame(x = 1:3)

  # CSV
  tmp_csv <- tempfile(fileext = ".csv")
  on.exit(unlink(tmp_csv), add = TRUE)
  suppressMessages(export_table(df, tmp_csv))
  expect_true(file.exists(tmp_csv))

  # HTML
  tmp_html <- tempfile(fileext = ".html")
  on.exit(unlink(tmp_html), add = TRUE)
  suppressMessages(export_table(df, tmp_html))
  expect_true(file.exists(tmp_html))
})

test_that("export_table errors on unsupported format", {
  df <- data.frame(x = 1:3)
  tmp <- tempfile(fileext = ".xyz")

  expect_error(
    suppressMessages(export_table(df, tmp)),
    "Unsupported file format"
  )
})

# =============================================================================
# TESTS: export_table() - Overwrite protection
# =============================================================================

test_that("export_table respects overwrite = FALSE", {
  df <- data.frame(x = 1:3)
  tmp <- tempfile(fileext = ".csv")
  on.exit(unlink(tmp), add = TRUE)

  # Create the file first
  suppressMessages(export_table(df, tmp))
  expect_true(file.exists(tmp))

  # Should error when overwrite = FALSE
  expect_error(
    export_table(df, tmp, overwrite = FALSE),
    "File already exists"
  )

  # Should succeed when overwrite = TRUE (default)
  suppressMessages(export_table(df, tmp, overwrite = TRUE))
  expect_true(file.exists(tmp))
})

# =============================================================================
# TESTS: export_table() - DOCX (skip if flextable not available)
# =============================================================================

test_that("export_table creates DOCX from data.frame", {
  skip_if_not_installed("flextable")

  df <- data.frame(x = 1:3, y = c("a", "b", "c"))
  tmp <- tempfile(fileext = ".docx")
  on.exit(unlink(tmp), add = TRUE)

  result <- suppressMessages(export_table(df, tmp))

  expect_true(file.exists(tmp))
  expect_equal(result, tmp)
})

# =============================================================================
# TESTS: export_table() - XLSX (skip if writexl not available)
# =============================================================================

test_that("export_table creates XLSX from data.frame", {
  skip_if_not_installed("writexl")

  df <- data.frame(x = 1:3, y = c("a", "b", "c"))
  tmp <- tempfile(fileext = ".xlsx")
  on.exit(unlink(tmp), add = TRUE)

  result <- suppressMessages(export_table(df, tmp))

  expect_true(file.exists(tmp))
  expect_equal(result, tmp)
})

# =============================================================================
# TESTS: export_plot()
# =============================================================================

test_that("export_plot creates PNG from ggplot", {
  skip_if_not_installed("ggplot2")

  p <- ggplot2::ggplot(data.frame(x = 1:10, y = 1:10),
                        ggplot2::aes(x, y)) +
    ggplot2::geom_point()

  tmp <- tempfile(fileext = ".png")
  on.exit(unlink(tmp), add = TRUE)

  result <- suppressMessages(export_plot(p, tmp))

  expect_true(file.exists(tmp))
  expect_equal(result, tmp)
})

test_that("export_plot errors on non-ggplot input", {
  expect_error(
    export_plot("not a plot", tempfile(fileext = ".png")),
    "ggplot2 object"
  )
})

# =============================================================================
# TESTS: Directory creation
# =============================================================================

test_that("export_table creates parent directory if needed", {
  df <- data.frame(x = 1:3)
  tmp_dir <- file.path(tempdir(), paste0("test_export_", Sys.getpid()))
  tmp <- file.path(tmp_dir, "output.csv")
  on.exit(unlink(tmp_dir, recursive = TRUE), add = TRUE)

  suppressMessages(export_table(df, tmp))

  expect_true(dir.exists(tmp_dir))
  expect_true(file.exists(tmp))
})
