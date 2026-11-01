# =============================================================================
# Trend Analysis Functions
#
# Functions for analyzing temporal trends in NIS data:
#   - Quasi-Poisson regression for rate/count trends
#   - Hierarchical trend tables for publications
#   - P-value and rate formatting utilities
#
# =============================================================================

#' Test for Linear Trend Using Quasi-Poisson Regression
#'
#' Fits a survey-weighted quasi-Poisson regression model to test for significant
#' linear trends over time. Uses [survey::svyglm()] to properly account for the
#' complex survey design of NIS data.
#'
#' @param survey_design Survey design object (from [survey::svydesign()]
#'   or [srvyr::as_survey_design()]). Required.
#' @param outcome_var Character. Name of the outcome variable to test.
#' @param year_var Character. Name of the year variable (default: "YEAR").
#' @param min_years Integer. Minimum years required for trend test (default: 4).
#' @param alpha Numeric. Significance level for trend classification (default: 0.05).
#'
#' @return A data.frame with columns:
#'   - estimate: Log-linear coefficient for year
#'   - std_error: Standard error of estimate
#'   - p_value: P-value for trend test
#'   - trend: Character description ("Increasing", "Decreasing", "No significant trend")
#'   - annual_pct_change: Approximate annual percent change ((exp(estimate) - 1) * 100)
#'   - dispersion: Estimated dispersion parameter (>1 indicates overdispersion)
#'   - method: "svyglm"
#'
#' @details
#' The function uses quasi-Poisson regression with a log link, which:
#' - Handles overdispersion common in count/rate data
#' - Tests for multiplicative (exponential) trends over time
#' - Is robust to non-normal residuals
#'
#' The model formula is: outcome ~ year_numeric
#' where year_numeric = year - min(year) to improve numerical stability.
#'
#' A positive coefficient indicates an increasing trend, negative indicates decreasing.
#' The p-value tests whether the coefficient is significantly different from zero.
#'
#' Returns "Insufficient data" if fewer than min_years observations with valid
#' (non-NA, positive) outcome values.
#'
#' After fitting, the function reports the dispersion parameter and checks for
#' non-linearity (quadratic year term). Warnings are issued if the linearity
#' assumption appears violated or if any year has fewer than 30 unweighted
#' observations.
#'
#' @examples
#' \dontrun{
#' # Test trend with survey design
#' result <- test_trend(
#'   survey_design = survey_obj,
#'   outcome_var = "hosp_rate"
#' )
#'
#' # Test all conditions by group (using data.table on aggregated results)
#' library(data.table)
#' trends <- rates[, test_trend(survey_obj, "hosp_rate"), by = .(condition, region)]
#' }
#'
#' @importFrom stats as.formula glm quasipoisson coef residuals
#' @export
test_trend <- function(survey_design,
                       outcome_var,
                       year_var = "YEAR",
                       min_years = 4,
                       alpha = 0.05) {

  if (is.null(survey_design)) {
    stop("NIS data requires survey design for valid inference. ",
         "Use process_parquet_to_survey() or srvyr::as_survey_design() first.",
         call. = FALSE)
  }

  # Extract variables from survey object
  if (inherits(survey_design, "tbl_svy")) {
    svy_data <- survey_design$variables
  } else if (inherits(survey_design, "survey.design")) {
    svy_data <- survey_design$variables
  } else {
    stop("survey_design must be a survey.design or tbl_svy object")
  }

  if (!outcome_var %in% names(svy_data)) {
    stop("outcome_var '", outcome_var, "' not found in survey design")
  }
  if (!year_var %in% names(svy_data)) {
    stop("year_var '", year_var, "' not found in survey design")
  }

  # Filter valid observations
  valid_idx <- !is.na(svy_data[[outcome_var]]) & svy_data[[outcome_var]] > 0
  n_years <- length(unique(svy_data[[year_var]][valid_idx]))

  if (n_years < min_years) {
    return(data.frame(
      estimate = NA_real_, std_error = NA_real_, p_value = NA_real_,
      trend = "Insufficient data", annual_pct_change = NA_real_,
      dispersion = NA_real_, method = "svyglm", stringsAsFactors = FALSE
    ))
  }

  # Check minimum observations per year
  year_counts <- table(svy_data[[year_var]][valid_idx])
  small_years <- year_counts[year_counts < 30]
  if (length(small_years) > 0) {
    warning("Years with fewer than 30 unweighted observations: ",
            paste(names(small_years), " (n=", small_years, ")", sep = "", collapse = ", "),
            ". Estimates may be unreliable.", call. = FALSE)
  }

  # Add centered year to survey design
  min_year <- min(svy_data[[year_var]], na.rm = TRUE)
  survey_design$variables$year_numeric <- survey_design$variables[[year_var]] - min_year

  # Subset to valid observations
  survey_sub <- subset(survey_design,
                       !is.na(survey_design$variables[[outcome_var]]) &
                         survey_design$variables[[outcome_var]] > 0)

  result <- tryCatch({
    model <- survey::svyglm(
      as.formula(paste0(outcome_var, " ~ year_numeric")),
      design = survey_sub,
      family = quasipoisson(link = "log")
    )

    coef_summary <- summary(model)$coefficients

    if (!"year_numeric" %in% rownames(coef_summary)) {
      return(data.frame(
        estimate = NA_real_, std_error = NA_real_, p_value = NA_real_,
        trend = "Model error: no year coefficient",
        annual_pct_change = NA_real_, dispersion = NA_real_,
        method = "svyglm", stringsAsFactors = FALSE
      ))
    }

    year_row <- coef_summary["year_numeric", ]
    estimate <- year_row["Estimate"]
    std_error <- year_row["Std. Error"]
    p_value <- year_row["Pr(>|t|)"]

    trend <- if (p_value < alpha) {
      if (estimate > 0) "Increasing" else "Decreasing"
    } else {
      "No significant trend"
    }

    annual_pct_change <- (exp(estimate) - 1) * 100

    # Overdispersion diagnostic
    dispersion <- tryCatch({
      pearson_resid <- residuals(model, type = "pearson")
      sum(pearson_resid^2) / model$df.residual
    }, error = function(e) NA_real_)

    if (!is.na(dispersion)) {
      if (dispersion > 1.5) {
        message("  Dispersion parameter: ", round(dispersion, 2),
                " (>1 confirms overdispersion, quasi-Poisson appropriate)")
      } else if (dispersion < 1.2) {
        message("  Dispersion parameter: ", round(dispersion, 2),
                " (near 1 -- standard Poisson would also be appropriate)")
      }
    }

    # Linearity check: test if quadratic term improves fit
    tryCatch({
      survey_sub$variables$year_numeric_sq <- survey_sub$variables$year_numeric^2
      model_quad <- survey::svyglm(
        as.formula(paste0(outcome_var, " ~ year_numeric + year_numeric_sq")),
        design = survey_sub,
        family = quasipoisson(link = "log")
      )
      quad_summary <- summary(model_quad)$coefficients
      if ("year_numeric_sq" %in% rownames(quad_summary)) {
        quad_p <- quad_summary["year_numeric_sq", "Pr(>|t|)"]
        if (!is.na(quad_p) && quad_p < 0.05) {
          warning("Non-linear trend detected (quadratic term p = ",
                  format(round(quad_p, 3), nsmall = 3),
                  "). Consider examining subperiods.", call. = FALSE)
        }
      }
    }, error = function(e) NULL)

    data.frame(
      estimate = estimate, std_error = std_error, p_value = p_value,
      trend = trend, annual_pct_change = annual_pct_change,
      dispersion = dispersion, method = "svyglm",
      stringsAsFactors = FALSE
    )
  }, error = function(e) {
    data.frame(
      estimate = NA_real_, std_error = NA_real_, p_value = NA_real_,
      trend = paste0("Error: ", substr(e$message, 1, 30)),
      annual_pct_change = NA_real_, dispersion = NA_real_,
      method = "svyglm", stringsAsFactors = FALSE
    )
  })

  return(result)
}


