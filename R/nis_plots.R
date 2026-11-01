# =============================================================================
# Visualization Functions for NIS Analysis
#
# Functions for creating publication-ready plots from NIS rate data:
#   - Rate trend plots (time series)
#   - Regional comparison plots
#   - Condition comparison plots
#
# Dependencies: ggplot2, scales
# =============================================================================

#' Plot Rate Trends Over Time
#'
#' Creates a line plot of rates over time with confidence interval ribbons.
#' Designed for visualizing annual or quarterly hospitalization/mortality rates.
#'
#' @param rates_data Data frame with rate data. Must contain YEAR (or date column),
#'   rate column, and CI columns.
#' @param rate_col Character. Name of rate column (default: "hosp_rate")
#' @param ci_lower_col Character. Name of lower CI column (default: "hosp_rate_ci_lower")
#' @param ci_upper_col Character. Name of upper CI column (default: "hosp_rate_ci_upper")
#' @param time_col Character. Name of time column (default: "YEAR")
#' @param color_by Character. Variable to color lines by (e.g., "REGION", "condition").
#'   If NULL, single line is drawn.
#' @param facet_by Character. Variable to facet by. If NULL, no faceting.
#' @param conditions Character vector. Filter to specific conditions. If NULL, uses all.
#' @param show_ci Logical. Show confidence interval ribbons (default: TRUE)
#' @param title Character. Plot title. If NULL, auto-generated.
#' @param subtitle Character. Plot subtitle.
#' @param y_label Character. Y-axis label (default: "Rate per 100,000 PWH")
#' @param x_label Character. X-axis label (default: "Year")
#' @param theme Character. Theme style: "minimal" (default), "bw", "classic"
#' @param base_size Numeric. Base font size (default: 12)
#' @param colors Character vector. Custom colors for lines. If NULL, uses defaults.
#' @param legend_position Character. Legend position: "right" (default), "bottom", "none"
#'
#' @return A ggplot2 object
#'
#' @examples
#' \dontrun{
#' # Basic trend plot
#' plot_rate_trends(national_rates)
#'
#' # By region
#' plot_rate_trends(regional_rates, color_by = "REGION")
#'
#' # Faceted by condition
#' plot_rate_trends(rates, color_by = "REGION", facet_by = "condition")
#'
#' # Quarterly data
#' plot_rate_trends(quarterly_rates, time_col = "date")
#'
#' # Customize
#' plot_rate_trends(rates, color_by = "REGION", theme = "bw",
#'                  title = "OI Hospitalization Trends")
#' }
#'
#' @export
#' @importFrom ggplot2 ggplot aes geom_line geom_ribbon labs theme_minimal theme_bw theme_classic scale_color_manual scale_fill_manual facet_wrap theme element_text
plot_rate_trends <- function(rates_data,
                              rate_col = "hosp_rate",
                              ci_lower_col = "hosp_rate_ci_lower",
                              ci_upper_col = "hosp_rate_ci_upper",
                              time_col = "YEAR",
                              color_by = NULL,
                              facet_by = NULL,
                              conditions = NULL,
                              show_ci = TRUE,
                              title = NULL,
                              subtitle = NULL,
                              y_label = "Rate per 100,000 PWH",
                              x_label = "Year",
                              theme = "minimal",
                              base_size = 12,
                              colors = NULL,
                              legend_position = "right") {

  if (!requireNamespace("ggplot2", quietly = TRUE)) {
    stop("Package 'ggplot2' is required. Install with: install.packages('ggplot2')")
  }

  # Convert data.table to data.frame if needed
  if (inherits(rates_data, "data.table")) {
    rates_data <- as.data.frame(rates_data)
  }

  # Unlist any list columns
  list_cols <- sapply(rates_data, is.list)
  for (col in names(rates_data)[list_cols]) {
    rates_data[[col]] <- unlist(rates_data[[col]])
  }

  # Filter conditions if specified
  if (!is.null(conditions) && "condition" %in% names(rates_data)) {
    rates_data <- rates_data[rates_data$condition %in% conditions, ]
  }

  # Validate required columns
  required <- c(time_col, rate_col)
  if (show_ci) {
    required <- c(required, ci_lower_col, ci_upper_col)
  }
  missing <- setdiff(required, names(rates_data))
  if (length(missing) > 0) {
    stop("Required columns missing: ", paste(missing, collapse = ", "))
  }

  # Ensure numeric
  rates_data[[rate_col]] <- as.numeric(rates_data[[rate_col]])
  if (show_ci) {
    rates_data[[ci_lower_col]] <- as.numeric(rates_data[[ci_lower_col]])
    rates_data[[ci_upper_col]] <- as.numeric(rates_data[[ci_upper_col]])
  }

  # Build base plot
  if (!is.null(color_by)) {
    p <- ggplot2::ggplot(rates_data,
                         ggplot2::aes(x = .data[[time_col]],
                                      y = .data[[rate_col]],
                                      color = .data[[color_by]],
                                      fill = .data[[color_by]],
                                      group = .data[[color_by]]))
  } else {
    p <- ggplot2::ggplot(rates_data,
                         ggplot2::aes(x = .data[[time_col]],
                                      y = .data[[rate_col]]))
  }

  # Add CI ribbon
  if (show_ci) {
    p <- p + ggplot2::geom_ribbon(
      ggplot2::aes(ymin = .data[[ci_lower_col]],
                   ymax = .data[[ci_upper_col]]),
      alpha = 0.2,
      color = NA
    )
  }

  # Add line
  p <- p + ggplot2::geom_line(linewidth = 1)

  # Add points
  p <- p + ggplot2::geom_point(size = 2)

  # Labels
  if (is.null(title)) {
    title <- "Rate Trends Over Time"
  }

  p <- p + ggplot2::labs(
    title = title,
    subtitle = subtitle,
    x = x_label,
    y = y_label,
    color = color_by,
    fill = color_by
  )

  # Theme
  p <- p + switch(theme,
    "minimal" = ggplot2::theme_minimal(base_size = base_size),
    "bw" = ggplot2::theme_bw(base_size = base_size),
    "classic" = ggplot2::theme_classic(base_size = base_size),
    ggplot2::theme_minimal(base_size = base_size)
  )

  # Custom colors
  if (!is.null(colors) && !is.null(color_by)) {
    p <- p +
      ggplot2::scale_color_manual(values = colors) +
      ggplot2::scale_fill_manual(values = colors)
  } else if (!is.null(color_by)) {
    # Default regional colors
    if (color_by %in% c("REGION", "region")) {
      region_colors <- c(
        "Northeast" = "#1f78b4",
        "Midwest" = "#33a02c",
        "South" = "#e31a1c",
        "West" = "#ff7f00"
      )
      p <- p +
        ggplot2::scale_color_manual(values = region_colors) +
        ggplot2::scale_fill_manual(values = region_colors)
    }
  }

  # Faceting
  if (!is.null(facet_by)) {
    p <- p + ggplot2::facet_wrap(ggplot2::vars(.data[[facet_by]]), scales = "free_y")
  }

  # Legend position
  p <- p + ggplot2::theme(legend.position = legend_position)

  # Additional theme adjustments
  p <- p + ggplot2::theme(
    plot.title = ggplot2::element_text(face = "bold"),
    axis.text.x = ggplot2::element_text(angle = 45, hjust = 1)
  )

  return(p)
}


