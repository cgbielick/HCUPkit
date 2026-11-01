# =============================================================================
# Table Generation Functions for NIS Analysis
#
# Functions for creating publication-ready tables from NIS survey data:
#   - Table 1 (demographics/characteristics)
#   - Rate trend tables
#   - Count summary tables
#
# Dependencies: gtsummary, gt, flextable, srvyr
#
# HCUP DUA Compliance:
#   These functions include cell size checking to help ensure compliance with
#   HCUP Data Use Agreement requirements (cells with n <= 10 must be suppressed).
# =============================================================================

#' Create Table 1 (Descriptive Statistics)
#'
#' Generates a publication-ready Table 1 with survey-weighted statistics.
#' Uses gtsummary::tbl_svysummary() under the hood with sensible defaults
#' for healthcare data.
#'
#' @param survey_data A srvyr survey design object (from as_survey() or
#'   process_parquet_to_survey())
#' @param by Character. Variable name to stratify by (e.g., "anyOI", "REGION").
#'   If NULL, creates unstratified summary.
#' @param include Character vector. Variables to include in table. If NULL,
#'   uses default demographic/clinical variables.
#' @param stratify_by Character. Optional second-level stratification
#'   (creates separate tables merged together). E.g., "REGION" for regional tables.
#' @param strata_order Character vector. Order of strata levels for stratify_by
#'   (e.g., c("Northeast", "Midwest", "South", "West")). If NULL, uses data order.
#' @param labels Named list. Custom labels for variables. If NULL, uses defaults.
#' @param statistic Named list. Custom statistics per variable type. If NULL,
#'   uses median (IQR) for continuous and n (%) for categorical.
#' @param add_overall Logical. Add an "Overall" column (default: TRUE when by is specified)
#' @param add_p Logical. Add p-values for comparisons (default: TRUE when by is specified)
#' @param digits Integer. Decimal places for percentages (default: 1)
#' @param missing Character. How to handle missing: "no" (default), "ifany", "always"
#' @param check_dua Logical. Check for HCUP DUA cell size violations (default: TRUE).
#'   Will warn if any cell has unweighted n <= 10.
#' @param min_cell_size Integer. Minimum cell size for DUA compliance (default: 10).
#' @param verbose Logical. Print progress messages (default: TRUE).
#'
#' @return A gtsummary tbl_summary or tbl_merge object
#'
#' @details
#' Default variables included (if present in data):
#' - Demographics: AGE_grp, FEMALE, RACE
#' - Insurance: PAY1
#' - Geography: REGION, URBAN
#' - Outcomes: DIED, LOS, TOTCOST
#'
#' For survey data, uses gtsummary's automatic survey-appropriate test selection
#' (typically svy.wilcox.test for continuous and svy.chisq.test for categorical).
#'
#' ## HCUP DUA Compliance
#'
#' By default, this function checks for cells with unweighted n <= 10 and issues
#' warnings. Per HCUP DUA requirements, such cells must be suppressed before
#' publication. The function does NOT automatically suppress values; users must
#' review warnings and handle suppression manually.
#'
#' @examples
#' \dontrun{
#' # Basic Table 1 stratified by OI status
#' tbl <- make_table1(hiv_survey, by = "anyOI")
#'
#' # Regional Table 1 with specific strata order
#' tbl <- make_table1(hiv_survey, by = "anyOI", stratify_by = "REGION",
#'                    strata_order = c("Northeast", "Midwest", "South", "West"))
#'
#' # Custom variables with DUA checking disabled
#' tbl <- make_table1(hiv_survey, by = "anyOI",
#'                    include = c("AGE_grp", "FEMALE", "DIED"),
#'                    check_dua = FALSE)
#'
#' # Custom statistics (mean instead of median)
#' tbl <- make_table1(hiv_survey, by = "anyOI",
#'                    statistic = list(
#'                      gtsummary::all_continuous() ~ "{mean} ({sd})"
#'                    ))
#'
#' # Save to Word
#' export_table(tbl, "Table1.docx")
#' }
#'
#' @seealso [check_table1_dua()] for post-hoc DUA compliance checking
#' @family table functions
#'
#' @export
#' @importFrom gtsummary tbl_svysummary add_p add_overall modify_header bold_labels tbl_merge
make_table1 <- function(survey_data,
                        by = NULL,
                        include = NULL,
                        stratify_by = NULL,
                        strata_order = NULL,
                        labels = NULL,
                        statistic = NULL,
                        add_overall = NULL,
                        add_p = TRUE,
                        digits = 1,
                        missing = "no",
                        check_dua = TRUE,
                        min_cell_size = 10,
                        verbose = TRUE) {

  # ==========================================================================
  # INPUT VALIDATION
  # ==========================================================================

  # Check for state-level variables
  .check_state_level_vars(c(by, stratify_by))

  # Check for required package
  if (!requireNamespace("gtsummary", quietly = TRUE)) {
    stop("Package 'gtsummary' is required. Install with: install.packages('gtsummary')")
  }

  # Validate survey object with informative error
  if (!inherits(survey_data, "tbl_svy")) {
    stop(
      "survey_data must be a srvyr survey design object (tbl_svy).\n",
      "  Received: ", paste(class(survey_data), collapse = ", "), "\n",
      "  Convert with: my_data %>% as_survey_design(ids = HOSPID, strata = NIS_STRATUM, weights = DISCWT)"
    )
  }

  # Get available variables
  available_vars <- names(survey_data$variables)

  # Validate 'by' variable exists
 if (!is.null(by)) {
    if (length(by) != 1) {
      stop("'by' must be a single variable name, not a vector of length ", length(by))
    }
    if (!by %in% available_vars) {
      stop(
        "'by' variable '", by, "' not found in survey_data.\n",
        "  Available variables: ", paste(head(available_vars, 20), collapse = ", "),
        if (length(available_vars) > 20) paste0(" ... (", length(available_vars) - 20, " more)") else ""
      )
    }
  }

  # Validate 'stratify_by' variable exists
  if (!is.null(stratify_by)) {
    if (length(stratify_by) != 1) {
      stop("'stratify_by' must be a single variable name")
    }
    if (!stratify_by %in% available_vars) {
      stop(
        "'stratify_by' variable '", stratify_by, "' not found in survey_data.\n",
        "  Available variables: ", paste(head(available_vars, 20), collapse = ", ")
      )
    }
  }

  # Validate 'include' variables exist
  if (!is.null(include)) {
    missing_vars <- setdiff(include, available_vars)
    if (length(missing_vars) > 0) {
      stop(
        "Variables in 'include' not found in survey_data: ",
        paste(missing_vars, collapse = ", "), "\n",
        "  Available variables: ", paste(head(available_vars, 20), collapse = ", ")
      )
    }
  }

  # Validate 'missing' parameter
  valid_missing <- c("no", "ifany", "always")
  if (!missing %in% valid_missing) {
    stop("'missing' must be one of: ", paste(valid_missing, collapse = ", "))
  }

  # Validate 'digits' is sensible
  if (!is.numeric(digits) || digits < 0 || digits > 10) {
    stop("'digits' must be a number between 0 and 10")
  }

  # Default variables to include (check which exist in data)
  if (is.null(include)) {
    potential_vars <- c(
      # Demographics
      "AGE_grp", "age_group", "FEMALE", "sex", "RACE", "race_eth",
      # Insurance
      "PAY1", "insurance",
      # Geography
      "REGION", "region", "URBAN", "urban_rural",
      # Outcomes
      "DIED", "died_in_hospital", "LOS", "length_of_stay",
      "TOTCOST", "total_cost", "TOTCHG"
    )
    available_vars <- names(survey_data$variables)
    include <- intersect(potential_vars, available_vars)

    if (length(include) == 0) {
      stop("No default variables found in data. Please specify 'include' parameter.")
    }
  }

  # Default labels for common variables
  default_labels <- list(
    AGE_grp = "Age Group",
    age_group = "Age Group",
    FEMALE = "Sex",
    sex = "Sex",
    RACE = "Race/Ethnicity",
    race_eth = "Race/Ethnicity",
    PAY1 = "Primary Payer",
    insurance = "Primary Payer",
    REGION = "Region",
    region = "Region",
    URBAN = "Urban/Rural",
    urban_rural = "Urban/Rural",
    DIED = "In-Hospital Mortality",
    died_in_hospital = "In-Hospital Mortality",
    LOS = "Length of Stay (days)",
    length_of_stay = "Length of Stay (days)",
    TOTCOST = "Total Cost ($)",
    total_cost = "Total Cost ($)",
    TOTCHG = "Total Charges ($)",
    anyOI = "Any Opportunistic Infection"
  )

  # Merge user labels with defaults
  if (!is.null(labels)) {
    default_labels <- modifyList(default_labels, labels)
  }

  # Filter to only labels for included variables
  use_labels <- default_labels[names(default_labels) %in% include]

  # Default add_overall behavior
  if (is.null(add_overall)) {
    add_overall <- !is.null(by)
  }

  # ==========================================================================
  # DUA COMPLIANCE CHECK (Pre-Table)
  # ==========================================================================

  # Compliance check, not a progress message: runs whenever check_dua is on,
  # regardless of verbose.
  if (check_dua) {
    dua_result <- .check_table1_dua_preflight(
      survey_data = survey_data,
      by = by,
      include = include,
      stratify_by = stratify_by,
      min_cell_size = min_cell_size
    )
    if (dua_result$n_violations > 0) {
      warning(
        "HCUP DUA: ", dua_result$n_violations, " cells have unweighted n <= ", min_cell_size, ".\n",
        "  These cells must be suppressed before publication.\n",
        "  Variables with small cells: ", paste(dua_result$problem_vars, collapse = ", "), "\n",
        "  Use check_table1_dua() for detailed report.",
        call. = FALSE, immediate. = TRUE
      )
    }
  }

  # ==========================================================================
  # BUILD TABLE
  # ==========================================================================

  # Default statistics if not provided
  if (is.null(statistic)) {
    use_statistic <- list(
      gtsummary::all_continuous() ~ "{median} ({p25}, {p75})",
      gtsummary::all_categorical() ~ "{n} ({p}%)"
    )
  } else {
    use_statistic <- statistic
  }

  # If stratify_by is specified, create separate tables and merge
  if (!is.null(stratify_by)) {
    return(.make_stratified_table1(
      survey_data = survey_data,
      by = by,
      include = include,
      stratify_by = stratify_by,
      strata_order = strata_order,
      labels = use_labels,
      statistic = use_statistic,
      add_p = add_p,
      digits = digits,
      missing = missing,
      verbose = verbose
    ))
  }

  # Single table (no stratification)
  tbl <- tryCatch({
    gtsummary::tbl_svysummary(
      data = survey_data,
      by = if (!is.null(by)) dplyr::all_of(by) else NULL,
      include = dplyr::all_of(include),
      label = use_labels,
      statistic = use_statistic,
      digits = list(
        gtsummary::all_continuous() ~ 0,
        gtsummary::all_categorical() ~ c(0, digits)
      ),
      missing = missing
    )
  }, error = function(e) {
    stop(
      "Error creating Table 1 with gtsummary:\n",
      "  ", conditionMessage(e), "\n",
      "  Check that all variables in 'include' are appropriate types."
    )
  })

  # Add p-values if stratified (uses gtsummary's automatic survey-appropriate test selection)
  if (add_p && !is.null(by)) {
    tbl <- tbl %>%
      gtsummary::add_p()
  }

  # Add overall column
  if (add_overall && !is.null(by)) {
    tbl <- tbl %>%
      gtsummary::add_overall()
  }

  # Format
  tbl <- tbl %>%
    gtsummary::bold_labels()

  return(tbl)
}


