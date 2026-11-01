#' Apply Cost-to-Charge Ratio Conversion
#'
#' Converts hospital charges (TOTCHG) to estimated costs using HCUP
#' cost-to-charge ratio (CCR) files. Loads CCR data for the supported year
#' range (2011-2022), matches by hospital ID and year, and calculates
#' TOTCOST = TOTCHG * CCR.
#'
#' @note CCR files are HCUP-restricted supplemental files distributed with your
#'   NIS purchase; they are NOT bundled with HCUPkit. Supply \code{ccr_dir}
#'   pointing at your own CCR CSV files. Supported year range: 2011-2022.
#'
#' @param data Data frame or data.table containing discharge data. Must have
#'   a `TOTCHG` column and a hospital ID column (either `HOSPID_final` or
#'   `HOSP_NIS`).
#' @param year Kept for backward compatibility; no longer used. Years are
#'   determined from the `YEAR` column in data.
#' @param ccr_dir Character. Directory containing your CCR CSV files
#'   (e.g., `cc2011NIS.csv` through `cc2022NIS.csv`), as delivered with your
#'   HCUP NIS purchase. Required in practice: the package does not distribute
#'   CCR files, so the default package location is empty.
#' @param verbose Logical. If TRUE (default), prints progress messages.
#'   If FALSE, suppresses all informational output.
#'
#' @return The input data with an additional `TOTCOST` column
#'   (TOTCHG * CCR). Records without a matching CCR will have
#'   `TOTCOST = NA`.
#'
#' @details
#' The function handles two CCR file formats:
#' \itemize{
#'   \item **Pre-2012** (2011): HOSPID, APICC, GAPICC columns.
#'     Uses APICC if available, falls back to GAPICC.
#'   \item **2012-2022**: HOSP_NIS, CCR_NIS columns.
#' }
#'
#' Hospital ID matching auto-detects whether the data uses `HOSPID_final`
#' or `HOSP_NIS` based on column presence, and handles the appropriate
#' merge key for each year.
#'
#' Stata-style missing values ("." in character columns) are converted to
#' `NA` before numeric conversion.
#'
#' @examples
#' \dontrun{
#' # Apply cost conversion to NIS data
#' data_with_costs <- apply_cost_conversion(data)
#'
#' # Custom CCR directory
#' data_with_costs <- apply_cost_conversion(
#'   data,
#'   ccr_dir = "/path/to/ccr/files",
#'   verbose = FALSE
#' )
#' }
#'
#' @export
apply_cost_conversion <- function(data,
                                  year = NULL,
                                  ccr_dir = NULL,
                                  verbose = TRUE) {

  # Default CCR directory to package installation

  if (is.null(ccr_dir)) {
    ccr_dir <- system.file("extdata", "CCR", package = "HCUPkit")
    if (ccr_dir == "") {
      # Development fallback
      ccr_dir <- "inst/extdata/CCR"
    }
  }

  if (!dir.exists(ccr_dir)) {
    stop("CCR directory not found: ", ccr_dir,
         "\nCCR files are HCUP-restricted supplemental files and are not bundled ",
         "with HCUPkit.\nSet ccr_dir to the directory containing the CCR CSV ",
         "files from your HCUP NIS purchase.")
  }

  if (!inherits(data, "data.table")) {
    data <- data.table::as.data.table(data)
  }

  # Input validation
  if (!"TOTCHG" %in% names(data)) {
    stop("Required column TOTCHG is missing from data.")
  }

  if (!"YEAR" %in% names(data)) {
    stop("Required column YEAR is missing from data.")
  }

  # Auto-detect hospital ID column
  hosp_col <- if ("HOSPID_final" %in% names(data)) {
    "HOSPID_final"
  } else if ("HOSP_NIS" %in% names(data)) {
    "HOSP_NIS"
  } else {
    stop("Data must contain either HOSPID_final or HOSP_NIS column.")
  }

  if (verbose) {
    message("Using hospital ID column: ", hosp_col)
  }

  # --- 1. Create a Master CCR Lookup Table for All Years ---
  years_to_load <- 2011:2022
  ccr_list <- list()

  for (y in years_to_load) {
    ccr_file <- file.path(ccr_dir, paste0("cc", y, "NIS.csv"))

    if (!file.exists(ccr_file)) {
      if (verbose) warning("CCR file not found for year ", y, ". Skipping.")
      next
    }

    ccr_year_data <- data.table::fread(ccr_file)

    # Convert Stata-style missing values ("." character) to R NA
    for (col in names(ccr_year_data)) {
      if (is.character(ccr_year_data[[col]])) {
        ccr_year_data[get(col) == ".", (col) := NA_character_]
      }
    }

    if (verbose) {
      message("  Year ", y, " - ", ncol(ccr_year_data), " columns, ",
              nrow(ccr_year_data), " hospitals")
    }

    if (y < 2012) {
      # --- Pre-2012 Format ---
      hosp_col_ccr <- grep("^HOSPID$", names(ccr_year_data), value = TRUE)[1]
      apicc_col <- grep("^APICC$", names(ccr_year_data), value = TRUE)[1]
      gapicc_col <- grep("^GAPICC$", names(ccr_year_data), value = TRUE)[1]

      if (is.na(hosp_col_ccr)) hosp_col_ccr <- grep("\\bHOSPID\\b", names(ccr_year_data), value = TRUE)[1]
      if (is.na(apicc_col)) apicc_col <- grep("\\bAPICC\\b", names(ccr_year_data), value = TRUE)[1]
      if (is.na(gapicc_col)) gapicc_col <- grep("\\bGAPICC\\b", names(ccr_year_data), value = TRUE)[1]

      if (!is.na(hosp_col_ccr) && !is.na(apicc_col) && !is.na(gapicc_col)) {
        data.table::setnames(ccr_year_data,
                             old = c(hosp_col_ccr, apicc_col, gapicc_col),
                             new = c("HOSPID_merge", "APICC", "GAPICC"))
      } else {
        if (verbose) warning("Could not find expected columns for year ", y)
        next
      }

      ccr_year_data[, CCR := data.table::fcoalesce(as.numeric(APICC), as.numeric(GAPICC))]
    } else {
      # --- Post-2012 Format ---
      names(ccr_year_data) <- gsub("^'|'$", "", names(ccr_year_data))
      names(ccr_year_data) <- gsub("\\*", "", names(ccr_year_data))
      names(ccr_year_data) <- trimws(names(ccr_year_data))

      hosp_col_ccr <- grep("^HOSP_NIS$", names(ccr_year_data), value = TRUE)[1]
      ccr_col <- grep("^CCR_NIS$", names(ccr_year_data), value = TRUE)[1]

      if (is.na(hosp_col_ccr)) {
        hosp_col_ccr <- grep("HOSP_NIS", names(ccr_year_data), value = TRUE)[1]
      }
      if (is.na(ccr_col)) {
        ccr_col <- grep("CCR_NIS", names(ccr_year_data), value = TRUE)[1]
      }

      if (!is.na(hosp_col_ccr) && !is.na(ccr_col)) {
        data.table::setnames(ccr_year_data,
                             old = c(hosp_col_ccr, ccr_col),
                             new = c("HOSPID_merge", "CCR"))
      } else {
        if (verbose) {
          warning("Could not find HOSP_NIS and CCR_NIS columns for year ", y,
                  ". Found: ", paste(names(ccr_year_data), collapse = ", "))
        }
        next
      }
    }

    ccr_year_data[, YEAR := y]
    ccr_list[[as.character(y)]] <- ccr_year_data[, .(YEAR, HOSPID_merge, CCR)]
  }

  if (length(ccr_list) == 0) {
    warning("No CCR data could be loaded.")
    data[, TOTCOST := NA_real_]
    return(data)
  }

  master_ccr_table <- data.table::rbindlist(ccr_list)

  # --- 2. Standardize Data Types for Merge ---
  master_ccr_table[, HOSPID_merge := as.integer(gsub("^'|'$", "", HOSPID_merge))]
  data[, (hosp_col) := as.integer(get(hosp_col))]

  # Guard the merge key: a duplicated hospital-year row in a CCR file would
  # turn the left join many-to-many and silently MULTIPLY discharge rows,
  # inflating every downstream weighted total. Fail loud instead.
  dup <- duplicated(master_ccr_table, by = c("YEAR", "HOSPID_merge"))
  if (any(dup)) {
    first_dup <- master_ccr_table[which(dup)[1]]
    stop(
      "CCR data contains ", sum(dup), " duplicated hospital-year row(s) ",
      "(first: YEAR=", first_dup$YEAR, ", hospital ", first_dup$HOSPID_merge,
      ").\nA duplicated CCR row would multiply matching discharge rows in ",
      "the merge. Deduplicate the CCR file(s) before converting."
    )
  }

  # Rename merge key to match data column
  data.table::setnames(master_ccr_table, "HOSPID_merge", hosp_col)

  # --- 3. Perform One Clean Merge ---
  final_data <- merge(data,
                      master_ccr_table,
                      by = c("YEAR", hosp_col),
                      all.x = TRUE)

  # --- 4. Calculate Final Cost (Vectorized) ---
  final_data[, TOTCOST := TOTCHG * CCR]

  n_converted <- sum(!is.na(final_data$TOTCOST))
  if (verbose) {
    message("Applied CCR to ", format(n_converted, big.mark = ","),
            " of ", format(nrow(final_data), big.mark = ","), " records.")
  }

  # Clean up and return
  final_data[, CCR := NULL]

  return(final_data)
}