#' Plot Regional Rate Comparison
#'
#' Creates a faceted or grouped bar/line plot comparing rates across regions.
#'
#' @param rates_data Data frame with rate data
#' @param year Numeric. Specific year to show, or NULL for latest year
#' @param conditions Character vector. Conditions to include
#' @param plot_type Character. "bar" or "lollipop" (default: "bar")
#' @param show_ci Logical. Show error bars for CIs (default: TRUE)
#' @param title Character. Plot title
#' @param base_size Numeric. Base font size
#'
#' @return A ggplot2 object
#'
#' @examples
#' \dontrun{
#' # Compare regions for latest year
#' plot_rate_comparison(regional_rates, conditions = c("anyOI", "PJP"))
#'
#' # Specific year
#' plot_rate_comparison(regional_rates, year = 2020)
#' }
#'
#' @export
plot_rate_comparison <- function(rates_data,
                                  year = NULL,
                                  conditions = NULL,
                                  plot_type = "bar",
                                  show_ci = TRUE,
                                  title = NULL,
                                  base_size = 12) {

  if (!requireNamespace("ggplot2", quietly = TRUE)) {
    stop("Package 'ggplot2' required")
  }

  # Convert if needed
  if (inherits(rates_data, "data.table")) {
    rates_data <- as.data.frame(rates_data)
  }

  # Unlist list columns
  list_cols <- sapply(rates_data, is.list)
  for (col in names(rates_data)[list_cols]) {
    rates_data[[col]] <- unlist(rates_data[[col]])
  }

  # Filter to year
  if (is.null(year)) {
    year <- max(rates_data$YEAR, na.rm = TRUE)
  }
  rates_data <- rates_data[rates_data$YEAR == year, ]

  # Filter conditions
  if (!is.null(conditions)) {
    rates_data <- rates_data[rates_data$condition %in% conditions, ]
  }

  # Need REGION column
  if (!"REGION" %in% names(rates_data)) {
    stop("REGION column required for comparison plot")
  }

  # Ensure numeric
  rates_data$hosp_rate <- as.numeric(rates_data$hosp_rate)
  rates_data$hosp_rate_ci_lower <- as.numeric(rates_data$hosp_rate_ci_lower)
  rates_data$hosp_rate_ci_upper <- as.numeric(rates_data$hosp_rate_ci_upper)

  # Default title
  if (is.null(title)) {
    title <- paste0("Hospitalization Rates by Region (", year, ")")
  }

  # Regional colors
  region_colors <- c(
    "Northeast" = "#1f78b4",
    "Midwest" = "#33a02c",
    "South" = "#e31a1c",
    "West" = "#ff7f00"
  )

  # Build plot
  if (plot_type == "bar") {
    p <- ggplot2::ggplot(rates_data,
                         ggplot2::aes(x = REGION, y = hosp_rate, fill = REGION)) +
      ggplot2::geom_col(width = 0.7) +
      ggplot2::scale_fill_manual(values = region_colors)

    if (show_ci) {
      p <- p + ggplot2::geom_errorbar(
        ggplot2::aes(ymin = hosp_rate_ci_lower, ymax = hosp_rate_ci_upper),
        width = 0.2
      )
    }
  } else {
    # Lollipop
    p <- ggplot2::ggplot(rates_data,
                         ggplot2::aes(x = REGION, y = hosp_rate, color = REGION)) +
      ggplot2::geom_segment(ggplot2::aes(xend = REGION, y = 0, yend = hosp_rate),
                            linewidth = 1.5) +
      ggplot2::geom_point(size = 4) +
      ggplot2::scale_color_manual(values = region_colors)

    if (show_ci) {
      p <- p + ggplot2::geom_errorbar(
        ggplot2::aes(ymin = hosp_rate_ci_lower, ymax = hosp_rate_ci_upper),
        width = 0.2
      )
    }
  }

  # Facet by condition if multiple
  if (length(unique(rates_data$condition)) > 1) {
    p <- p + ggplot2::facet_wrap(~condition, scales = "free_y")
  }

  # Theme and labels
  p <- p +
    ggplot2::theme_minimal(base_size = base_size) +
    ggplot2::labs(
      title = title,
      x = NULL,
      y = "Rate per 100,000 PWH"
    ) +
    ggplot2::theme(
      legend.position = "none",
      plot.title = ggplot2::element_text(face = "bold"),
      axis.text.x = ggplot2::element_text(angle = 45, hjust = 1)
    )

  return(p)
}