#' Calculate Trends for Multiple Groups
#'
#' Applies test_trend() across multiple groupings (conditions, regions, etc.)
#' and returns a combined data.table of results. Requires a survey design object
#' for proper variance estimation with NIS data.
#'
#' @param survey_design Survey design object (from [survey::svydesign()]
#'   or [srvyr::as_survey_design()]).
#' @param outcome_vars Character vector. Outcome variables to test (e.g., c("hosp_rate", "mortality_rate"))
#' @param group_vars Character vector. Grouping variables (e.g., c("condition", "region"))
#' @param year_var Character. Year column name (default: "YEAR")
#' @param min_years Integer. Minimum years for valid trend test (default: 4)
#' @param alpha Numeric. Significance level (default: 0.05)
#'
#' @return data.table with grouping columns plus trend results for each outcome
#'
#' @examples
#' \dontrun{
#' # Calculate trends for all conditions and regions
#' trends <- calculate_trends(
#'   survey_design = survey_obj,
#'   outcome_vars = c("hosp_rate", "mortality_rate"),
#'   group_vars = c("condition", "region")
#' )
#'
#' # Filter to significant trends
#' sig_trends <- trends[hosp_rate_p_value < 0.05]
#' }
#'
#' @export
calculate_trends <- function(survey_design,
                             outcome_vars,
                             group_vars,
                             year_var = "YEAR",
                             min_years = 4,
                             alpha = 0.05) {

  if (is.null(survey_design)) {
    stop("NIS data requires survey design for valid inference. ",
         "Use process_parquet_to_survey() or srvyr::as_survey_design() first.",
         call. = FALSE)
  }

  .check_state_level_vars(group_vars)

  # Extract data for grouping
  if (inherits(survey_design, "tbl_svy")) {
    data <- data.table::as.data.table(survey_design$variables)
  } else if (inherits(survey_design, "survey.design")) {
    data <- data.table::as.data.table(survey_design$variables)
  } else {
    stop("survey_design must be a survey.design or tbl_svy object")
  }

  # Validate inputs
  missing_cols <- setdiff(c(outcome_vars, group_vars, year_var), names(data))
  if (length(missing_cols) > 0) {
    stop("Columns not found in data: ", paste(missing_cols, collapse = ", "))
  }

  # Calculate trends by group for each outcome
  result_list <- lapply(outcome_vars, function(outcome) {

    message("Testing trends for: ", outcome)

    # Get unique groups
    groups <- unique(data[, group_vars, with = FALSE])

    trend_rows <- lapply(seq_len(nrow(groups)), function(i) {
      grp <- groups[i]

      # Build subset condition for this group
      keep_idx <- rep(TRUE, nrow(data))
      for (gv in group_vars) {
        keep_idx <- keep_idx & (data[[gv]] == grp[[gv]])
      }
      sub_design <- subset(survey_design, keep_idx)

      res <- test_trend(sub_design, outcome, year_var, min_years, alpha)
      names(res) <- paste0(outcome, "_", names(res))
      cbind(grp, res)
    })

    data.table::rbindlist(trend_rows)
  })

  # Merge all outcomes
  result <- result_list[[1]]
  if (length(result_list) > 1) {
    for (i in 2:length(result_list)) {
      result <- merge(result, result_list[[i]], by = group_vars)
    }
  }

  return(result)
}