#' Internal: Create Stratified Table 1
#'
#' Creates separate Table 1 for each level of stratify_by and merges them.
#'
#' @keywords internal
.make_stratified_table1 <- function(survey_data, by, include, stratify_by,
                                     strata_order = NULL, labels, statistic,
                                     add_p, digits, missing, verbose = TRUE) {

  # Get levels of stratification variable
  strata_levels <- unique(survey_data$variables[[stratify_by]])
  strata_levels <- strata_levels[!is.na(strata_levels)]

  if (length(strata_levels) == 0) {
    stop("No valid levels found in stratify_by variable: ", stratify_by)
  }

  # Apply custom strata ordering if provided
  if (!is.null(strata_order)) {
    # Check that all ordered levels exist in data
    missing_levels <- setdiff(strata_order, strata_levels)
    if (length(missing_levels) > 0) {
      warning(
        "Strata levels in 'strata_order' not found in data: ",
        paste(missing_levels, collapse = ", "), "\n",
        "  Available levels: ", paste(strata_levels, collapse = ", ")
      )
    }
    # Use only levels that exist, in requested order
    strata_levels <- strata_order[strata_order %in% strata_levels]
    if (length(strata_levels) == 0) {
      stop("No valid strata levels after applying strata_order")
    }
  }

  if (verbose) {
    message("Creating stratified tables for: ", paste(strata_levels, collapse = ", "))
  }

  # Create a table for each stratum
  tables_list <- lapply(strata_levels, function(stratum) {
    if (verbose) message("  Processing: ", stratum)

    # Subset to this stratum (subset() preserves survey design)
    stratum_data <- subset(survey_data, survey_data$variables[[stratify_by]] == stratum)

    # Check for empty stratum
    if (nrow(stratum_data$variables) == 0) {
      warning("Stratum '", stratum, "' has 0 observations - skipping")
      return(NULL)
    }

    # Build table with error handling
    tbl <- tryCatch({
      gtsummary::tbl_svysummary(
        data = stratum_data,
        by = if (!is.null(by)) dplyr::all_of(by) else NULL,
        include = dplyr::all_of(include),
        label = labels,
        statistic = statistic,
        digits = list(
          gtsummary::all_continuous() ~ 0,
          gtsummary::all_categorical() ~ c(0, digits)
        ),
        missing = missing
      )
    }, error = function(e) {
      warning("Error creating table for stratum '", stratum, "': ", conditionMessage(e))
      return(NULL)
    })

    if (is.null(tbl)) return(NULL)

    # Add p-values (uses gtsummary's automatic survey-appropriate test selection)
    if (add_p && !is.null(by)) {
      tbl <- tryCatch({
        tbl %>%
          gtsummary::add_p()
      }, error = function(e) {
        warning("Could not add p-values for stratum '", stratum, "': ", conditionMessage(e))
        tbl
      })
    }

    tbl %>%
      gtsummary::bold_labels()
  })

  # Remove NULL entries (failed strata)
  null_mask <- sapply(tables_list, is.null)
  tables_list <- tables_list[!null_mask]
  strata_labels <- strata_levels[!null_mask]

  if (length(tables_list) == 0) {
    stop("All strata failed to produce tables. Check data and variable types.")
  }

  # Merge all tables
  merged_tbl <- gtsummary::tbl_merge(
    tbls = tables_list,
    tab_spanner = as.character(strata_labels)
  ) %>%
    gtsummary::modify_header(label ~ "**Characteristic**")

  return(merged_tbl)
}


