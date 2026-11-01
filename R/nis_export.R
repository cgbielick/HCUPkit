# =============================================================================
# Export Functions for NIS Analysis
#
# Functions for exporting tables and plots to various formats:
#   - Word documents (.docx)
#   - HTML files
#   - CSV/Excel files
#   - PNG/PDF images
#
# Dependencies: gt, flextable, officer, ggplot2
# =============================================================================

#' Export Table to File
#'
#' Exports a table object (gtsummary, gt, flextable, or data.frame) to
#' Word, HTML, CSV, or other formats.
#'
#' @param table Table object to export. Supports:
#'   - gtsummary tables (tbl_summary, tbl_svysummary, tbl_merge)
#'   - gt tables
#'   - flextable objects
#'   - data.frame/data.table
#' @param path Character. Output file path. Format determined by extension:
#'   - .docx: Word document
#'   - .html: HTML file
#'   - .csv: CSV file (data.frames only or converts table to data.frame)
#'   - .xlsx: Excel file (requires writexl package)
#'   - .png: PNG image
#'   - .pdf: PDF file
#' @param title Character. Optional title to add (for Word/HTML output)
#' @param overwrite Logical. Overwrite existing file (default: TRUE)
#'
#' @return Invisibly returns the path to the saved file
#'
#' @examples
#' \dontrun{
#' # Export gtsummary table to Word
#' tbl <- make_table1(survey, by = "anyOI")
#' export_table(tbl, "Table1.docx")
#'
#' # Export to HTML
#' export_table(tbl, "Table1.html")
#'
#' # Export rate data to CSV
#' export_table(rates_data, "rates.csv")
#'
#' # Export gt table to PNG
#' tbl <- make_rate_table(rates, format = "gt")
#' export_table(tbl, "Table2.png")
#' }
#'
#' @export
export_table <- function(table, path, title = NULL, overwrite = TRUE) {

  # Check if file exists
  if (file.exists(path) && !overwrite) {
    stop("File already exists: ", path, "\nSet overwrite = TRUE to replace.")
  }

  # Create directory if needed
  dir_path <- dirname(path)
  if (!dir.exists(dir_path) && dir_path != ".") {
    dir.create(dir_path, recursive = TRUE)
  }

  # Get file extension
  ext <- tolower(tools::file_ext(path))

  # Route to appropriate export function
  result <- switch(ext,
    "docx" = .export_to_docx(table, path, title),
    "html" = .export_to_html(table, path, title),
    "csv" = .export_to_csv(table, path),
    "xlsx" = .export_to_xlsx(table, path),
    "png" = .export_to_image(table, path, "png"),
    "pdf" = .export_to_image(table, path, "pdf"),
    stop("Unsupported file format: .", ext,
         "\nSupported: .docx, .html, .csv, .xlsx, .png, .pdf")
  )

  message("Table exported to: ", path)
  invisible(path)
}


#' Internal: Export to Word (.docx)
#' @keywords internal
.export_to_docx <- function(table, path, title = NULL) {

  # Handle different table types
  if (inherits(table, c("tbl_summary", "tbl_svysummary", "tbl_merge", "tbl_stack"))) {
    # gtsummary table - convert to gt then save
    if (!requireNamespace("gt", quietly = TRUE)) {
      stop("Package 'gt' required for Word export. Install with: install.packages('gt')")
    }
    gt_table <- gtsummary::as_gt(table)

    if (!is.null(title)) {
      gt_table <- gt_table %>% gt::tab_header(title = title)
    }

    gt::gtsave(gt_table, path)

  } else if (inherits(table, "gt_tbl")) {
    # gt table
    if (!is.null(title)) {
      table <- table %>% gt::tab_header(title = title)
    }
    gt::gtsave(table, path)

  } else if (inherits(table, "flextable")) {
    # flextable
    if (!requireNamespace("flextable", quietly = TRUE)) {
      stop("Package 'flextable' required")
    }
    flextable::save_as_docx(table, path = path)

  } else if (is.data.frame(table)) {
    # data.frame - convert to flextable first
    if (!requireNamespace("flextable", quietly = TRUE)) {
      stop("Package 'flextable' required for data.frame to Word export")
    }
    ft <- flextable::flextable(table) %>%
      flextable::autofit()
    flextable::save_as_docx(ft, path = path)

  } else {
    stop("Cannot export object of class: ", class(table)[1])
  }
}