#' Format P-Value for Display
#'
#' Formats p-values for publication with appropriate precision and
#' standard notation for very small values.
#'
#' @param p Numeric vector. P-values to format
#' @param threshold Numeric. Values below this shown as "<threshold" (default: 0.001)
#' @param digits Integer. Decimal places for values >= threshold (default: 3)
#'
#' @return Character vector of formatted p-values
#'
#' @examples
#' format_pval(0.0001)  # "<0.001"
#' format_pval(0.045)   # "0.045"
#' format_pval(0.5)     # "0.50"
#' format_pval(c(0.0001, 0.03, NA))  # c("<0.001", "0.030", "")
#'
#' @export
format_pval <- function(p, threshold = 0.001, digits = 3) {
  vapply(p, function(x) {
    if (is.na(x)) return("")
    if (x < threshold) return(paste0("<", threshold))
    format(round(x, digits), nsmall = digits)
  }, character(1))
}


#' Make Hierarchical Trend Table
#'
#' Creates a publication-ready hierarchical table showing trends across
#' years with nested structure (condition -> rate type -> region).
#'
#' @param data Data frame with columns: YEAR, condition, and formatted value columns
#' @param conditions Character vector. Conditions to include, in display order
#' @param condition_labels Named character vector. Display names for conditions
#' @param value_cols Named list. Value columns to include and their display labels
#'   Example: list(hosp_rate = "Hospitalization Rate", mortality_rate = "Mortality Rate")
#' @param trend_data Data frame. Trend test results with p-values by condition/region
#' @param regions Character vector. Regions to include, in display order
#' @param region_col Character. Column name for region (default: "region")
#' @param format Character. Output format: "data.frame", "flextable", or "gt"
#'
#' @return Hierarchical table in specified format
#'
#' @details
#' Creates a nested table structure:
#' - Level 1: Condition name (bold, shaded background)
#' - Level 2: Rate type (italic)
#' - Level 3: Regional values with trend p-values
#'
#' The resulting table is suitable for journal submission with proper
#' hierarchy and formatting.
#'
#' @examples
#' \dontrun{
#' # Basic usage
#' tbl <- make_trend_table(
#'   data = all_rates,
#'   conditions = c("anyOI", "PJP", "candida_eso"),
#'   condition_labels = c(anyOI = "Any OI", PJP = "PJP", candida_eso = "Esophageal Candidiasis"),
#'   value_cols = list(hosp_rate_formatted = "Hospitalization Rate"),
#'   trend_data = rate_trends,
#'   regions = c("Northeast", "Midwest", "South", "West")
#' )
#'
#' # Export to Word
#' export_table(tbl, "Table2.docx")
#' }
#'
#' @export
make_trend_table <- function(data,
                             conditions,
                             condition_labels = NULL,
                             value_cols,
                             trend_data = NULL,
                             regions = c("Northeast", "Midwest", "South", "West"),
                             region_col = "region",
                             format = "flextable") {

  # Input validation
  if (!is.data.frame(data)) {
    stop("'data' must be a data.frame")
  }

  if (!inherits(data, "data.table")) {
    data <- data.table::as.data.table(data)
  }

  # Default condition labels
  if (is.null(condition_labels)) {
    condition_labels <- setNames(conditions, conditions)
  }

  # Get years from data
  years <- sort(unique(data$YEAR))

  # Build hierarchical rows
  table_rows <- list()

  for (cond in conditions) {

    cond_label <- if (cond %in% names(condition_labels)) {
      condition_labels[[cond]]
    } else {
      cond
    }

    # Condition header row
    header_row <- data.frame(
      row_label = cond_label,
      row_type = "condition",
      stringsAsFactors = FALSE
    )
    for (yr in years) header_row[[as.character(yr)]] <- ""
    header_row$trend_p <- ""
    table_rows[[length(table_rows) + 1]] <- header_row

    # Each value column (rate type)
    for (val_col in names(value_cols)) {

      val_label <- value_cols[[val_col]]

      # Rate type header
      rate_header <- data.frame(
        row_label = paste0("  ", val_label),
        row_type = "rate_header",
        stringsAsFactors = FALSE
      )
      for (yr in years) rate_header[[as.character(yr)]] <- ""
      rate_header$trend_p <- ""
      table_rows[[length(table_rows) + 1]] <- rate_header

      # Regional rows
      for (reg in regions) {
        reg_data <- data[condition == cond & get(region_col) == reg]

        if (nrow(reg_data) > 0) {
          region_row <- data.frame(
            row_label = paste0("    ", reg),
            row_type = "data",
            stringsAsFactors = FALSE
          )

          for (yr in years) {
            val <- reg_data[YEAR == yr, get(val_col)]
            region_row[[as.character(yr)]] <- if (length(val) > 0 && !is.na(val)) val else ""
          }

          # Add p-value if trend data provided
          if (!is.null(trend_data)) {
            # Try to find matching trend
            p_col <- paste0(gsub("_formatted$", "", val_col), "_p_value")
            if (p_col %in% names(trend_data)) {
              trend_row <- trend_data[condition == cond & get(region_col) == reg]
              if (nrow(trend_row) > 0) {
                region_row$trend_p <- format_pval(trend_row[[p_col]])
              } else {
                region_row$trend_p <- ""
              }
            } else {
              region_row$trend_p <- ""
            }
          } else {
            region_row$trend_p <- ""
          }

          table_rows[[length(table_rows) + 1]] <- region_row
        }
      }
    }
  }

  # Combine rows
  result <- do.call(rbind, table_rows)

  # Return based on format
  if (format == "data.frame") {
    return(result)
  }

  if (format == "flextable") {
    if (!requireNamespace("flextable", quietly = TRUE)) {
      stop("Package 'flextable' required. Install with: install.packages('flextable')")
    }

    year_cols <- as.character(years)

    ft <- result %>%
      dplyr::select(-row_type) %>%
      flextable::flextable(col_keys = c("row_label", year_cols, "trend_p")) %>%
      flextable::set_header_labels(row_label = "", trend_p = "P-value") %>%
      flextable::theme_booktabs() %>%
      flextable::fontsize(size = 9, part = "all") %>%
      flextable::align(align = "center", part = "header") %>%
      flextable::align(j = "row_label", align = "left", part = "body") %>%
      flextable::align(j = year_cols, align = "center", part = "body") %>%
      flextable::align(j = "trend_p", align = "center", part = "body") %>%
      flextable::width(j = "row_label", width = 2.2) %>%
      flextable::width(j = year_cols, width = 1.0) %>%
      flextable::width(j = "trend_p", width = 0.7)

    # Style condition headers
    condition_rows <- which(result$row_type == "condition")
    if (length(condition_rows) > 0) {
      ft <- ft %>%
        flextable::bold(i = condition_rows, bold = TRUE) %>%
        flextable::bg(i = condition_rows, bg = "#f0f0f0")
    }

    # Style rate type headers
    rate_header_rows <- which(result$row_type == "rate_header")
    if (length(rate_header_rows) > 0) {
      ft <- ft %>%
        flextable::italic(i = rate_header_rows, italic = TRUE)
    }

    return(ft)
  }

  if (format == "gt") {
    if (!requireNamespace("gt", quietly = TRUE)) {
      stop("Package 'gt' required. Install with: install.packages('gt')")
    }

    gt::gt(result %>% dplyr::select(-row_type)) %>%
      gt::cols_label(row_label = "", trend_p = "P-value")
  }

  stop("format must be 'data.frame', 'flextable', or 'gt'")
}