#' Internal: Pre-flight DUA Check for Table 1
#'
#' Checks for small cell sizes before building Table 1.
#'
#' @keywords internal
.check_table1_dua_preflight <- function(survey_data, by, include, stratify_by,
                                         min_cell_size = 10) {

  vars_df <- survey_data$variables
  problem_vars <- character(0)
  n_violations <- 0

  # Check cell sizes for 'by' variable
  if (!is.null(by)) {
    by_counts <- table(vars_df[[by]], useNA = "ifany")
    small_cells <- names(by_counts)[by_counts <= min_cell_size]
    if (length(small_cells) > 0) {
      problem_vars <- c(problem_vars, by)
      n_violations <- n_violations + length(small_cells)
    }
  }

  # Check cell sizes for each categorical variable in include
  for (var in include) {
    if (is.factor(vars_df[[var]]) || is.character(vars_df[[var]]) ||
        is.logical(vars_df[[var]])) {

      if (!is.null(by)) {
        # Cross-tabulation
        cross_tab <- table(vars_df[[var]], vars_df[[by]], useNA = "no")
        small_cells <- sum(cross_tab <= min_cell_size & cross_tab > 0)
      } else {
        var_counts <- table(vars_df[[var]], useNA = "no")
        small_cells <- sum(var_counts <= min_cell_size & var_counts > 0)
      }

      if (small_cells > 0) {
        problem_vars <- c(problem_vars, var)
        n_violations <- n_violations + small_cells
      }
    }
  }

  # Also check stratify_by if present
  if (!is.null(stratify_by)) {
    strata_counts <- table(vars_df[[stratify_by]], useNA = "ifany")
    small_strata <- names(strata_counts)[strata_counts <= min_cell_size]
    if (length(small_strata) > 0) {
      problem_vars <- c(problem_vars, stratify_by)
      n_violations <- n_violations + length(small_strata)
    }
  }

  list(
    n_violations = n_violations,
    problem_vars = unique(problem_vars)
  )
}