#' Internal: Export to HTML
#' @keywords internal
.export_to_html <- function(table, path, title = NULL) {

  if (inherits(table, c("tbl_summary", "tbl_svysummary", "tbl_merge", "tbl_stack"))) {
    gt_table <- gtsummary::as_gt(table)
    if (!is.null(title)) {
      gt_table <- gt_table %>% gt::tab_header(title = title)
    }
    gt::gtsave(gt_table, path)

  } else if (inherits(table, "gt_tbl")) {
    if (!is.null(title)) {
      table <- table %>% gt::tab_header(title = title)
    }
    gt::gtsave(table, path)

  } else if (inherits(table, "flextable")) {
    flextable::save_as_html(table, path = path)

  } else if (is.data.frame(table)) {
    # Use gt for nice HTML
    if (requireNamespace("gt", quietly = TRUE)) {
      gt_table <- gt::gt(table)
      if (!is.null(title)) {
        gt_table <- gt_table %>% gt::tab_header(title = title)
      }
      gt::gtsave(gt_table, path)
    } else {
      # Fallback to basic HTML
      html_content <- paste0(
        "<html><head><style>",
        "table { border-collapse: collapse; width: 100%; }",
        "th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }",
        "th { background-color: #f2f2f2; }",
        "</style></head><body>",
        if (!is.null(title)) paste0("<h2>", title, "</h2>") else "",
        .df_to_html_table(table),
        "</body></html>"
      )
      writeLines(html_content, path)
    }

  } else {
    stop("Cannot export object of class: ", class(table)[1])
  }
}


#' Internal: Export to CSV
#' @keywords internal
.export_to_csv <- function(table, path) {

  # Convert to data.frame if needed
  if (inherits(table, c("tbl_summary", "tbl_svysummary", "tbl_merge"))) {
    # gtsummary - extract the data
    df <- gtsummary::as_tibble(table)
  } else if (inherits(table, "gt_tbl")) {
    # gt table - harder to extract, try to get underlying data
    warning("gt tables may not export cleanly to CSV. Consider using data.frame directly.")
    df <- table$`_data`
  } else if (inherits(table, "flextable")) {
    df <- table$body$dataset
  } else if (is.data.frame(table)) {
    df <- table
  } else {
    stop("Cannot convert to CSV: ", class(table)[1])
  }

  utils::write.csv(df, path, row.names = FALSE)
}


#' Internal: Export to Excel
#' @keywords internal
.export_to_xlsx <- function(table, path) {

  if (!requireNamespace("writexl", quietly = TRUE)) {
    stop("Package 'writexl' required for Excel export. Install with: install.packages('writexl')")
  }

  # Convert to data.frame
  if (inherits(table, c("tbl_summary", "tbl_svysummary", "tbl_merge"))) {
    df <- gtsummary::as_tibble(table)
  } else if (is.data.frame(table)) {
    df <- table
  } else {
    stop("Excel export requires data.frame or gtsummary table")
  }

  writexl::write_xlsx(df, path)
}


#' Internal: Export to image (PNG/PDF)
#' @keywords internal
.export_to_image <- function(table, path, format) {

  if (inherits(table, c("tbl_summary", "tbl_svysummary", "tbl_merge", "tbl_stack"))) {
    gt_table <- gtsummary::as_gt(table)
    gt::gtsave(gt_table, path)

  } else if (inherits(table, "gt_tbl")) {
    gt::gtsave(table, path)

  } else if (inherits(table, "flextable")) {
    flextable::save_as_image(table, path = path)

  } else {
    stop("Image export requires gt, gtsummary, or flextable object")
  }
}


#' Internal: Convert data.frame to HTML table string
#' @keywords internal
.df_to_html_table <- function(df) {
  # Header
  header <- paste0("<tr>", paste0("<th>", names(df), "</th>", collapse = ""), "</tr>")

 # Rows
  rows <- apply(df, 1, function(row) {
    paste0("<tr>", paste0("<td>", row, "</td>", collapse = ""), "</tr>")
  })

  paste0("<table>", header, paste(rows, collapse = ""), "</table>")
}


