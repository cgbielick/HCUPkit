# =============================================================================
# CDC Denominator Functions
#
# Functions for loading and processing CDC Atlas Plus denominator data
# for calculating population-based rates among people with HIV (PWH).
#
# Key Features:
#   - Robust header detection (CDC files have multi-line headers)
#   - Cleaning of comma-separated numbers
#   - Year string parsing ("2020 (COVID-19 Pandemic)" -> 2020)
#   - Regional/national aggregation
#   - Quarterly interpolation from annual data
#
# =============================================================================

#' Load CDC Atlas Plus Denominator File
#'
#' Loads and cleans CDC denominator files with robust header detection.
#' CDC files contain metadata rows before the actual data, so this function
#' dynamically finds the header row starting with "Indicator".
#'
#' @param file_path Character. Path to CDC CSV file
#' @param indicator Character. Which indicator to filter (default: "HIV prevalence")
#' @param clean_numbers Logical. Remove commas from case counts (default: TRUE)
#' @param clean_year Logical. Extract numeric year from strings (default: TRUE)
#' @return data.table with cleaned denominator data
#'
#' @details
#' CDC Atlas Plus files have this structure:
#' - Line 1-N: Metadata (notes, citation, etc.)
#' - Line N+1: Header row starting with "Indicator"
#' - Line N+2+: Data rows
#'
#' The function:
#' 1. Finds the "Indicator" row dynamically
#' 2. Reads CSV starting from that row
#' 3. Filters to specified indicator
#' 4. Cleans numbers (removes commas: "134,771" -> 134771)
#' 5. Extracts year from complex strings ("2020 (COVID-19 Pandemic)" -> 2020)
#'
#' @examples
#' \dontrun{
#' # Load regional HIV prevalence
#' denom <- load_cdc_denominator(
#'   file_path = "inst/extdata/denominators/AP_region.csv",
#'   indicator = "HIV prevalence"
#' )
#'
#' # Load age-stratified data without year cleaning
#' denom_age <- load_cdc_denominator(
#'   file_path = "inst/extdata/denominators/AP_region_age.csv",
#'   clean_year = FALSE
#' )
#' }
#'
#' @export
#' @importFrom data.table fread setDT := setnames CJ setorder
load_cdc_denominator <- function(file_path,
                                  indicator = "HIV prevalence",
                                  clean_numbers = TRUE,
                                  clean_year = TRUE) {

  # Validate file exists
  if (!file.exists(file_path)) {
    stop("CDC denominator file not found: ", file_path)
  }

  # Read all lines to find header
  lines <- readLines(file_path, warn = FALSE)

  # Find row starting with "Indicator"
  header_index <- which(startsWith(lines, "Indicator"))

  if (length(header_index) == 0) {
    stop(
      "Could not find header row (starting with 'Indicator') in file: ",
      basename(file_path),
      "\n\nExpected CDC Atlas Plus format with 'Indicator' column."
    )
  }

  # Read CSV starting from header row
  denom_data <- data.table::fread(file_path, skip = header_index[1] - 1, header = TRUE)

  # Filter to specified indicator
  if (!indicator %in% denom_data$Indicator) {
    available <- unique(denom_data$Indicator)
    stop(
      "Indicator '", indicator, "' not found in file.\n",
      "Available indicators: ", paste(available, collapse = ", ")
    )
  }

  denom_data <- denom_data[Indicator == indicator]

  # Clean numbers: remove commas from Cases column and handle CDC suppression labels
  if (clean_numbers && "Cases" %in% names(denom_data)) {
    cleaned_cases <- trimws(gsub(",", "", as.character(denom_data$Cases)))
    cleaned_cases[!grepl("^-?[0-9]+(\\.[0-9]+)?$", cleaned_cases)] <- NA_character_
    denom_data[, Cases := as.numeric(cleaned_cases)]
  }

  # Clean year: extract numeric year from strings like "2020 (COVID-19 Pandemic)"
  if (clean_year && "Year" %in% names(denom_data)) {
    denom_data[, year_numeric := as.numeric(stringr::str_extract(Year, "\\d{4}"))]

    # Check for failed extractions
    if (any(is.na(denom_data$year_numeric))) {
      failed <- unique(denom_data$Year[is.na(denom_data$year_numeric)])
      warning(
        "Could not extract year from: ", paste(failed, collapse = ", "),
        "\nThese rows will have NA in year_numeric column."
      )
    }
  }

  return(denom_data)
}