#' Check Table 1 for HCUP DUA Compliance
#'
#' Examines a survey dataset to identify cells that would violate HCUP DUA
#' cell size requirements in a Table 1 context.
#'
#' @param survey_data A srvyr survey design object (tbl_svy).
#' @param by Character. Variable name that would stratify the table.
#' @param include Character vector. Variables that would be included.
#' @param stratify_by Character. Optional additional stratification variable.
#' @param min_cell_size Integer. Minimum cell size (default 10).
#'
#' @return A data.frame with columns: variable, level, by_level, n_unweighted, dua_flag
#'
#' @details
#' This function generates a detailed report of all cells that would appear in

#' Table 1 and flags those with unweighted n <= min_cell_size.
#'
#' Per HCUP DUA requirements:
#' - Cells with n <= 10 must not be published
#' - Complementary cells may need suppression to prevent back-calculation
#' - This function identifies the first issue; back-calculation is user responsibility
#'
#' @examples
#' \dontrun{
#' # Check before building table
#' dua_report <- check_table1_dua(hiv_survey, by = "anyOI",
#'                                 include = c("AGE_grp", "RACE"))
#' print(dua_report[dua_report$dua_flag, ])
#' }
#'
#' @export
check_table1_dua <- function(survey_data,
                              by = NULL,
                              include = NULL,
                              stratify_by = NULL,
                              min_cell_size = 10) {

  if (!inherits(survey_data, "tbl_svy")) {
    stop("survey_data must be a srvyr survey design object (tbl_svy)")
  }

  vars_df <- survey_data$variables

  # If no include specified, use common defaults
  if (is.null(include)) {
    potential_vars <- c("AGE_grp", "FEMALE", "RACE", "PAY1", "REGION", "URBAN",
                        "DIED", "LOS", "TOTCOST")
    include <- intersect(potential_vars, names(vars_df))
  }

  results <- data.frame(
    variable = character(),
    level = character(),
    by_level = character(),
    stratum = character(),
    n_unweighted = integer(),
    dua_flag = logical(),
    stringsAsFactors = FALSE
  )

  # Get strata levels
  strata_levels <- if (!is.null(stratify_by)) {
    unique(vars_df[[stratify_by]])
  } else {
    NA
  }

  for (stratum in strata_levels) {
    # Subset data for this stratum
    if (!is.null(stratify_by) && !is.na(stratum)) {
      stratum_df <- vars_df[vars_df[[stratify_by]] == stratum, ]
    } else {
      stratum_df <- vars_df
      stratum <- NA
    }

    for (var in include) {
      if (!var %in% names(stratum_df)) next

      # Get levels for this variable
      if (is.factor(stratum_df[[var]]) || is.character(stratum_df[[var]])) {
        var_levels <- unique(stratum_df[[var]])
        var_levels <- var_levels[!is.na(var_levels)]
      } else {
        # Continuous variable - skip cell size check
        next
      }

      # Get by levels
      if (!is.null(by) && by %in% names(stratum_df)) {
        by_levels <- unique(stratum_df[[by]])
        by_levels <- by_levels[!is.na(by_levels)]
      } else {
        by_levels <- NA
      }

      # Check each cell
      for (var_lev in var_levels) {
        for (by_lev in by_levels) {
          if (!is.null(by) && !is.na(by_lev)) {
            n <- sum(stratum_df[[var]] == var_lev & stratum_df[[by]] == by_lev, na.rm = TRUE)
          } else {
            n <- sum(stratum_df[[var]] == var_lev, na.rm = TRUE)
          }

          results <- rbind(results, data.frame(
            variable = var,
            level = as.character(var_lev),
            by_level = as.character(by_lev),
            stratum = as.character(stratum),
            n_unweighted = n,
            dua_flag = n <= min_cell_size & n > 0,
            stringsAsFactors = FALSE
          ))
        }
      }
    }
  }

  # Summary
  n_violations <- sum(results$dua_flag)
  if (n_violations > 0) {
    message(
      "DUA CHECK: ", n_violations, " of ", nrow(results), " cells have n <= ", min_cell_size, "\n",
      "  These cells require suppression before publication."
    )
  } else {
    message("DUA CHECK: All ", nrow(results), " cells have n > ", min_cell_size, " - compliant")
  }

  results
}