#' Export Plot to File
#'
#' Saves a ggplot2 plot to file with sensible defaults for publication.
#'
#' @param plot A ggplot2 object
#' @param path Character. Output file path. Format from extension:
#'   - .png: PNG image (default)
#'   - .pdf: PDF file
#'   - .svg: SVG file
#'   - .tiff: TIFF file (high quality for journals)
#' @param width Numeric. Width in inches (default: 8)
#' @param height Numeric. Height in inches (default: 6)
#' @param dpi Numeric. Resolution for raster formats (default: 300)
#' @param bg Character. Background color (default: "white")
#'
#' @return Invisibly returns the path
#'
#' @examples
#' \dontrun{
#' p <- plot_rate_trends(rates, color_by = "REGION")
#' export_plot(p, "Figure1.png")
#' export_plot(p, "Figure1.pdf", width = 10, height = 8)
#' }
#'
#' @export
export_plot <- function(plot,
                         path,
                         width = 8,
                         height = 6,
                         dpi = 300,
                         bg = "white") {

  if (!requireNamespace("ggplot2", quietly = TRUE)) {
    stop("Package 'ggplot2' required")
  }

  if (!inherits(plot, "ggplot")) {
    stop("plot must be a ggplot2 object")
  }

  # Create directory if needed
  dir_path <- dirname(path)
  if (!dir.exists(dir_path) && dir_path != ".") {
    dir.create(dir_path, recursive = TRUE)
  }

  ggplot2::ggsave(
    filename = path,
    plot = plot,
    width = width,
    height = height,
    dpi = dpi,
    bg = bg
  )

  message("Plot exported to: ", path)
  invisible(path)
}


#' Export Analysis Results Bundle
#'
#' Convenience function to export a complete set of analysis results
#' (tables, rates, plots) to a directory.
#'
#' @param rates Data frame with rate calculations
#' @param summaries Data frame with count summaries (optional)
#' @param table1 gtsummary Table 1 object (optional
#' @param plots List of ggplot objects (optional)
#' @param output_dir Character. Output directory path
#' @param prefix Character. Prefix for output files (default: "nis_analysis")
#' @param formats Character vector. Output formats: "docx", "html", "csv", "png"
#'
#' @return List of paths to exported files
#'
#' @examples
#' \dontrun{
#' export_results_bundle(
#'   rates = national_rates,
#'   table1 = tbl1,
#'   plots = list(trend = p_trend, compare = p_compare),
#'   output_dir = "output/manuscript",
#'   formats = c("docx", "csv", "png")
#' )
#' }
#'
#' @export
export_results_bundle <- function(rates = NULL,
                                   summaries = NULL,
                                   table1 = NULL,
                                   plots = NULL,
                                   output_dir,
                                   prefix = "nis_analysis",
                                   formats = c("docx", "csv")) {

  # Create output directory
  if (!dir.exists(output_dir)) {
    dir.create(output_dir, recursive = TRUE)
  }

  exported_files <- list()

  # Export rates
  if (!is.null(rates)) {
    if ("csv" %in% formats) {
      path <- file.path(output_dir, paste0(prefix, "_rates.csv"))
      export_table(rates, path)
      exported_files$rates_csv <- path
    }
    if ("docx" %in% formats) {
      rate_tbl <- make_rate_table(rates, format = "gt")
      path <- file.path(output_dir, paste0(prefix, "_rates.docx"))
      export_table(rate_tbl, path)
      exported_files$rates_docx <- path
    }
  }

  # Export summaries
  if (!is.null(summaries)) {
    if ("csv" %in% formats) {
      path <- file.path(output_dir, paste0(prefix, "_summaries.csv"))
      export_table(summaries, path)
      exported_files$summaries_csv <- path
    }
  }

  # Export Table 1
  if (!is.null(table1)) {
    if ("docx" %in% formats) {
      path <- file.path(output_dir, paste0(prefix, "_table1.docx"))
      export_table(table1, path)
      exported_files$table1_docx <- path
    }
    if ("html" %in% formats) {
      path <- file.path(output_dir, paste0(prefix, "_table1.html"))
      export_table(table1, path)
      exported_files$table1_html <- path
    }
  }

  # Export plots
  if (!is.null(plots) && "png" %in% formats) {
    for (name in names(plots)) {
      path <- file.path(output_dir, paste0(prefix, "_", name, ".png"))
      export_plot(plots[[name]], path)
      exported_files[[paste0("plot_", name)]] <- path
    }
  }

  message("\nExported ", length(exported_files), " files to: ", output_dir)
  invisible(exported_files)
}
