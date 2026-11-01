#' Generate Supplementary ICD Code Table
#'
#' Creates a Word document table listing ICD-9-CM and ICD-10-CM codes used for
#' each condition, with HCUP-sourced descriptions. Intended for manuscript
#' supplementary materials.
#'
#' @param conditions Character vector of condition names from \code{icd_code_library}.
#'   Group names (e.g., "opp_infections") are expanded to their constituent conditions.
#' @param output_file Character. Path to output Word (.docx) file.
#' @param title Character. Title for the table. Default: "Supplementary Table: ICD Code Definitions".
#' @return Invisible path to the output file.
#'
#' @details
#' Each row contains:
#' \itemize{
#'   \item Condition name (with CCS/CCSR source annotation where applicable)
#'   \item ICD-9-CM codes with HCUP descriptions (one per line)
#'   \item ICD-10-CM codes with HCUP descriptions (one per line)
#' }
#'
#' Requires \pkg{flextable} and \pkg{officer} packages (listed in Suggests).
#'
#' @examples
#' \dontrun{
#' generate_icd_table(
#'   conditions = c("HIV", "PJP", "anyTB"),
#'   output_file = "output/Supplementary_ICD_Table.docx"
#' )
#' }
#'
#' @export
generate_icd_table <- function(conditions,
                                output_file,
                                title = "Supplementary Table: ICD Code Definitions") {

  if (!requireNamespace("flextable", quietly = TRUE)) {
    stop("Package 'flextable' is required. Install with: install.packages('flextable')")
  }
  if (!requireNamespace("officer", quietly = TRUE)) {
    stop("Package 'officer' is required. Install with: install.packages('officer')")
  }

  # Expand groups to individual conditions
  expanded <- character()
  for (cond in conditions) {
    if (!cond %in% names(icd_code_library)) {
      stop("Unknown condition: '", cond, "'. Use list_conditions() to see available conditions.")
    }
    entry <- icd_code_library[[cond]]
    if (!is.null(entry$group)) {
      expanded <- c(expanded, entry$group)
    } else {
      expanded <- c(expanded, cond)
    }
  }
  expanded <- unique(expanded)

  # Build table data
  rows <- lapply(expanded, function(cond) {
    entry <- icd_code_library[[cond]]

    # Condition name with CCS/CCSR annotation
    display_name <- if (cond %in% names(condition_labels)) {
      condition_labels[cond]
    } else {
      cond
    }

    # Add CCS/CCSR source info
    source_parts <- c()
    if (!is.null(entry$ccs)) {
      source_parts <- c(source_parts, paste0("CCS ", paste(entry$ccs, collapse = ", ")))
    }
    if (!is.null(entry$ccsr)) {
      source_parts <- c(source_parts, paste0("CCSR ", paste(entry$ccsr, collapse = ", ")))
    }
    if (length(source_parts) > 0) {
      display_name <- paste0(display_name, "\n(mapped from ", paste(source_parts, collapse = " / "), ")")
    }

    # Format ICD-9 codes with descriptions
    icd9_text <- ""
    if (length(entry$icd9) > 0) {
      descs <- get_icd_description(entry$icd9, version = "icd9")
      icd9_lines <- vapply(seq_along(entry$icd9), function(i) {
        code <- entry$icd9[i]
        desc <- descs[code]
        if (is.na(desc)) code else paste0(code, " - ", desc)
      }, character(1))
      icd9_text <- paste(icd9_lines, collapse = "\n")
    }

    # Format ICD-10 codes with descriptions
    icd10_text <- ""
    if (length(entry$icd10) > 0) {
      descs <- get_icd_description(entry$icd10, version = "icd10")
      icd10_lines <- vapply(seq_along(entry$icd10), function(i) {
        code <- entry$icd10[i]
        desc <- descs[code]
        if (is.na(desc)) code else paste0(code, " - ", desc)
      }, character(1))
      icd10_text <- paste(icd10_lines, collapse = "\n")
    }

    data.frame(
      Condition = display_name,
      ICD9 = icd9_text,
      ICD10 = icd10_text,
      stringsAsFactors = FALSE
    )
  })

  table_df <- do.call(rbind, rows)

  # Build flextable
  ft <- flextable::flextable(table_df)

  # Set column headers
  ft <- flextable::set_header_labels(
    ft,
    Condition = "Condition",
    ICD9 = "ICD-9-CM Codes\n(NIS stores codes without decimal points)",
    ICD10 = "ICD-10-CM Codes\n(NIS stores codes without decimal points)"
  )

  # Formatting
  ft <- flextable::fontsize(ft, size = 8, part = "body")
  ft <- flextable::fontsize(ft, size = 9, part = "header")
  ft <- flextable::bold(ft, part = "header")
  ft <- flextable::valign(ft, valign = "top", part = "body")
  ft <- flextable::width(ft, j = 1, width = 1.8)
  ft <- flextable::width(ft, j = 2, width = 2.8)
  ft <- flextable::width(ft, j = 3, width = 2.8)
  ft <- flextable::border_inner(ft, border = officer::fp_border(color = "gray70"))
  ft <- flextable::border_outer(ft, border = officer::fp_border(color = "gray30", width = 1.5))

  # Add title
  ft <- flextable::add_header_lines(ft, values = title)
  ft <- flextable::bold(ft, i = 1, part = "header")
  ft <- flextable::fontsize(ft, i = 1, size = 11, part = "header")

  # Set landscape orientation for wide table
  sect_properties <- officer::prop_section(
    page_size = officer::page_size(orient = "landscape")
  )

  # Ensure output directory exists
  out_dir <- dirname(output_file)
  if (!dir.exists(out_dir)) {
    dir.create(out_dir, recursive = TRUE)
  }

  # Save
  flextable::save_as_docx(ft, path = output_file, pr_section = sect_properties)
  message("Supplementary table saved to: ", output_file)

  invisible(output_file)
}