#' Create Rate Trend Table
#'
#' Generates a publication-ready table of rates across years with confidence
#' intervals, formatted for manuscripts.
#'
#' @param rates_data Data frame or data.table with rate calculations.
#'   Must contain: YEAR, condition, and rate columns (hosp_rate, hosp_rate_ci_lower, etc.)
#' @param conditions Character vector. Conditions to include. If NULL, includes all.
#' @param rate_type Character. "both" (default), "hospitalization", or "mortality".
#'   With "both", each condition gets one row per rate type, labeled in a
#'   \code{rate_type} column.
#' @param by_region Logical. Include regional breakdown (default: FALSE)
#' @param trend_data Data frame of design-based trend results, with a
#'   \code{condition} column (plus \code{REGION} when \code{by_region = TRUE},
#'   and \code{rate_type} when \code{rate_type = "both"}) and either a numeric
#'   \code{p_value} column or a pre-formatted character \code{trend_p} column.
#'   Build it from \code{\link{test_trend}()} / \code{\link{calculate_trends}()}
#'   output. Supplying it turns the trend column on.
#' @param include_trend Logical. Attach a trend p-value column. Defaults to
#'   TRUE exactly when \code{trend_data} is supplied. Setting it TRUE without
#'   \code{trend_data} is an error: this function never computes trend
#'   p-values itself.
#' @param digits Integer. Decimal places for rates (default: 1)
#' @param format Character. Output format: "gt" (default), "flextable", or "data.frame"
#'
#' @return A gt table, flextable, or data.frame depending on format parameter
#'
#' @details
#' Rate formatting: "rate (CI_lower - CI_upper)"
#' Example: "1,286.2 (1,168.5 - 1,403.9)"
#'
#' Trend p-values are never computed from the aggregated rates in this
#' function: a non-survey model on aggregated data ignores the NIS design
#' (clustering, stratification, weights) and understates uncertainty.
#' Estimate trends on the survey design with \code{\link{test_trend}()} or
#' \code{\link{calculate_trends}()} and pass the results via
#' \code{trend_data}. P-values below 0.001 display as "<0.001".
#'
#' @examples
#' \dontrun{
#' # Basic rate table (no trend column)
#' tbl <- make_rate_table(national_rates)
#'
#' # Select conditions
#' tbl <- make_rate_table(rates, conditions = c("anyOI", "PJP", "candida_eso"))
#'
#' # Attach design-based trend p-values
#' hiv_trend <- test_trend(survey_obj_hiv, outcome_var = "HIV")
#' trends <- data.frame(condition = "HIV", p_value = hiv_trend$p_value)
#' tbl <- make_rate_table(rates, rate_type = "hospitalization",
#'                        trend_data = trends)
#'
#' # Regional breakdown
#' tbl <- make_rate_table(regional_rates, by_region = TRUE)
#'
#' # Export
#' export_table(tbl, "Table2_rates.docx")
#' }
#'
#' @export
make_rate_table <- function(rates_data,
                            conditions = NULL,
                            rate_type = c("both", "hospitalization", "mortality"),
                            by_region = FALSE,
                            trend_data = NULL,
                            include_trend = !is.null(trend_data),
                            digits = 1,
                            format = "gt") {

  rate_type <- match.arg(rate_type)

  # Ensure data.frame
  if (inherits(rates_data, "data.table")) {
    rates_data <- as.data.frame(rates_data)
  }

  # Unlist any list columns (from pmap results)
  list_cols <- sapply(rates_data, is.list)
  for (col in names(rates_data)[list_cols]) {
    rates_data[[col]] <- unlist(rates_data[[col]])
  }

  # Filter to specified conditions
  if (!is.null(conditions)) {
    rates_data <- rates_data[rates_data$condition %in% conditions, ]
  }

  # Check required columns
  missing_cols <- setdiff(c("YEAR", "condition"), names(rates_data))
  if (length(missing_cols) > 0) {
    stop("Required columns missing: ", paste(missing_cols, collapse = ", "))
  }

  hosp_cols <- c("hosp_rate", "hosp_rate_ci_lower", "hosp_rate_ci_upper")
  mort_cols <- c("mortality_rate", "mortality_rate_ci_lower", "mortality_rate_ci_upper")
  has_hosp <- all(hosp_cols %in% names(rates_data))
  has_mort <- all(mort_cols %in% names(rates_data))

  if (rate_type %in% c("hospitalization", "both") && !has_hosp) {
    stop("Hospitalization rate columns missing: ",
         paste(setdiff(hosp_cols, names(rates_data)), collapse = ", "))
  }
  if (rate_type == "mortality" && !has_mort) {
    stop("Mortality rate columns not found in data")
  }
  if (rate_type == "both" && !has_mort) {
    message("Mortality rate columns not found; returning hospitalization rates only.")
    rate_type <- "hospitalization"
  }

  # Trend p-values are attached from the survey-design path, never computed
  # here: a non-survey model on aggregated rates ignores clustering,
  # stratification, and weights (NIS Practice 6).
  if (include_trend && is.null(trend_data)) {
    stop(
      "include_trend = TRUE requires 'trend_data'.\n",
      "Trend p-values must be estimated on the survey design (svyglm), not ",
      "from a non-survey model on aggregated rates.\n",
      "Compute them with test_trend() or calculate_trends() and pass the ",
      "result via trend_data (a data.frame with 'condition' and 'p_value' ",
      "or 'trend_p')."
    )
  }

  # Format rates with CIs
  if (rate_type %in% c("hospitalization", "both")) {
    rates_data$hosp_rate_formatted <- .format_rate_ci(
      rates_data$hosp_rate,
      rates_data$hosp_rate_ci_lower,
      rates_data$hosp_rate_ci_upper,
      digits = digits
    )
  }
  if (rate_type %in% c("mortality", "both")) {
    rates_data$mortality_rate_formatted <- .format_rate_ci(
      rates_data$mortality_rate,
      rates_data$mortality_rate_ci_lower,
      rates_data$mortality_rate_ci_upper,
      digits = digits
    )
  }

  # Reshape to wide format (years as columns)
  if (by_region && "REGION" %in% names(rates_data)) {
    id_cols <- c("condition", "REGION")
  } else {
    id_cols <- "condition"
    rates_data$REGION <- NULL
  }

  build_wide <- function(value_col) {
    w <- reshape(
      rates_data[, c(id_cols, "YEAR", value_col)],
      idvar = id_cols,
      timevar = "YEAR",
      direction = "wide"
    )
    names(w) <- gsub(paste0(value_col, "\\."), "", names(w))
    rownames(w) <- NULL
    w
  }

  wide <- switch(rate_type,
    hospitalization = build_wide("hosp_rate_formatted"),
    mortality = build_wide("mortality_rate_formatted"),
    both = {
      wh <- build_wide("hosp_rate_formatted")
      wh$rate_type <- "Hospitalization"
      wm <- build_wide("mortality_rate_formatted")
      wm$rate_type <- "Mortality"
      out <- rbind(wh, wm)
      out <- out[order(out$condition), ]
      front <- c(id_cols, "rate_type")
      out[, c(front, setdiff(names(out), front))]
    }
  )
  rownames(wide) <- NULL

  # Attach design-based trend p-values from test_trend()/calculate_trends()
  if (include_trend) {
    wide <- .attach_trend_data(wide, trend_data, id_cols)
  }

  # Return based on format
  if (format == "data.frame") {
    return(wide)
  }

  title <- switch(rate_type,
    hospitalization = "Estimated Hospitalization Rates per 100,000 Population",
    mortality = "Estimated Mortality Rates per 100,000 Population",
    both = "Estimated Hospitalization and Mortality Rates per 100,000 Population"
  )

  # Create gt or flextable
  if (format == "gt") {
    if (!requireNamespace("gt", quietly = TRUE)) {
      stop("Package 'gt' required. Install with: install.packages('gt')")
    }

    tbl <- gt::gt(wide) %>%
      gt::tab_header(title = title) %>%
      gt::cols_label(condition = "Condition")

    if ("rate_type" %in% names(wide)) {
      tbl <- tbl %>% gt::cols_label(rate_type = "Rate Type")
    }
    if (include_trend) {
      tbl <- tbl %>% gt::cols_label(trend_p = "Trend P")
    }

    return(tbl)
  }

  if (format == "flextable") {
    if (!requireNamespace("flextable", quietly = TRUE)) {
      stop("Package 'flextable' required. Install with: install.packages('flextable')")
    }

    tbl <- flextable::flextable(wide) %>%
      flextable::set_header_labels(condition = "Condition") %>%
      flextable::autofit()

    return(tbl)
  }

  stop("format must be 'gt', 'flextable', or 'data.frame'")
}