#' Format Rate with Confidence Interval
#'
#' Formats a rate value with its confidence interval for publication.
#'
#' @param rate Numeric. The rate estimate
#' @param ci_lower Numeric. Lower bound of confidence interval
#' @param ci_upper Numeric. Upper bound of confidence interval
#' @param digits Integer. Decimal places (default: 1)
#' @param big_mark Character. Thousands separator (default: ",")
#'
#' @return Character string in format "rate (ci_lower-ci_upper)"
#'
#' @examples
#' format_rate_ci(1286.2, 1168.5, 1403.9)
#' # "1,286.2 (1,168.5-1,403.9)"
#'
#' @export
format_rate_ci <- function(rate, ci_lower, ci_upper, digits = 1, big_mark = ",") {
  ifelse(
    is.na(rate),
    "",
    paste0(
      format(round(rate, digits), nsmall = digits, big.mark = big_mark),
      " (",
      format(round(ci_lower, digits), nsmall = digits, big.mark = big_mark),
      "-",
      format(round(ci_upper, digits), nsmall = digits, big.mark = big_mark),
      ")"
    )
  )
}


#' Format Count with Confidence Interval
#'
#' Formats a count estimate with confidence interval derived from standard error.
#'
#' @param count Numeric. The count estimate
#' @param se Numeric. Standard error of the count
#' @param ci_level Numeric. Confidence level (default: 0.95 for 95% CI)
#' @param big_mark Character. Thousands separator (default: ",")
#'
#' @return Character string in format "count (ci_lower-ci_upper)"
#'
#' @details
#' Confidence interval calculated as: count +/- z * se
#' where z is the appropriate quantile for the confidence level.
#' Lower bound is forced to be non-negative.
#'
#' @examples
#' format_count_ci(15000, 1200)
#' # "15,000 (12,648-17,352)"
#'
#' @export
format_count_ci <- function(count, se, ci_level = 0.95, big_mark = ",") {
  z <- qnorm(1 - (1 - ci_level) / 2)
  ci_lower <- pmax(0, count - z * se)
  ci_upper <- count + z * se

  ifelse(
    is.na(count),
    "",
    paste0(
      format(round(count, 0), big.mark = big_mark),
      " (",
      format(round(ci_lower, 0), big.mark = big_mark),
      "-",
      format(round(ci_upper, 0), big.mark = big_mark),
      ")"
    )
  )
}


