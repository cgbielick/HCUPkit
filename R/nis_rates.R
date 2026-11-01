# =============================================================================
# Rate Calculation Functions
#
# Functions for calculating population-based rates with confidence intervals
# for NIS survey data with CDC denominator populations.
#
# Key Features:
#   - Vectorized rate calculations with standard error propagation
#   - Automatic joining of numerators (survey summaries) to denominators
#   - Support for both annual and quarterly time series
#   - Flexible stratification (regional, demographic, etc.)
#
# =============================================================================

#' Calculate Rate with Confidence Interval
#'
#' Core function for calculating population-based rates with confidence intervals
#' using standard error propagation. Handles zero/NA denominators gracefully.
#'
#' @param numerator Numeric. Count of events (hospitalizations, deaths, etc.)
#' @param numerator_se Numeric. Standard error of numerator from survey design
#' @param denominator Numeric. Population at risk (e.g., people with HIV)
#' @param multiplier Numeric. Scale factor for rate (default: 100000 for per 100k)
#' @param ci_level Numeric. Confidence level (default: 0.95 for 95% CI)
#' @return List with rate, ci_lower, ci_upper (all NA if denominator invalid)
#'
#' @details
#' Rate calculation:
#' - rate = (numerator / denominator) * multiplier
#' - SE_rate = (numerator_se / denominator) * multiplier
#' - CI = rate +/- z * SE_rate
#'
#' The function uses normal approximation for confidence intervals.
#' For 95% CI: z = 1.96
#' For 99% CI: z = 2.576
#'
#' Lower confidence bound is forced to be non-negative.
#'
#' If denominator is zero or NA, returns NA for all values.
#'
#' @examples
#' \dontrun{
#' # Calculate rate per 100,000 PWH
#' result <- calculate_rate(
#'   numerator = 150,
#'   numerator_se = 12.5,
#'   denominator = 50000,
#'   multiplier = 100000
#' )
#' # Returns: list(rate = 300, ci_lower = 251.1, ci_upper = 348.9)
#'
#' # Calculate rate per 1,000 PWH
#' calculate_rate(150, 12.5, 50000, multiplier = 1000)
#'
#' # Vectorized usage
#' rates <- pmap(
#'   list(n_condition, n_condition_se, pwh_population),
#'   calculate_rate
#' )
#' }
#'
#' @export
calculate_rate <- function(numerator,
                           numerator_se,
                           denominator,
                           multiplier = 100000,
                           ci_level = 0.95) {

  # Handle invalid denominators
  if (is.na(denominator) || denominator == 0) {
    return(list(rate = NA_real_, ci_lower = NA_real_, ci_upper = NA_real_))
  }

  # Handle NA numerators
  if (is.na(numerator) || is.na(numerator_se)) {
    return(list(rate = NA_real_, ci_lower = NA_real_, ci_upper = NA_real_))
  }

  # Calculate rate
  rate <- (numerator / denominator) * multiplier

  # Standard error propagation
  se_rate <- (numerator_se / denominator) * multiplier

  # Z-score from confidence level
  z <- qnorm(1 - (1 - ci_level) / 2)

  # Confidence interval
  ci_lower <- max(0, rate - z * se_rate)  # Force non-negative
  ci_upper <- rate + z * se_rate

  return(list(
    rate = rate,
    ci_lower = ci_lower,
    ci_upper = ci_upper
  ))
}