#' Internal: Format Rate with Confidence Interval
#'
#' @keywords internal
.format_rate_ci <- function(rate, ci_lower, ci_upper, digits = 1) {
  # Handle NAs
  ifelse(
    is.na(rate),
    NA_character_,
    sprintf(
      "%s (%s-%s)",
      format(round(rate, digits), nsmall = digits, big.mark = ","),
      format(round(ci_lower, digits), nsmall = digits, big.mark = ","),
      format(round(ci_upper, digits), nsmall = digits, big.mark = ",")
    )
  )
}


#' Internal: Attach Design-Based Trend P-values to a Wide Rate Table
#'
#' Joins trend results produced by the survey-design path (test_trend() /
#' calculate_trends()) onto a wide rate table, preserving row order.
#' Accepts either a numeric 'p_value' column (formatted here) or a
#' pre-formatted character 'trend_p' column.
#'
#' @noRd
.attach_trend_data <- function(wide, trend_data, id_cols) {
  if (!is.data.frame(trend_data)) {
    stop("trend_data must be a data.frame (e.g., output built from test_trend()).")
  }
  join_cols <- id_cols
  if ("rate_type" %in% names(wide)) {
    # A mixed table has hospitalization AND mortality rows per condition; a
    # per-condition p-value would silently label one trend onto both rows.
    join_cols <- c(join_cols, "rate_type")
  }
  missing_join <- setdiff(join_cols, names(trend_data))
  if (length(missing_join) > 0) {
    stop(
      "trend_data is missing join column(s): ",
      paste(missing_join, collapse = ", "),
      if ("rate_type" %in% missing_join) {
        paste0(
          "\nThe table contains both hospitalization and mortality rows, so ",
          "trend_data needs a 'rate_type' column ('Hospitalization'/'Mortality') ",
          "with a trend estimated for each, or call make_rate_table() with ",
          "rate_type = 'hospitalization' or 'mortality'."
        )
      } else ""
    )
  }

  if ("trend_p" %in% names(trend_data)) {
    td <- trend_data[, c(join_cols, "trend_p"), drop = FALSE]
  } else if ("p_value" %in% names(trend_data)) {
    td <- trend_data[, c(join_cols, "p_value"), drop = FALSE]
    td$trend_p <- vapply(td$p_value, function(p) {
      if (is.na(p)) return(NA_character_)
      if (p < 0.001) return("<0.001")
      format(round(p, 3), nsmall = 3)
    }, character(1))
    td$p_value <- NULL
  } else {
    stop("trend_data must contain a 'p_value' (numeric) or 'trend_p' (character) column.")
  }

  key_w <- do.call(paste, c(wide[join_cols], list(sep = "\r")))
  key_t <- do.call(paste, c(td[join_cols], list(sep = "\r")))
  wide$trend_p <- td$trend_p[match(key_w, key_t)]
  wide
}