#' Plot Condition Comparison
#'
#' Creates a horizontal bar plot or forest plot comparing rates across conditions.
#'
#' @param rates_data Data frame with rate data
#' @param year Numeric. Year to display (default: latest)
#' @param region Character. Region to filter to, or NULL for national
#' @param conditions Character vector. Conditions to include (in order)
#' @param show_ci Logical. Show CI whiskers
#' @param title Character. Plot title
#' @param base_size Numeric. Base font size
#'
#' @return A ggplot2 object
#'
#' @export
#'
#' @examples
#' \dontrun{
#' # Compare OI rates in the most recent year
#' plot_condition_comparison(rates_data, year = 2022)
#'
#' # Compare specific conditions
#' plot_condition_comparison(rates_data,
#'   conditions = c("PCP", "CMV", "Candida"))
#' }
plot_condition_comparison <- function(rates_data,
                                       year = NULL,
                                       region = NULL,
                                       conditions = NULL,
                                       show_ci = TRUE,
                                       title = NULL,
                                       base_size = 12) {

  if (!requireNamespace("ggplot2", quietly = TRUE)) {
    stop("Package 'ggplot2' required")
  }

  # Convert if needed
  if (inherits(rates_data, "data.table")) {
    rates_data <- as.data.frame(rates_data)
  }

  # Unlist list columns
  list_cols <- sapply(rates_data, is.list)
  for (col in names(rates_data)[list_cols]) {
    rates_data[[col]] <- unlist(rates_data[[col]])
  }

  # Filter year
  if (is.null(year)) {
    year <- max(rates_data$YEAR, na.rm = TRUE)
  }
  rates_data <- rates_data[rates_data$YEAR == year, ]

  # Filter region
  if (!is.null(region) && "REGION" %in% names(rates_data)) {
    rates_data <- rates_data[rates_data$REGION == region, ]
  }

  # Filter and order conditions
  if (!is.null(conditions)) {
    rates_data <- rates_data[rates_data$condition %in% conditions, ]
    rates_data$condition <- factor(rates_data$condition, levels = rev(conditions))
  } else {
    # Order by rate
    rates_data <- rates_data[order(rates_data$hosp_rate, decreasing = FALSE), ]
    rates_data$condition <- factor(rates_data$condition, levels = rates_data$condition)
  }

  # Ensure numeric
  rates_data$hosp_rate <- as.numeric(rates_data$hosp_rate)
  rates_data$hosp_rate_ci_lower <- as.numeric(rates_data$hosp_rate_ci_lower)
  rates_data$hosp_rate_ci_upper <- as.numeric(rates_data$hosp_rate_ci_upper)

  # Default title
  if (is.null(title)) {
    title_region <- if (!is.null(region)) paste0(" - ", region) else " - National"
    title <- paste0("Hospitalization Rates by Condition (", year, ")", title_region)
  }

  # Build plot
  p <- ggplot2::ggplot(rates_data,
                       ggplot2::aes(x = hosp_rate, y = condition)) +
    ggplot2::geom_point(size = 3, color = "#1f78b4")

  if (show_ci) {
    p <- p + ggplot2::geom_errorbarh(
      ggplot2::aes(xmin = hosp_rate_ci_lower, xmax = hosp_rate_ci_upper),
      height = 0.2,
      color = "#1f78b4"
    )
  }

  p <- p +
    ggplot2::theme_minimal(base_size = base_size) +
    ggplot2::labs(
      title = title,
      x = "Rate per 100,000 PWH",
      y = NULL
    ) +
    ggplot2::theme(
      plot.title = ggplot2::element_text(face = "bold"),
      panel.grid.major.y = ggplot2::element_blank()
    )

  return(p)
}