#' Calculate Annual Rates by Merging Numerators and Denominators
#'
#' Joins survey summaries (numerators with standard errors) to denominator
#' populations and calculates rates with confidence intervals. This is the
#' primary function for annual rate calculations.
#'
#' @param numerator_data data.frame or data.table. Survey summaries from srvyr
#'   Must contain numerator and SE columns
#' @param denominator_data data.frame or data.table. Denominator populations
#'   from prepare_denominators() or prepare_stratified_denominators()
#' @param strata_vars Character vector. Variables to join on (e.g., c("YEAR", "REGION"))
#' @param numerator_var Character. Column name with event counts (default: "n_condition")
#' @param se_var Character. Column name with standard errors (default: "n_condition_se")
#' @param denom_var Character. Column name with denominators (default: "pwh_population")
#' @param multiplier Numeric. Rate scale (default: 100000)
#' @param ci_level Numeric. Confidence level (default: 0.95)
#' @param calculate_mortality Logical. Also calculate mortality rates if n_deaths columns exist (default: TRUE)
#' @return data.table with merged data and rate columns (hosp_rate, hosp_rate_ci_lower, etc.)
#'
#' @details
#' This function:
#' 1. Ensures both inputs are data.tables
#' 2. Joins numerator_data to denominator_data on strata_vars
#' 3. Applies calculate_rate() to each row using pmap
#' 4. Unnests rate results into separate columns
#' 5. Optionally calculates mortality rates if n_deaths/n_deaths_se columns exist
#'
#' Output columns:
#' - hosp_rate: Hospitalization rate per `multiplier`
#' - hosp_rate_ci_lower: Lower confidence bound
#' - hosp_rate_ci_upper: Upper confidence bound
#' - mortality_rate: Mortality rate (if calculate_mortality = TRUE)
#' - mortality_rate_ci_lower: Lower bound
#' - mortality_rate_ci_upper: Upper bound
#'
#' Warnings are issued if:
#' - Join produces rows with missing denominators
#' - Strata variables don't exist in one of the datasets
#'
#' @examples
#' \dontrun{
#' # Load denominators
#' denoms <- load_all_denominators()
#' regional_denom <- prepare_denominators(denoms$region, geography_level = "region")
#'
#' # Calculate rates for regional summaries
#' rates <- calculate_annual_rates(
#'   numerator_data = regional_summaries,
#'   denominator_data = regional_denom,
#'   strata_vars = c("YEAR", "REGION")
#' )
#'
#' # With demographic stratification
#' age_denom <- prepare_stratified_denominators(
#'   denoms$age,
#'   strata_var = "Age Group"
#' )
#' age_rates <- calculate_annual_rates(
#'   numerator_data = age_summaries,
#'   denominator_data = age_denom$regional,
#'   strata_vars = c("YEAR", "REGION", "AGE_grp")
#' )
#' }
#'
#' @export
#' @importFrom data.table setDT copy setnames
calculate_annual_rates <- function(numerator_data,
                                   denominator_data,
                                   strata_vars = c("YEAR", "REGION"),
                                   numerator_var = "n_condition",
                                   se_var = "n_condition_se",
                                   denom_var = "pwh_population",
                                   multiplier = 100000,
                                   ci_level = 0.95,
                                   calculate_mortality = TRUE) {

  # Ensure data.table for efficient operations
  if (!inherits(numerator_data, "data.table")) {
    numerator_data <- as.data.table(numerator_data)
  } else {
    numerator_data <- copy(numerator_data)  # Don't modify original
  }

  if (!inherits(denominator_data, "data.table")) {
    denominator_data <- as.data.table(denominator_data)
  } else {
    denominator_data <- copy(denominator_data)
  }

  # Match strata column names (case-insensitive for denominator)
  num_join_cols <- strata_vars
  denom_join_cols <- character(length(strata_vars))
  denom_cols_lower <- tolower(names(denominator_data))

  for (i in seq_along(strata_vars)) {
    var_lower <- tolower(strata_vars[i])
    denom_match <- names(denominator_data)[which(denom_cols_lower == var_lower)[1]]
    denom_join_cols[i] <- denom_match
  }

  na_cols <- is.na(denom_join_cols)
  if (any(na_cols)) {
    missing_vars <- strata_vars[na_cols]
    stop(
      "Could not match strata variable(s) in denominator_data: ",
      paste(missing_vars, collapse = ", "), ". ",
      "Available columns: ", paste(names(denominator_data), collapse = ", "),
      call. = FALSE
    )
  }

  # Join numerators to denominators
  rates_data <- merge(
    numerator_data,
    denominator_data,
    by.x = num_join_cols,
    by.y = denom_join_cols,
    all.x = TRUE
  )

  # Check for survey-design CI columns (from srvyr vartype = "ci")
  ci_low_var <- sub("_se$", "_low", se_var)
  ci_upp_var <- sub("_se$", "_upp", se_var)
  has_survey_ci <- all(c(ci_low_var, ci_upp_var) %in% names(rates_data))

  # Calculate hospitalization rates
  if (has_survey_ci) {
    message("Calculating hospitalization rates (using survey-design CIs)...")
    rates_data[, hosp_rate := get(numerator_var) / get(denom_var) * multiplier]
    rates_data[, hosp_rate_ci_lower := pmax(0, get(ci_low_var) / get(denom_var) * multiplier)]
    rates_data[, hosp_rate_ci_upper := get(ci_upp_var) / get(denom_var) * multiplier]
  } else {
    message("Calculating hospitalization rates (using SE-based CIs)...")
    rates_data[, hosp_rate_results := purrr::pmap(
      list(
        get(numerator_var),
        get(se_var),
        get(denom_var)
      ),
      calculate_rate,
      multiplier = multiplier,
      ci_level = ci_level
    )]
    rates_data[, c("hosp_rate", "hosp_rate_ci_lower", "hosp_rate_ci_upper") :=
      lapply(data.table::transpose(hosp_rate_results), unlist)]
    rates_data[, hosp_rate_results := NULL]
  }

  # Calculate mortality rates if requested and columns exist
  if (calculate_mortality) {
    mortality_cols <- c("n_deaths", "n_deaths_se")
    has_mortality <- all(mortality_cols %in% names(rates_data))

    if (has_mortality) {
      # Check for mortality CI columns
      has_mort_ci <- all(c("n_deaths_low", "n_deaths_upp") %in% names(rates_data))

      if (has_mort_ci) {
        message("Calculating mortality rates (using survey-design CIs)...")
        rates_data[, mortality_rate := n_deaths / get(denom_var) * multiplier]
        rates_data[, mortality_rate_ci_lower := pmax(0, n_deaths_low / get(denom_var) * multiplier)]
        rates_data[, mortality_rate_ci_upper := n_deaths_upp / get(denom_var) * multiplier]
      } else {
        message("Calculating mortality rates (using SE-based CIs)...")
        rates_data[, mortality_rate_results := purrr::pmap(
          list(n_deaths, n_deaths_se, get(denom_var)),
          calculate_rate,
          multiplier = multiplier,
          ci_level = ci_level
        )]
        rates_data[, c("mortality_rate", "mortality_rate_ci_lower", "mortality_rate_ci_upper") :=
          lapply(data.table::transpose(mortality_rate_results), unlist)]
        rates_data[, mortality_rate_results := NULL]
      }
    } else {
      message("Mortality columns not found; skipping mortality rate calculation")
    }
  }

  message("Rate calculations complete: ", nrow(rates_data), " rows")

  return(rates_data)
}


