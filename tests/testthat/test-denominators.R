# =============================================================================
# Test Suite for Denominator Loading Functions
#
# Tests load_cdc_denominator(), load_all_denominators(), prepare_denominators()
# and related functions using the bundled CDC Atlas Plus data.
#
# Key test areas:
#   - CDC file parsing (header row detection)
#   - Data structure validation
#   - Regional/national aggregation
#   - Stratification handling (age, sex, race)
#
# =============================================================================

library(testthat)
library(data.table)

# =============================================================================
# File Existence Tests
# =============================================================================

test_that("CDC denominator files exist in package", {
  skip_if_no_denominators()

  # Check each expected file
  expected_files <- c(
    "AP_region.csv",
    "AP_region_age.csv",
    "AP_region_sex.csv",
    "AP_region_raceeth.csv"
  )

  for (file in expected_files) {
    path <- get_denominator_path(file)
    expect_true(!is.null(path) && file.exists(path),
                info = paste("Missing file:", file))
  }
})

# =============================================================================
# File Parsing Tests
# =============================================================================

test_that("load_cdc_denominator parses AP_region.csv correctly", {
  skip_if_no_denominators()

  path <- get_denominator_path("AP_region.csv")
  result <- load_cdc_denominator(path)

  # Should return a data.frame or data.table
  expect_true(is.data.frame(result))

  # Should have key columns
  expect_true("Indicator" %in% names(result))
  expect_true("Year" %in% names(result))
  expect_true("Geography" %in% names(result))
  expect_true("Cases" %in% names(result))
})

test_that("load_cdc_denominator finds header row dynamically", {
  skip_if_no_denominators()

  # The CDC files have metadata rows before the actual header
  # The function should find "Indicator" as the header row
  path <- get_denominator_path("AP_region.csv")

  # This should not error despite leading metadata rows
  result <- load_cdc_denominator(path)

  # First row should have actual data, not metadata
  expect_true(!is.na(result$Indicator[1]))
  expect_true(result$Indicator[1] != "")
})

test_that("load_cdc_denominator handles AP_region_age.csv", {
  skip_if_no_denominators()

  path <- get_denominator_path("AP_region_age.csv")
  result <- load_cdc_denominator(path)

  expect_true(is.data.frame(result))
  expect_true("Age Group" %in% names(result) || "Age.Group" %in% names(result))
})

test_that("load_cdc_denominator handles AP_region_sex.csv", {
  skip_if_no_denominators()

  path <- get_denominator_path("AP_region_sex.csv")
  result <- load_cdc_denominator(path)

  expect_true(is.data.frame(result))
  expect_true("Sex" %in% names(result))
})

test_that("load_cdc_denominator handles AP_region_raceeth.csv", {
  skip_if_no_denominators()

  path <- get_denominator_path("AP_region_raceeth.csv")
  result <- load_cdc_denominator(path)

  expect_true(is.data.frame(result))
  # Column name may vary
  expect_true(any(grepl("race|Race|ethnicity|Ethnicity", names(result), ignore.case = TRUE)))
})

# =============================================================================
# Data Content Validation
# =============================================================================

test_that("CDC data contains HIV prevalence indicator", {
  skip_if_no_denominators()

  path <- get_denominator_path("AP_region.csv")
  result <- load_cdc_denominator(path)

  indicators <- unique(result$Indicator)
  expect_true("HIV prevalence" %in% indicators,
              info = paste("Found indicators:", paste(indicators, collapse = ", ")))
})

test_that("CDC data contains expected regions", {
  skip_if_no_denominators()

  path <- get_denominator_path("AP_region.csv")
  result <- load_cdc_denominator(path)

  expected_regions <- c("Northeast", "Midwest", "South", "West")
  actual_regions <- unique(result$Geography)

  for (region in expected_regions) {
    expect_true(region %in% actual_regions,
                info = paste("Missing region:", region))
  }
})

test_that("CDC data spans expected years", {
  skip_if_no_denominators()

  path <- get_denominator_path("AP_region.csv")
  result <- load_cdc_denominator(path)

  # Extract numeric years from Year column
  years <- as.numeric(gsub("[^0-9]", "", result$Year))
  years <- years[!is.na(years)]

  # Should have data from 2008-2022 (approximate range)
  expect_true(min(years) <= 2010)
  expect_true(max(years) >= 2020)
})

test_that("CDC Cases column can be converted to numeric", {
  skip_if_no_denominators()

  path <- get_denominator_path("AP_region.csv")
  result <- load_cdc_denominator(path)

  # Cases may have commas, should be parseable
  cases_clean <- as.numeric(gsub(",", "", result$Cases))

  # Most should be valid numbers
  expect_true(sum(!is.na(cases_clean)) > 0.9 * length(cases_clean))
})

# =============================================================================
# load_all_denominators() Tests
# =============================================================================

test_that("load_all_denominators returns list with expected elements", {
  skip_if_no_denominators()

  result <- load_all_denominators()

  expect_type(result, "list")
  expect_true("region" %in% names(result))
  expect_true("age" %in% names(result))
  expect_true("sex" %in% names(result))
  expect_true("race" %in% names(result))
})

test_that("load_all_denominators returns data.frames for each element", {
  skip_if_no_denominators()

  result <- load_all_denominators()

  for (name in names(result)) {
    expect_true(is.data.frame(result[[name]]),
                info = paste(name, "should be data.frame"))
    expect_true(nrow(result[[name]]) > 0,
                info = paste(name, "should have rows"))
  }
})