#' NIS Color Palettes
#'
#' Returns color palettes commonly used for NIS visualizations.
#'
#' @param palette Character. Palette name: "regions", "conditions", "sequential"
#' @param n Integer. Number of colors needed (for sequential palette)
#'
#' @return Named character vector of colors
#'
#' @examples
#' \dontrun{
#' nis_colors("regions")
#' nis_colors("sequential", n = 5)
#' }
#'
#' @export
nis_colors <- function(palette = "regions", n = NULL) {

  palettes <- list(
    regions = c(
      "Northeast" = "#1f78b4",
      "Midwest" = "#33a02c",
      "South" = "#e31a1c",
      "West" = "#ff7f00"
    ),
    conditions = c(
      "anyOI" = "#e41a1c",
      "PJP" = "#377eb8",
      "candida_eso" = "#4daf4a",
      "cryptococcosis" = "#984ea3",
      "cytomegalovirus" = "#ff7f00",
      "dissem_MAC" = "#a65628",
      "anyTB" = "#f781bf",
      "histoplasmosis" = "#999999"
    )
  )

  if (palette == "sequential") {
    if (is.null(n)) n <- 5
    return(grDevices::colorRampPalette(c("#fee5d9", "#fcae91", "#fb6a4a", "#de2d26", "#a50f15"))(n))
  }

  if (!palette %in% names(palettes)) {
    stop("Unknown palette: ", palette, ". Available: ", paste(names(palettes), collapse = ", "))
  }

  return(palettes[[palette]])
}