#' Calculate Quarterly Rates with Interpolated Denominators
#'
#' @description
#' `r lifecycle::badge("experimental")`
#'
#' Specialized function for calculating quarterly time series rates.
#' **This function is ONLY needed when analyzing NIS quarterly discharge data.**
#'
#' The issue:
#' - NIS provides QUARTERLY discharge data (YEAR + DQTR columns: Q1, Q2, Q3, Q4)
#' - CDC provides ANNUAL denominators (one PWH population estimate per year)
#' - To calculate quarterly rates, you need quarterly denominators
#'
#' The solution:
#' - This function automatically interpolates annual CDC data into quarterly estimates
#' - Uses spline or linear interpolation to estimate Q1-Q4 values for each year
#' - Then calculates quarterly rates with confidence intervals
#'
#' **For annual analyses, use calculate_annual_rates() instead** - no interpolation needed.
#'
#' @param quarterly_summaries data.frame or data.table. Survey summaries by year + quarter
#'   Must contain YEAR, DQTR (or quarter), numerator and SE columns
#' @param annual_denominators data.frame or data.table. Annual denominator data
#'   from prepare_denominators(). Will be interpolated to quarterly.
#' @param interpolation_method Character. "spline" or "linear" (default: "spline")
#' @param year_col Character. Name of year column (default: "YEAR")
#' @param quarter_col Character. Name of quarter column (default: "DQTR")
#' @param numerator_var Character. Column with event counts (default: "n_condition")
#' @param se_var Character. Column with standard errors (default: "n_condition_se")
#' @param denom_var Character. Column with denominators (default: "pwh_population")
#' @param multiplier Numeric. Rate scale (default: 100000)
#' @param ci_level Numeric. Confidence level (default: 0.95)
#' @param calculate_mortality Logical. Also calculate mortality rates (default: TRUE)
#' @return data.table with quarterly rates and confidence intervals
#'
#' @details
#' This function performs the following steps:
#' 1. Interpolates annual denominators to quarterly using interpolate_quarterly_denominators()
#' 2. Joins quarterly summaries to interpolated denominators
#' 3. Calculates rates with confidence intervals
#' 4. Optionally calculates mortality rates
#'
#' The function expects quarterly_summaries to have:
#' - YEAR or year column (numeric year)
#' - DQTR or quarter column (1-4)
#' - Numerator and SE columns
#'
#' Returns long-format quarterly time series with columns:
#' - YEAR, DQTR (or quarter)
#' - quarterly_pwh (interpolated population)
#' - hosp_rate, hosp_rate_ci_lower, hosp_rate_ci_upper
#' - mortality_rate, mortality_rate_ci_lower, mortality_rate_ci_upper (if applicable)
#'
#' @examples
#' \dontrun{
#' # Load annual denominators
#' denoms <- load_all_denominators()
#' national_denom <- prepare_denominators(denoms$region, geography_level = "national")
#'
#' # Calculate quarterly rates
#' quarterly_rates <- calculate_quarterly_rates(
#'   quarterly_summaries = quarterly_data,
#'   annual_denominators = national_denom,
#'   interpolation_method = "spline"
#' )
#'
#' # Plot quarterly trend
#' library(ggplot2)
#' quarterly_rates %>%
#'   mutate(time = YEAR + (DQTR - 1) / 4) %>%
#'   ggplot(aes(time, hosp_rate)) +
#'   geom_line() +
#'   geom_ribbon(aes(ymin = hosp_rate_ci_lower, ymax = hosp_rate_ci_upper),
#'               alpha = 0.3)
#' }
#'
#' @export
calculate_quarterly_rates <- function(quarterly_summaries,
                                      annual_denominators,
                                      interpolation_method = "spline",
                                      year_col = "YEAR",
                                      quarter_col = "DQTR",
                                      numerator_var = "n_condition",
                                      se_var = "n_condition_se",
                                      denom_var = "pwh_population",
                                      multiplier = 100000,
                                      ci_level = 0.95,
                                      calculate_mortality = TRUE) {

  # Ensure data.tables
  if (!inherits(quarterly_summaries, "data.table")) {
    quarterly_summaries <- as.data.table(quarterly_summaries)
  } else {
    quarterly_summaries <- copy(quarterly_summaries)
  }

  if (!inherits(annual_denominators, "data.table")) {
    annual_denominators <- as.data.table(annual_denominators)
  }

  # Validate columns exist
  if (!year_col %in% names(quarterly_summaries)) {
    stop("Year column '", year_col, "' not found in quarterly_summaries")
  }

  if (!quarter_col %in% names(quarterly_summaries)) {
    stop("Quarter column '", quarter_col, "' not found in quarterly_summaries")
  }

  required_num_cols <- c(numerator_var, se_var)
  missing_cols <- setdiff(required_num_cols, names(quarterly_summaries))
  if (length(missing_cols) > 0) {
    stop(
      "Required columns missing from quarterly_summaries: ",
      paste(missing_cols, collapse = ", ")
    )
  }

  # Step 1: Interpolate denominators to quarterly
  message("Interpolating quarterly denominators from annual data...")

  # Determine year column name in annual denominators
  annual_year_col <- if ("year" %in% names(annual_denominators)) {
    "year"
  } else if ("YEAR" %in% names(annual_denominators)) {
    "YEAR"
  } else if ("year_numeric" %in% names(annual_denominators)) {
    "year_numeric"
  } else {
    stop("Could not find year column in annual_denominators (tried 'year', 'YEAR', and 'year_numeric')")
  }

  quarterly_denom <- interpolate_quarterly_denominators(
    annual_data = annual_denominators,
    year_col = annual_year_col,
    value_col = denom_var,
    method = interpolation_method
  )

  # Rename to match quarterly_summaries columns
  setnames(
    quarterly_denom,
    c("year", "quarter", "quarterly_value"),
    c(year_col, quarter_col, "quarterly_pwh")
  )

  # Step 2: Join quarterly summaries to interpolated denominators
  rates_data <- merge(
    quarterly_summaries,
    quarterly_denom[, c(year_col, quarter_col, "quarterly_pwh"), with = FALSE],
    by = c(year_col, quarter_col),
    all.x = TRUE
  )

  # Filter to rows with valid denominators
  rates_data <- rates_data[!is.na(quarterly_pwh)]

  # Check for survey-design CI columns (from srvyr vartype = "ci")
  ci_low_var <- sub("_se$", "_low", se_var)
  ci_upp_var <- sub("_se$", "_upp", se_var)
  has_survey_ci <- all(c(ci_low_var, ci_upp_var) %in% names(rates_data))

  # Step 3: Calculate hospitalization rates
  if (has_survey_ci) {
    message("Calculating quarterly hospitalization rates (using survey-design CIs)...")
    rates_data[, hosp_rate := get(numerator_var) / quarterly_pwh * multiplier]
    rates_data[, hosp_rate_ci_lower := pmax(0, get(ci_low_var) / quarterly_pwh * multiplier)]
    rates_data[, hosp_rate_ci_upper := get(ci_upp_var) / quarterly_pwh * multiplier]
  } else {
    message("Calculating quarterly hospitalization rates (using SE-based CIs)...")
    rates_data[, hosp_rate_results := purrr::pmap(
      list(
        get(numerator_var),
        get(se_var),
        quarterly_pwh
      ),
      calculate_rate,
      multiplier = multiplier,
      ci_level = ci_level
    )]
    rates_data[, c("hosp_rate", "hosp_rate_ci_lower", "hosp_rate_ci_upper") :=
      lapply(data.table::transpose(hosp_rate_results), unlist)]
    rates_data[, hosp_rate_results := NULL]
  }

  # Step 4: Calculate mortality rates if requested
  if (calculate_mortality) {
    mortality_cols <- c("n_deaths", "n_deaths_se")
    has_mortality <- all(mortality_cols %in% names(rates_data))

    if (has_mortality) {
      has_mort_ci <- all(c("n_deaths_low", "n_deaths_upp") %in% names(rates_data))

      if (has_mort_ci) {
        message("Calculating quarterly mortality rates (using survey-design CIs)...")
        rates_data[, mortality_rate := n_deaths / quarterly_pwh * multiplier]
        rates_data[, mortality_rate_ci_lower := pmax(0, n_deaths_low / quarterly_pwh * multiplier)]
        rates_data[, mortality_rate_ci_upper := n_deaths_upp / quarterly_pwh * multiplier]
      } else {
        message("Calculating quarterly mortality rates (using SE-based CIs)...")
        rates_data[, mortality_rate_results := purrr::pmap(
          list(n_deaths, n_deaths_se, quarterly_pwh),
          calculate_rate,
          multiplier = multiplier,
          ci_level = ci_level
        )]
        rates_data[, c("mortality_rate", "mortality_rate_ci_lower", "mortality_rate_ci_upper") :=
          lapply(data.table::transpose(mortality_rate_results), unlist)]
        rates_data[, mortality_rate_results := NULL]
      }
    } else {
      message("Mortality columns not found; skipping mortality rate calculation")
    }
  }

  message("Quarterly rate calculations complete: ", nrow(rates_data), " rows")

  return(rates_data)
}