#' Load All CDC Denominator Files
#'
#' Convenience wrapper to load multiple CDC stratification files at once.
#'
#' @param denominator_dir Character. Directory containing CDC files
#'   (default: inst/extdata/denominators in HCUPkit package)
#' @param files Named character vector. File mappings
#'   (default: region, age, race, sex files)
#' @param indicator Character. Indicator to filter (default: "HIV prevalence")
#' @return Named list of data.tables, one per file
#'
#' @details
#' Default files loaded:
#' - region: AP_region.csv (regional + national totals)
#' - age: AP_region_age.csv (regional x age group)
#' - race: AP_region_raceeth.csv (regional x race/ethnicity)
#' - sex: AP_region_sex.csv (regional x sex)
#'
#' Each data.table includes cleaned year_numeric and Cases columns.
#'
#' @examples
#' \dontrun{
#' # Load all default files
#' denoms <- load_all_denominators()
#'
#' # Access specific denominator
#' regional <- denoms$region
#' by_age <- denoms$age
#'
#' # Load only specific files
#' denoms <- load_all_denominators(
#'   files = c(region = "AP_region.csv", age = "AP_region_age.csv")
#' )
#' }
#'
#' @export
load_all_denominators <- function(
  denominator_dir = system.file("extdata/denominators", package = "HCUPkit"),
  files = c(
    region = "AP_region.csv",
    age = "AP_region_age.csv",
    race = "AP_region_raceeth.csv",
    sex = "AP_region_sex.csv"
  ),
  indicator = "HIV prevalence"
) {

  # Validate directory exists
  if (!dir.exists(denominator_dir)) {
    stop(
      "Denominator directory not found: ", denominator_dir,
      "\n\nMake sure CDC Atlas Plus files are in inst/extdata/denominators/"
    )
  }

  denominators <- list()

  for (name in names(files)) {
    file_path <- file.path(denominator_dir, files[name])

    if (!file.exists(file_path)) {
      warning("File not found: ", files[name], ". Skipping.")
      next
    }

    message("Loading: ", files[name])

    denominators[[name]] <- load_cdc_denominator(
      file_path = file_path,
      indicator = indicator,
      clean_numbers = TRUE,
      clean_year = TRUE
    )

    message("  -> ", nrow(denominators[[name]]), " rows loaded")
  }

  if (length(denominators) == 0) {
    stop("No denominator files could be loaded. Check file paths.")
  }

  return(denominators)
}