#' Plot Rate Trend Over Time
#'
#' Creates a ggplot2 visualization of rate trends with confidence intervals.
#' Supports faceting by condition and coloring by group (e.g., region).
#'
#' @param data Data frame with rate data. Must contain year and rate columns.
#' @param rate_col Character. Column name for rate values (default: "hosp_rate")
#' @param ci_lower_col Character. Column for CI lower bound (default: "hosp_rate_ci_lower")
#' @param ci_upper_col Character. Column for CI upper bound (default: "hosp_rate_ci_upper")
#' @param year_col Character. Column for year (default: "YEAR")
#' @param color_by Character. Column to color lines by (e.g., "region", "condition"). NULL for single line.
#' @param facet_by Character. Column to facet by. NULL for single panel.
#' @param title Character. Plot title. NULL for no title.
#' @param y_label Character. Y-axis label (default: "Rate per 100,000 PWH")
#' @param show_ci Logical. Show confidence interval ribbon (default: TRUE)
#' @param show_points Logical. Show data points (default: TRUE)
#' @param ci_alpha Numeric. Transparency of CI ribbon (default: 0.2)
#' @param line_size Numeric. Line width (default: 1)
#' @param point_size Numeric. Point size (default: 2)
#' @param scales Character. Scales for facets: "fixed", "free", "free_x", "free_y" (default: "free_y")
#' @param ncol Integer. Number of facet columns. NULL for auto.
#'
#' @return A ggplot2 object
#'
#' @examples
#' \dontrun{
#' # Single condition, colored by region
#' plot_trend(
#'   data = rates[condition == "PJP"],
#'   color_by = "region",
#'   title = "PJP Hospitalization Rates by Region"
#' )
#'
#' # Multiple conditions, faceted
#' plot_trend(
#'   data = rates[condition %in% c("PJP", "candida_eso", "cryptococcosis")],
#'   facet_by = "condition",
#'   color_by = "region"
#' )
#'
#' # National trend only
#' plot_trend(
#'   data = national_rates[condition == "anyOI"],
#'   title = "Any OI National Trend"
#' )
#'
#' # Save to file
#' p <- plot_trend(rates, facet_by = "condition")
#' export_plot(p, "Figure1_trends.png", width = 12, height = 8)
#' }
#'
#' @export
#' @importFrom ggplot2 ggplot aes geom_line geom_ribbon geom_point labs theme_minimal facet_wrap scale_color_brewer
plot_trend <- function(data,
                       rate_col = "hosp_rate",
                       ci_lower_col = "hosp_rate_ci_lower",
                       ci_upper_col = "hosp_rate_ci_upper",
                       year_col = "YEAR",
                       color_by = NULL,
                       facet_by = NULL,
                       title = NULL,
                       y_label = "Rate per 100,000 PWH",
                       show_ci = TRUE,
                       show_points = TRUE,
                       ci_alpha = 0.2,
                       line_size = 1,
                       point_size = 2,
                       scales = "free_y",
                       ncol = NULL) {

  if (!requireNamespace("ggplot2", quietly = TRUE)) {
    stop("Package 'ggplot2' required. Install with: install.packages('ggplot2')")
  }

  # Validate required columns
  required_cols <- c(rate_col, year_col)
  if (show_ci) {
    required_cols <- c(required_cols, ci_lower_col, ci_upper_col)
  }

  missing_cols <- setdiff(required_cols, names(data))
  if (length(missing_cols) > 0) {
    stop("Required columns not found: ", paste(missing_cols, collapse = ", "))
  }

  # Convert to data.frame if data.table
  if (inherits(data, "data.table")) {
    data <- as.data.frame(data)
  }

  # Filter out rows with NA rates
  data <- data[!is.na(data[[rate_col]]), ]

  # Build base plot
  if (!is.null(color_by)) {
    p <- ggplot2::ggplot(data, ggplot2::aes(
      x = .data[[year_col]],
      y = .data[[rate_col]],
      color = .data[[color_by]],
      fill = .data[[color_by]],
      group = .data[[color_by]]
    ))
  } else {
    p <- ggplot2::ggplot(data, ggplot2::aes(
      x = .data[[year_col]],
      y = .data[[rate_col]]
    ))
  }

  # Add CI ribbon
  if (show_ci) {
    p <- p + ggplot2::geom_ribbon(
      ggplot2::aes(
        ymin = .data[[ci_lower_col]],
        ymax = .data[[ci_upper_col]]
      ),
      alpha = ci_alpha,
      color = NA
    )
  }

  # Add line
  p <- p + ggplot2::geom_line(linewidth = line_size)

  # Add points
  if (show_points) {
    p <- p + ggplot2::geom_point(size = point_size)
  }

  # Add faceting
  if (!is.null(facet_by)) {
    if (is.null(ncol)) {
      p <- p + ggplot2::facet_wrap(ggplot2::vars(.data[[facet_by]]), scales = scales)
    } else {
      p <- p + ggplot2::facet_wrap(ggplot2::vars(.data[[facet_by]]), scales = scales, ncol = ncol)
    }
  }

  # Labels and theme
  p <- p +
    ggplot2::labs(
      title = title,
      x = "Year",
      y = y_label,
      color = color_by,
      fill = color_by
    ) +
    ggplot2::theme_minimal() +
    ggplot2::theme(
      legend.position = "bottom",
      panel.grid.minor = ggplot2::element_blank()
    )

  # Use a nice color palette if coloring
  if (!is.null(color_by)) {
    n_colors <- length(unique(data[[color_by]]))
    if (n_colors <= 8) {
      p <- p + ggplot2::scale_color_brewer(palette = "Set2") +
        ggplot2::scale_fill_brewer(palette = "Set2")
    }
  }

  return(p)
}