#' Create Count Summary Table
#'
#' Generates a summary table of weighted counts by year and condition.
#'
#' @param summary_data Data frame with n_condition and n_condition_se columns
#' @param conditions Character vector. Conditions to include.
#' @param by_region Logical. Include regional breakdown.
#' @param format Character. "gt", "flextable", or "data.frame"
#'
#' @return Formatted table (gt, flextable, or data.frame depending on \code{format})
#'
#' @export
#'
#' @examples
#' \dontrun{
#' # Create count table from survey summaries
#' count_tbl <- make_count_table(summary_data,
#'   conditions = c("PCP", "CMV"),
#'   format = "data.frame")
#' }
make_count_table <- function(summary_data,
                             conditions = NULL,
                             by_region = FALSE,
                             format = "gt") {

  # Filter conditions
  if (!is.null(conditions)) {
    summary_data <- summary_data[summary_data$condition %in% conditions, ]
  }

  # Format counts with SE
  summary_data$count_formatted <- sprintf(
    "%s (%s)",
    format(round(summary_data$n_condition, 0), big.mark = ","),
    format(round(summary_data$n_condition_se, 0), big.mark = ",")
  )

  # Pivot wide
  if (by_region && "REGION" %in% names(summary_data)) {
    id_cols <- c("condition", "REGION")
  } else {
    id_cols <- "condition"
  }

  wide_data <- reshape(
    summary_data[, c(id_cols, "YEAR", "count_formatted")],
    idvar = id_cols,
    timevar = "YEAR",
    direction = "wide"
  )
  names(wide_data) <- gsub("count_formatted\\.", "", names(wide_data))

  # Format output
  if (format == "data.frame") return(wide_data)

  if (format == "gt") {
    gt::gt(wide_data) %>%
      gt::tab_header(title = "Estimated Hospitalizations (SE)") %>%
      gt::cols_label(condition = "Condition")
  } else if (format == "flextable") {
    flextable::flextable(wide_data) %>%
      flextable::autofit()
  }
}