#' Prepare Denominators for Rate Calculations
#'
#' Processes raw CDC data for regional and/or national rate calculations.
#' Regional totals are summed to create national totals (more accurate than
#' using the "United States" row, which may have different methodology).
#'
#' @param denom_data data.table from load_cdc_denominator()
#' @param geography_level Character. "region", "national", or "both" (default: "both")
#' @param year_range Numeric vector. Years to include (default: NULL = all years)
#' @return List with regional and/or national denominator tables
#'
#' @details
#' Output structure:
#' - regional: data.table with columns (year, region, pwh_population)
#' - national: data.table with columns (year, pwh_population)
#'
#' Region names are standardized to match NIS REGION factor levels:
#' - "Northeast", "Midwest", "South", "West"
#'
#' National total is calculated by summing regional values (excludes
#' "United States" row to ensure consistency).
#'
#' @examples
#' \dontrun{
#' # Load and prepare regional + national denominators
#' denom <- load_cdc_denominator("inst/extdata/denominators/AP_region.csv")
#' prepared <- prepare_denominators(denom, geography_level = "both")
#'
#' # Use for rate calculation
#' regional_rates <- calculate_annual_rates(
#'   numerator_data = summaries,
#'   denominator_data = prepared$regional,
#'   strata_vars = c("YEAR", "REGION")
#' )
#' }
#'
#' @export
prepare_denominators <- function(denom_data,
                                  geography_level = "both",
                                  year_range = NULL) {

  # Validate geography_level
  valid_levels <- c("region", "national", "both")
  if (!geography_level %in% valid_levels) {
    stop(
      "geography_level must be one of: ",
      paste(valid_levels, collapse = ", ")
    )
  }

  # Ensure data.table
  if (!inherits(denom_data, "data.table")) {
    denom_data <- as.data.table(denom_data)
  }

  # Validate required columns
  required_cols <- c("year_numeric", "Geography", "Cases")
  missing_cols <- setdiff(required_cols, names(denom_data))
  if (length(missing_cols) > 0) {
    stop(
      "Required columns missing: ", paste(missing_cols, collapse = ", "),
      "\n\nRun load_cdc_denominator() first to ensure proper column names."
    )
  }

  # Filter to year range if specified
  if (!is.null(year_range)) {
    denom_data <- denom_data[year_numeric %in% year_range]

    if (nrow(denom_data) == 0) {
      stop("No data remaining after filtering to years: ",
           paste(year_range, collapse = ", "))
    }
  }

  result <- list()

  # --- Regional Denominators ---
  if (geography_level %in% c("region", "both")) {
    # Exclude national total row
    regional_data <- denom_data[Geography != "United States"]

    # Standardize column names
    result$regional <- regional_data[, .(
      year = year_numeric,
      region = Geography,
      pwh_population = Cases
    )]

    # Remove any NA populations
    result$regional <- result$regional[!is.na(pwh_population)]
  }

  # --- National Denominators ---
  if (geography_level %in% c("national", "both")) {
    # Sum regions to get national total (more accurate than "United States" row)
    national_data <- denom_data[Geography != "United States"]

    result$national <- national_data[, .(
      pwh_population = sum(Cases, na.rm = TRUE)
    ), by = year_numeric]

    setnames(result$national, "year_numeric", "year")

    # Remove any NA populations
    result$national <- result$national[!is.na(pwh_population)]
  }

  # Return single data.table if only one geography level requested
  if (geography_level == "region") {
    return(result$regional)
  } else if (geography_level == "national") {
    return(result$national)
  } else {
    return(result)
  }
}