#' Compare Trends Between Two Groups
#'
#' Tests whether the temporal trend differs significantly between two groups
#' using an interaction term in survey-weighted quasi-Poisson regression.
#'
#' @param survey_design Survey design object (from [survey::svydesign()]
#'   or [srvyr::as_survey_design()]). Required.
#' @param outcome_var Character. Name of the outcome variable
#' @param year_var Character. Name of the year variable (default: "YEAR")
#' @param group_var Character. Name of the grouping variable (e.g., "region")
#' @param group1 Value identifying the first group
#' @param group2 Value identifying the second group
#' @param alpha Numeric. Significance level (default: 0.05)
#'
#' @return A data.frame with:
#'   - group1, group2: The compared groups
#'   - group1_estimate, group2_estimate: Trend coefficients for each group
#'   - group1_annual_pct, group2_annual_pct: Annual percent change for each
#'   - interaction_estimate: Difference in trends
#'   - interaction_se: Standard error of difference
#'   - interaction_p: P-value for trend difference
#'   - conclusion: Text description of result
#'   - method: "svyglm"
#'
#' @details
#' The function fits a model: outcome ~ year * group
#' where the interaction term tests whether the slopes differ.
#'
#' A significant interaction (p < alpha) indicates the trends are
#' statistically different between groups.
#'
#' @examples
#' \dontrun{
#' # Compare South vs Northeast trends
#' result <- compare_trends(
#'   survey_design = survey_obj,
#'   outcome_var = "hosp_rate",
#'   group_var = "region",
#'   group1 = "South",
#'   group2 = "Northeast"
#' )
#'
#' print(result$conclusion)
#' # "Trends differ significantly (p = 0.023): South increasing faster than Northeast"
#' }
#'
#' @export
compare_trends <- function(survey_design,
                           outcome_var,
                           year_var = "YEAR",
                           group_var,
                           group1,
                           group2,
                           alpha = 0.05) {

  if (is.null(survey_design)) {
    stop("NIS data requires survey design for valid inference. ",
         "Use process_parquet_to_survey() or srvyr::as_survey_design() first.",
         call. = FALSE)
  }

  if (inherits(survey_design, "tbl_svy")) {
    svy_data <- survey_design$variables
  } else if (inherits(survey_design, "survey.design")) {
    svy_data <- survey_design$variables
  } else {
    stop("survey_design must be a survey.design or tbl_svy object")
  }

  required_cols <- c(outcome_var, year_var, group_var)
  missing_cols <- setdiff(required_cols, names(svy_data))
  if (length(missing_cols) > 0) {
    stop("Required columns not found in survey design: ",
         paste(missing_cols, collapse = ", "))
  }

  # Subset to the two groups with valid outcomes
  keep_idx <- svy_data[[group_var]] %in% c(group1, group2) &
    !is.na(svy_data[[outcome_var]]) & svy_data[[outcome_var]] > 0
  survey_sub <- subset(survey_design, keep_idx)
  sub_data <- survey_sub$variables

  n1 <- sum(sub_data[[group_var]] == group1)
  n2 <- sum(sub_data[[group_var]] == group2)

  if (n1 < 4 || n2 < 4) {
    return(data.frame(
      group1 = group1, group2 = group2,
      group1_estimate = NA_real_, group2_estimate = NA_real_,
      group1_annual_pct = NA_real_, group2_annual_pct = NA_real_,
      interaction_estimate = NA_real_, interaction_se = NA_real_,
      interaction_p = NA_real_,
      conclusion = "Insufficient data for comparison",
      method = "svyglm", stringsAsFactors = FALSE
    ))
  }

  min_year <- min(sub_data[[year_var]], na.rm = TRUE)
  survey_sub$variables$year_numeric <- survey_sub$variables[[year_var]] - min_year
  survey_sub$variables$group_factor <- factor(
    survey_sub$variables[[group_var]], levels = c(group1, group2)
  )

  result <- tryCatch({
    model <- survey::svyglm(
      as.formula(paste0(outcome_var, " ~ year_numeric * group_factor")),
      design = survey_sub,
      family = quasipoisson(link = "log")
    )

    coefs <- summary(model)$coefficients
    year_coef <- coefs["year_numeric", "Estimate"]

    int_row <- paste0("year_numeric:group_factor", group2)
    if (!int_row %in% rownames(coefs)) {
      int_row <- grep("year_numeric:", rownames(coefs), value = TRUE)[1]
    }

    if (is.na(int_row) || !int_row %in% rownames(coefs)) {
      return(data.frame(
        group1 = group1, group2 = group2,
        group1_estimate = year_coef, group2_estimate = NA_real_,
        group1_annual_pct = (exp(year_coef) - 1) * 100,
        group2_annual_pct = NA_real_,
        interaction_estimate = NA_real_, interaction_se = NA_real_,
        interaction_p = NA_real_,
        conclusion = "Could not extract interaction term",
        method = "svyglm", stringsAsFactors = FALSE
      ))
    }

    int_coef <- coefs[int_row, "Estimate"]
    int_se <- coefs[int_row, "Std. Error"]
    int_p <- coefs[int_row, "Pr(>|t|)"]

    group1_est <- year_coef
    group2_est <- year_coef + int_coef
    group1_pct <- (exp(group1_est) - 1) * 100
    group2_pct <- (exp(group2_est) - 1) * 100

    if (int_p < alpha) {
      if (int_coef > 0) {
        conclusion <- sprintf(
          "Trends differ significantly (p = %s): %s trend steeper than %s",
          format_pval(int_p), group2, group1)
      } else {
        conclusion <- sprintf(
          "Trends differ significantly (p = %s): %s trend steeper than %s",
          format_pval(int_p), group1, group2)
      }
    } else {
      conclusion <- sprintf("No significant difference in trends (p = %s)",
                            format_pval(int_p))
    }

    data.frame(
      group1 = group1, group2 = group2,
      group1_estimate = group1_est, group2_estimate = group2_est,
      group1_annual_pct = group1_pct, group2_annual_pct = group2_pct,
      interaction_estimate = int_coef, interaction_se = int_se,
      interaction_p = int_p, conclusion = conclusion,
      method = "svyglm", stringsAsFactors = FALSE
    )
  }, error = function(e) {
    data.frame(
      group1 = group1, group2 = group2,
      group1_estimate = NA_real_, group2_estimate = NA_real_,
      group1_annual_pct = NA_real_, group2_annual_pct = NA_real_,
      interaction_estimate = NA_real_, interaction_se = NA_real_,
      interaction_p = NA_real_,
      conclusion = paste0("Error: ", substr(e$message, 1, 50)),
      method = "svyglm", stringsAsFactors = FALSE
    )
  })

  return(result)
}