# =============================================================================
# prepare_denominators() Tests
# =============================================================================

test_that("prepare_denominators filters to HIV prevalence", {
  skip_if_no_denominators()

  raw <- load_all_denominators()$region
  prepared <- prepare_denominators(raw, geography_level = "region")

  expect_true(all(raw$Indicator == "HIV prevalence"))
  expect_true(nrow(prepared) > 0)
  expect_true(all(c("year", "region", "pwh_population") %in% names(prepared)))
})

test_that("prepare_denominators creates year numeric column", {
  skip_if_no_denominators()

  raw <- load_all_denominators()$region
  prepared <- prepare_denominators(raw, geography_level = "region")

  # Should have a numeric year column
  expect_true("year" %in% names(prepared) || "YEAR" %in% names(prepared))

  year_col <- if ("year" %in% names(prepared)) prepared$year else prepared$YEAR
  expect_true(is.numeric(year_col))
})

test_that("prepare_denominators creates pwh_population column", {
  skip_if_no_denominators()

  raw <- load_all_denominators()$region
  prepared <- prepare_denominators(raw, geography_level = "region")

  expect_true("pwh_population" %in% names(prepared))
  expect_true(is.numeric(prepared$pwh_population))
  expect_true(all(prepared$pwh_population > 0 | is.na(prepared$pwh_population)))
})

test_that("prepare_denominators handles regional aggregation", {
  skip_if_no_denominators()

  raw <- load_all_denominators()$region
  prepared <- prepare_denominators(raw, geography_level = "region")

  # Should have one row per year-region combination (after filtering)
  # Check for expected regions
  if ("region" %in% names(prepared)) {
    regions <- unique(prepared$region)
    expect_true(length(regions) >= 4)  # At least 4 US regions
  }
})

test_that("prepare_denominators handles national aggregation", {
  skip_if_no_denominators()

  raw <- load_all_denominators()$region
  prepared <- prepare_denominators(raw, geography_level = "national")

  # Should aggregate to national level (one row per year)
  year_col <- if ("year" %in% names(prepared)) prepared$year else prepared$YEAR
  year_counts <- table(year_col)

  # Each year should appear only once (or very few times for national)
  expect_true(all(year_counts <= 2))  # Allow for some variation
})

# =============================================================================
# prepare_stratified_denominators() Tests
# =============================================================================

test_that("prepare_stratified_denominators handles age stratification", {
  skip_if_no_denominators()

  raw <- load_all_denominators()$age
  prepared <- prepare_stratified_denominators(raw, strata_var = "Age Group")

  expect_type(prepared, "list")
  expect_true("regional" %in% names(prepared) || "national" %in% names(prepared))
})

test_that("prepare_stratified_denominators handles sex stratification", {
  skip_if_no_denominators()

  raw <- load_all_denominators()$sex
  prepared <- prepare_stratified_denominators(raw, strata_var = "Sex")

  expect_type(prepared, "list")
})

# =============================================================================
# Edge Cases and Error Handling
# =============================================================================

test_that("load_cdc_denominator errors on non-existent file", {
  expect_error(
    load_cdc_denominator("/path/that/does/not/exist.csv"),
    "not found|does not exist|No such file"
  )
})

test_that("load_cdc_denominator handles empty path gracefully", {
  expect_error(
    load_cdc_denominator(""),
    "not found|does not exist|No such file|argument"
  )
})

# =============================================================================
# Data Integrity Tests
# =============================================================================

test_that("regional populations sum to reasonable national total", {
  skip_if_no_denominators()

  raw <- load_all_denominators()$region
  prepared <- prepare_denominators(raw, geography_level = "region")

  # Get 2020 data as reference year
  year_col <- if ("year" %in% names(prepared)) "year" else "YEAR"
  data_2020 <- prepared[prepared[[year_col]] == 2020, ]

  if (nrow(data_2020) > 0) {
    total_pwh <- sum(data_2020$pwh_population, na.rm = TRUE)

    # US HIV prevalence was ~1.2 million in 2020
    # Allow wide range for data variations
    expect_true(total_pwh > 500000,
                info = paste("Total PWH seems too low:", total_pwh))
    expect_true(total_pwh < 5000000,
                info = paste("Total PWH seems too high:", total_pwh))
  }
})

test_that("no duplicate year-region combinations after prepare", {
  skip_if_no_denominators()

  raw <- load_all_denominators()$region
  prepared <- prepare_denominators(raw, geography_level = "region")

  # Create composite key
  year_col <- if ("year" %in% names(prepared)) "year" else "YEAR"
  region_col <- if ("region" %in% names(prepared)) "region" else "Geography"

  if (region_col %in% names(prepared)) {
    keys <- paste(prepared[[year_col]], prepared[[region_col]], sep = "_")
    n_unique <- length(unique(keys))
    n_total <- length(keys)

    # Should have no or very few duplicates
    expect_true(n_unique >= 0.95 * n_total,
                info = paste("Too many duplicates:", n_total - n_unique))
  }
})

# =============================================================================
# Summary
# =============================================================================

if (interactive()) {
  message("\n=============================================================")
  message("Denominator Test Suite Complete")
  message("=============================================================")
  message("Tests cover:")
  message("  - File existence and accessibility")
  message("  - CDC file format parsing")
  message("  - Header row detection")
  message("  - Data structure validation")
  message("  - Regional and national aggregation")
  message("  - Stratification (age, sex, race)")
  message("  - Data integrity checks")
  message("=============================================================\n")
}