#' Interpolate Quarterly Denominators from Annual Data
#'
#' @description
#' `r lifecycle::badge("experimental")`
#'
#' Uses spline or linear interpolation to estimate quarterly PWH populations
#' from annual CDC data. **This is ONLY needed for quarterly rate calculations.**
#'
#' CDC Atlas Plus provides ANNUAL denominators (one value per year).
#' NIS provides QUARTERLY discharge data (YEAR + DQTR variables).
#' To calculate quarterly rates, you must interpolate the annual CDC data
#' to estimate Q1, Q2, Q3, Q4 values for each year.
#'
#' **For annual rate calculations, you do NOT need this function** - just join
#' year-to-year directly using calculate_annual_rates().
#'
#' @param annual_data data.table with annual denominators
#' @param year_col Character. Name of year column (default: "year")
#' @param value_col Character. Name of population column (default: "pwh_population")
#' @param method Character. "spline" (default) or "linear"
#' @return data.table with quarterly values (columns: year, quarter, time, quarterly_value)
#'
#' @details
#' Interpolation methods:
#' - "spline": Uses smooth.spline() with cross-validation (recommended for >=3 years)
#' - "linear": Uses linear interpolation (fallback for <3 years)
#'
#' Time encoding: year + (quarter - 1) / 4
#' - 2020 Q1 = 2020.00
#' - 2020 Q2 = 2020.25
#' - 2020 Q3 = 2020.50
#' - 2020 Q4 = 2020.75
#'
#' All interpolated values are forced to be non-negative.
#'
#' @examples
#' \dontrun{
#' # Load annual denominators
#' denom <- prepare_denominators(
#'   load_cdc_denominator("inst/extdata/denominators/AP_region.csv"),
#'   geography_level = "national"
#' )
#'
#' # Interpolate to quarterly
#' quarterly_denom <- interpolate_quarterly_denominators(
#'   annual_data = denom,
#'   value_col = "pwh_population"
#' )
#'
#' # Use for quarterly rate calculation
#' quarterly_rates <- calculate_quarterly_rates(
#'   quarterly_summaries = summaries,
#'   quarterly_denominators = quarterly_denom
#' )
#' }
#'
#' @export
#' @importFrom stats smooth.spline
interpolate_quarterly_denominators <- function(annual_data,
                                                year_col = "year",
                                                value_col = "pwh_population",
                                                method = "spline") {

  # Validate method
  valid_methods <- c("spline", "linear")
  if (!method %in% valid_methods) {
    stop("method must be 'spline' or 'linear'")
  }

  # Ensure data.table
  if (!inherits(annual_data, "data.table")) {
    annual_data <- as.data.table(annual_data)
  }

  # Validate columns exist
  if (!year_col %in% names(annual_data)) {
    stop("Year column '", year_col, "' not found in data")
  }
  if (!value_col %in% names(annual_data)) {
    stop("Value column '", value_col, "' not found in data")
  }

  # Extract years and remove NAs
  annual_clean <- annual_data[!is.na(get(year_col)) & !is.na(get(value_col))]

  if (nrow(annual_clean) == 0) {
    stop("No valid data after removing NAs from ", year_col, " and ", value_col)
  }

  # Get year range
  years <- sort(unique(annual_clean[[year_col]]))
  min_year <- min(years)
  max_year <- max(years)

  message("Interpolating quarterly values for years ", min_year, "-", max_year)

  # Create quarterly grid
  quarters <- CJ(
    year = min_year:max_year,
    quarter = 1:4
  )
  quarters[, time := year + (quarter - 1) / 4]
  setorder(quarters, time)

  # Choose interpolation method
  if (method == "spline" && length(years) >= 4) {
    # Smooth spline with cross-validation (needs >=4 points)
    spline_fit <- smooth.spline(
      x = annual_clean[[year_col]],
      y = annual_clean[[value_col]],
      cv = TRUE
    )

    quarters[, interpolated := predict(spline_fit, time)$y]
    message("  Using smooth spline interpolation (CV lambda = ",
            round(spline_fit$lambda, 6), ")")

  } else {
    # Linear interpolation (fallback or user request)
    # rule=2: extend flat at boundary rather than returning NA for out-of-range quarters
    quarters[, interpolated := approx(
      x = annual_clean[[year_col]],
      y = annual_clean[[value_col]],
      xout = time,
      rule = 2
    )$y]

    if (method == "spline") {
      message("  Using linear interpolation (insufficient data for spline, n = ",
              length(years), ")")
    } else {
      message("  Using linear interpolation")
    }
  }

  # Force non-negative values
  quarters[, quarterly_value := pmax(0, interpolated)]

  # Return cleaned quarterly data
  result <- quarters[, .(year, quarter, time, quarterly_value)]

  message("  Created ", nrow(result), " quarterly values")

  return(result)
}