#' Fit Survey-Weighted GLM for NIS Data
#'
#' @description
#' `r lifecycle::badge("experimental")`
#'
#' User-facing wrapper around [survey::svyglm()] with NIS-appropriate defaults.
#' Provides a convenient interface for fitting generalized linear models that
#' account for the complex survey design of NIS data.
#'
#' @param formula Model formula (e.g., `outcome ~ year + age + region`)
#' @param design Survey design object (from [survey::svydesign()],
#'   [srvyr::as_survey_design()], or [process_parquet_to_survey()])
#' @param family GLM family (default: [quasipoisson()])
#' @param ... Additional arguments passed to [survey::svyglm()]
#'
#' @return A `svyglm` model object
#'
#' @details
#' This is a thin convenience wrapper that:
#' 1. Validates the survey design object
#' 2. Sets [quasipoisson()] as the default family (appropriate for NIS
#'    count/rate data which is typically overdispersed)
#' 3. Passes through to [survey::svyglm()]
#'
#' For trend testing specifically, use [test_trend()] or [compare_trends()]
#' with the `survey_design` parameter instead.
#'
#' @examples
#' \dontrun{
#' # Fit a model for hospitalization rates
#' model <- fit_survey_model(
#'   hosp_rate ~ YEAR + REGION + AGE_grp,
#'   design = survey_obj
#' )
#' summary(model)
#'
#' # Poisson family for count data
#' model <- fit_survey_model(
#'   n_condition ~ YEAR * REGION,
#'   design = survey_obj,
#'   family = quasipoisson()
#' )
#' }
#'
#' @export
fit_survey_model <- function(formula,
                              design,
                              family = quasipoisson(),
                              ...) {

  if (!inherits(design, c("survey.design", "tbl_svy"))) {
    stop("design must be a survey.design or tbl_svy object.\n",
         "Create one with process_parquet_to_survey() or create_survey_object().")
  }

  survey::svyglm(formula = formula, design = design, family = family, ...)
}