#' Prepare Stratified Denominators for Demographic Analyses
#'
#' Processes demographic-stratified CDC data (age, race, sex) for rate calculations.
#' Handles the different column structures in stratified vs. unstratified files.
#'
#' @param denom_data data.table from load_cdc_denominator() with demographic strata
#' @param strata_var Character. Name of stratification variable in the data
#'   (e.g., "Age Group", "Race/Ethnicity", "Sex")
#' @param geography_level Character. "region", "national", or "both" (default: "both")
#' @param year_range Numeric vector. Years to include (default: NULL = all years)
#' @return List with regional and/or national stratified denominator tables
#'
#' @details
#' This function handles CDC files with demographic stratification:
#' - AP_region_age.csv has "Age Group" column (13-24, 25-34, 35-44, 45-54, 55-64, 65+)
#' - AP_region_raceeth.csv has "Race/Ethnicity" column
#' - AP_region_sex.csv has "Sex" column (Male, Female)
#'
#' Output structure for regional:
#' - data.table with columns (year, region, `strata_var`, pwh_population)
#'
#' Output structure for national:
#' - data.table with columns (year, `strata_var`, pwh_population)
#' - National totals are calculated by summing across regions
#'
#' @examples
#' \dontrun{
#' # Load age-stratified data
#' age_denom <- load_cdc_denominator(
#'   "inst/extdata/denominators/AP_region_age.csv"
#' )
#'
#' # Prepare for rate calculation
#' age_prepared <- prepare_stratified_denominators(
#'   denom_data = age_denom,
#'   strata_var = "Age Group",
#'   geography_level = "both"
#' )
#'
#' # Use for stratified rate calculation
#' age_rates <- calculate_annual_rates(
#'   numerator_data = summaries_by_age,
#'   denominator_data = age_prepared$regional,
#'   strata_vars = c("YEAR", "REGION", "AGE_grp")
#' )
#' }
#'
#' @export
prepare_stratified_denominators <- function(denom_data,
                                             strata_var,
                                             geography_level = "both",
                                             year_range = NULL) {

  # Validate geography_level
  valid_levels <- c("region", "national", "both")
  if (!geography_level %in% valid_levels) {
    stop(
      "geography_level must be one of: ",
      paste(valid_levels, collapse = ", ")
    )
  }

  # Ensure data.table
  if (!inherits(denom_data, "data.table")) {
    denom_data <- as.data.table(denom_data)
  }

  # Validate required columns
  required_cols <- c("year_numeric", "Geography", "Cases", strata_var)
  missing_cols <- setdiff(required_cols, names(denom_data))
  if (length(missing_cols) > 0) {
    stop(
      "Required columns missing: ", paste(missing_cols, collapse = ", "),
      "\n\nAvailable columns: ", paste(names(denom_data), collapse = ", "),
      "\n\nRun load_cdc_denominator() first."
    )
  }

  # Filter to year range if specified
  if (!is.null(year_range)) {
    denom_data <- denom_data[year_numeric %in% year_range]

    if (nrow(denom_data) == 0) {
      stop("No data remaining after filtering to years: ",
           paste(year_range, collapse = ", "))
    }
  }

  result <- list()

  # Standardize column name for stratification variable
  strata_col_clean <- gsub("[^A-Za-z0-9]", "_", strata_var)  # Clean for column names

  # --- Regional Stratified Denominators ---
  if (geography_level %in% c("region", "both")) {
    # Exclude national total row
    regional_data <- denom_data[Geography != "United States"]

    # Create standardized column structure
    # Using data.table syntax to preserve column names with spaces
    result$regional <- data.table(
      year = regional_data$year_numeric,
      region = regional_data$Geography,
      strata = regional_data[[strata_var]],
      pwh_population = regional_data$Cases
    )

    # Rename strata column to match input
    setnames(result$regional, "strata", strata_col_clean)

    # Remove any NA populations
    result$regional <- result$regional[!is.na(pwh_population)]

    message("Regional stratified denominators: ", nrow(result$regional), " rows")
    message("  Strata levels: ", paste(unique(result$regional[[strata_col_clean]]), collapse = ", "))
  }

  # --- National Stratified Denominators ---
  if (geography_level %in% c("national", "both")) {
    # Sum across regions for each year x strata combination
    national_data <- denom_data[Geography != "United States"]

    # Use data.table syntax for grouped aggregation
    result$national <- national_data[, .(
      pwh_population = sum(Cases, na.rm = TRUE)
    ), by = .(year_numeric, strata = get(strata_var))]

    # Rename columns
    setnames(result$national, "year_numeric", "year")
    setnames(result$national, "strata", strata_col_clean)

    # Remove any NA populations
    result$national <- result$national[!is.na(pwh_population)]

    message("National stratified denominators: ", nrow(result$national), " rows")
  }

  # Return single data.table if only one geography level requested
  if (geography_level == "region") {
    return(result$regional)
  } else if (geography_level == "national") {
    return(result$national)
  } else {
    return(result)
  }
}
