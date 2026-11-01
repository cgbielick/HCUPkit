# =============================================================================
# NIS I/O Helper Functions
#
# Functions for reading NIS parquet files, validating schemas, and exploring
# available columns from the data dictionary.
# =============================================================================

#' Get Available Columns for Year from Data Dictionary
#'
#' Queries the bundled NIS data dictionary to determine which columns are
#' available for a given year and file type. Useful for building
#' \code{col_select} arguments for data loading functions.
#'
#' @param year Integer. NIS year (e.g., 2012, 2018)
#' @param file_type Character. File type ("Core", "Hospital", "Severity", etc.)
#' @return Character vector of available column names
#' @export
#'
#' @examples
#' \donttest{
#' # See what columns are in the 2022 Core file
#' cols_2022 <- get_year_columns(2022, "Core")
#' head(cols_2022)
#' }
get_year_columns <- function(year, file_type = "Core") {
  # Try installed package location first
  dict_path <- system.file("extdata/nis_data_dictionary.parquet", package = "HCUPkit")

  # If not installed, try development location
  if (!file.exists(dict_path) || dict_path == "") {
    dict_path <- "inst/extdata/nis_data_dictionary.parquet"
  }

  if (!file.exists(dict_path)) {
    stop("NIS data dictionary not found in package. Expected at: ", dict_path)
  }

  data_dict <- arrow::read_parquet(dict_path)

  # Determine the correct year column name
  # 2015 is split: "2015Q1Q3" -> ICD-9, "2015Q4" -> ICD-10
  year_str <- as.character(year)
  year_col <- if (year_str == "2015Q1Q3") {
    "2015_Q1Q3"
  } else if (year_str == "2015Q4") {
    "2015_Q4"
  } else if (year_str == "2015") {
    # Backward compat: bare 2015 defaults to Q1Q3 columns
    "2015_Q1Q3"
  } else {
    year_str
  }

  if (!year_col %in% names(data_dict)) {
    stop("Year ", year, " not found in data dictionary. Available years: ",
         paste(grep("^[0-9]{4}", names(data_dict), value = TRUE), collapse = ", "))
  }

  # Filter for requested file type and year (without pipe for standalone sourcing)
  # Also include DX_PR_GRPS file type since diagnosis columns (DX#, I10_DX#, DXCCS#, PR#, I10_PR#)
  # are listed there for some years (e.g. 2015)
  available_vars <- data_dict[data_dict$file_type %in% c(file_type, "DX_PR_GRPS") &
                                data_dict[[year_col]] == TRUE, "variable_name", drop = TRUE]

  return(unique(available_vars))
}

#' Build Column List for Import
#'
#' Builds column list for import with smart diagnosis column auto-detection.
#' Mandatory columns always included. Covariate columns specified by user or all imported.
#' Diagnosis columns auto-detected from data dictionary with optional max limits.
#'
#' @param years Integer vector. Years to get columns for
#' @param covariate_cols Character vector. Covariate columns to import (NULL = all with warning)
#' @param max_dx Integer or "min". Maximum DX columns (NULL = all, "min" = minimum across years)
#' @param max_dx10 Integer or "min". Maximum I10_DX columns (NULL = all, "min" = minimum across years)
#' @param max_dxccs Integer or "min". Maximum DXCCS columns (NULL = all, "min" = minimum across years)
#' @param max_pr Integer or "min". Maximum PR columns (NULL = all, "min" = minimum across years)
#' @param max_pr10 Integer or "min". Maximum I10_PR columns (NULL = all, "min" = minimum across years)
#'
#' @return Character vector of column names to import
#' @keywords internal
order_position_columns <- function(columns, pattern) {
  if (!length(columns)) return(columns)

  positions <- suppressWarnings(as.integer(sub(pattern, "\\1", columns)))
  if (anyNA(positions) || anyDuplicated(positions)) {
    stop(
      "Could not determine unique numeric positions for columns: ",
      paste(columns, collapse = ", ")
    )
  }

  columns[order(positions)]
}

build_smart_columns <- function(years,
                                 covariate_cols = NULL,
                                 max_dx = NULL,
                                 max_dx10 = NULL,
                                 max_dxccs = NULL,
                                 max_pr = NULL,
                                 max_pr10 = NULL) {

  # Always include mandatory columns
  mandatory_cols <- c(
    "AGE", "YEAR", "DISCWT",
    "KEY", "KEY_NIS",
    "HOSPID", "HOSP_NIS",
    "NIS_STRATUM",
    "PL_NCHS", "PL_NCHS2006", "PL_NCHS_final"
  )

  # Validate covariate_cols don't include diagnosis columns
  if (!is.null(covariate_cols)) {
    diagnosis_pattern <- "^(DX|I10_DX|DXCCS|DXCCSR|PR|I10_PR)[0-9]+$"
    invalid_cols <- grep(diagnosis_pattern, covariate_cols, value = TRUE)
    if (length(invalid_cols) > 0) {
      stop("Diagnosis columns cannot be specified in covariate_cols. Found: ",
           paste(invalid_cols, collapse = ", "),
           "\nDiagnosis columns are auto-detected. Use max_dx, max_dxccs, etc. to limit them.")
    }
    columns <- c(mandatory_cols, covariate_cols)
  } else {
    # Import all standard covariates with warning
    warning("No covariate_cols specified. Importing all standard covariates. ",
            "Specify covariate_cols to reduce RAM usage.",
            call. = FALSE)
    standard_covariates <- c(
      "FEMALE", "SEX", "RACE", "PAY1", "ZIPINC_QRTL", "DIED",
      "HOSP_DIVISION", "LOS", "TOTCHG", "DQTR", "AMONTH"
    )
    columns <- c(mandatory_cols, standard_covariates)
  }

  # Expand 2015 into "2015Q1Q3" (ICD-9) and "2015Q4" (ICD-10) for column detection
  lookup_years <- character()
  for (yr in years) {
    yr_str <- as.character(yr)
    if (yr_str == "2015") {
      lookup_years <- c(lookup_years, "2015Q1Q3", "2015Q4")
    } else {
      lookup_years <- c(lookup_years, yr_str)
    }
  }
  lookup_years <- unique(lookup_years)

  # Split into ICD-9 and ICD-10 groups
  # ICD-9: <=2014 and 2015Q1Q3
  # ICD-10: >=2016 and 2015Q4
  numeric_year <- function(y) as.integer(gsub("Q.*", "", y))
  icd9_years <- lookup_years[numeric_year(lookup_years) <= 2014 | lookup_years == "2015Q1Q3"]
  icd10_years <- lookup_years[numeric_year(lookup_years) >= 2016 | lookup_years == "2015Q4"]

  # Auto-detect diagnosis columns from data dictionary for each year
  all_dx <- list()
  all_dx10 <- list()
  all_dxccs <- list()
  all_pr <- list()
  all_pr10 <- list()

  for (yr in lookup_years) {
    available <- get_year_columns(yr, file_type = "Core")
    all_dx[[yr]] <- order_position_columns(
      grep("^DX[0-9]+$", available, value = TRUE), "^DX([0-9]+)$"
    )
    all_dx10[[yr]] <- order_position_columns(
      grep("^I10_DX[0-9]+$", available, value = TRUE),
      "^I10_DX([0-9]+)$"
    )
    all_dxccs[[yr]] <- order_position_columns(
      grep("^DXCCS[0-9]+$", available, value = TRUE),
      "^DXCCS([0-9]+)$"
    )
    all_pr[[yr]] <- order_position_columns(
      grep("^PR[0-9]+$", available, value = TRUE), "^PR([0-9]+)$"
    )
    all_pr10[[yr]] <- order_position_columns(
      grep("^I10_PR[0-9]+$", available, value = TRUE),
      "^I10_PR([0-9]+)$"
    )
  }

  # Helper function to apply max limits
  apply_max_limit <- function(col_list, max_val, col_type, relevant_years = NULL, import_by_default = TRUE) {
    # Filter to relevant years if specified
    if (!is.null(relevant_years)) {
      col_list <- col_list[relevant_years]
    }

    if (is.null(max_val)) {
      if (import_by_default) {
        return(unique(unlist(col_list)))
      } else {
        return(character(0))
      }
    } else if (max_val == "min") {
      lengths <- sapply(col_list, length)
      lengths <- lengths[lengths > 0]
      if (length(lengths) == 0) {
        return(character(0))
      }
      min_n <- min(lengths)
      message("  ", col_type, ": Using 'min' = ", min_n, " columns (minimum across relevant years)")
      return(unique(unlist(lapply(col_list, function(x) head(x, min_n)))))
    } else {
      return(unique(unlist(lapply(col_list, function(x) head(x, max_val)))))
    }
  }

  # DX# and DXCCS# are ICD-9 only - import by default
  dx_cols <- apply_max_limit(all_dx, max_dx, "DX#", relevant_years = icd9_years, import_by_default = TRUE)
  dxccs_cols <- apply_max_limit(all_dxccs, max_dxccs, "DXCCS#", relevant_years = icd9_years, import_by_default = TRUE)

  # I10_DX# is ICD-10 only - import by default
  dx10_cols <- apply_max_limit(all_dx10, max_dx10, "I10_DX#", relevant_years = icd10_years, import_by_default = TRUE)

  # PR columns only imported if explicitly requested
  pr_cols <- apply_max_limit(all_pr, max_pr, "PR#", import_by_default = FALSE)
  pr10_cols <- apply_max_limit(all_pr10, max_pr10, "I10_PR#", import_by_default = FALSE)

  columns <- c(columns, dx_cols, dx10_cols, dxccs_cols, pr_cols, pr10_cols)

  return(unique(columns))
}

#' Validate Mandatory Columns Exist in Parquet File
#'
#' @param file Character. Path to parquet file
#' @param year Integer. NIS year
#' @return Character vector of mandatory column names
#' @keywords internal
validate_mandatory_columns <- function(file, year) {
  schema <- arrow::open_dataset(file)$schema$names

  # Define mandatory columns based on year
  mandatory_base <- c("YEAR", "AGE", "DISCWT")

  # Key column: KEY_NIS (2012+) or KEY (<=2011)
  key_col <- if (year >= 2012) "KEY_NIS" else "KEY"

  # Hospital column: HOSP_NIS (2012+) or HOSPID (<=2011)
  hosp_col <- if (year >= 2012) "HOSP_NIS" else "HOSPID"

  mandatory_all <- c(mandatory_base, key_col, hosp_col)

  missing <- setdiff(mandatory_all, schema)

  if (length(missing) > 0) {
    stop(
      "Parquet file is missing required NIS columns: ", basename(file),
      "\n\nMissing mandatory columns: ", paste(missing, collapse = ", "),
      "\n\nNIS files should be unaltered from HCUP. If you modified them, ensure these mandatory columns exist:",
      "\n  - YEAR, AGE, DISCWT",
      "\n  - ", key_col, " (record identifier)",
      "\n  - ", hosp_col, " (hospital identifier)"
    )
  }

  return(mandatory_all)
}

#' Safe Parquet Read with Column Validation
#'
#' Reads parquet file with validation of mandatory columns and graceful handling
#' of missing optional columns.
#'
#' @param file Character. Path to parquet file
#' @param import_cols Character vector. Columns to import
#' @param year Integer. NIS year for validation
#' @param n_max Integer. Maximum number of rows to read (NULL for all rows)
#' @param rename_mapping List. Column renaming mapping (optional, for better warnings)
#' @return data.frame with requested columns
#' @keywords internal
safe_read_parquet <- function(file, import_cols, year, n_max = NULL, rename_mapping = NULL) {
  # Validate mandatory columns exist in file
  mandatory_cols <- validate_mandatory_columns(file, year)

  # Ensure mandatory columns are included in import
  import_cols <- unique(c(mandatory_cols, import_cols))

  # Try to read requested columns; if any are missing, handle gracefully
  tryCatch({
    if (!is.null(n_max)) {
      # Use dataset API for row limiting
      ds <- arrow::open_dataset(file)
      ds <- dplyr::select(ds, dplyr::all_of(import_cols))
      dplyr::collect(head(ds, n_max))
    } else {
      arrow::read_parquet(file, col_select = dplyr::all_of(import_cols), as_data_frame = TRUE)
    }
  }, error = function(e) {
    # Get schema without reading full file
    schema <- arrow::open_dataset(file)$schema$names
    available_cols <- intersect(import_cols, schema)
    missing_cols <- setdiff(import_cols, schema)

    # Check if missing columns are diagnosis/procedure columns (expected variation)
    dx_pr_pattern <- "^(DX|I10_DX|PR|I10_PR|DXCCS)[0-9]+$"
    missing_dx_pr <- missing_cols[grepl(dx_pr_pattern, missing_cols)]
    missing_other <- setdiff(missing_cols, missing_dx_pr)

    # If rename_mapping provided, categorize missing columns more intelligently
    # This provides Option 4 style warnings: consolidated per-year messages showing
    # what was found/used, and only warning about truly missing columns
    if (!is.null(rename_mapping) && length(missing_other) > 0) {
      # Find which missing columns are part of rename groups
      rename_groups <- list()
      truly_missing <- character()

      for (col in missing_other) {
        # Check if this column is in any rename_mapping group
        in_group <- FALSE
        for (target in names(rename_mapping)) {
          alternatives <- rename_mapping[[target]]
          if (col %in% alternatives) {
            # Check if ANY alternative from this group exists
            found_alternatives <- intersect(alternatives, available_cols)
            if (length(found_alternatives) > 0) {
              # This group has a found alternative - not a problem
              if (!target %in% names(rename_groups)) {
                rename_groups[[target]] <- list(found = character(), missing = character())
              }
              rename_groups[[target]]$found <- c(rename_groups[[target]]$found, found_alternatives)
              rename_groups[[target]]$missing <- c(rename_groups[[target]]$missing, col)
              in_group <- TRUE
              break
            }
          }
        }
        if (!in_group) {
          # Check if NO alternatives exist for this group
          for (target in names(rename_mapping)) {
            alternatives <- rename_mapping[[target]]
            if (col %in% alternatives) {
              found_alternatives <- intersect(alternatives, available_cols)
              if (length(found_alternatives) == 0) {
                truly_missing <- c(truly_missing, paste0(target, " (", paste(alternatives, collapse = "/"), ")"))
                in_group <- TRUE
                break
              }
            }
          }
          if (!in_group) {
            truly_missing <- c(truly_missing, col)
          }
        }
      }

      # Show informational message about column variations handled
      if (length(rename_groups) > 0) {
        msg_parts <- character()
        for (target in names(rename_groups)) {
          found <- unique(rename_groups[[target]]$found)
          msg_parts <- c(msg_parts, paste0("  ", target, ": Using '", found[1], "'"))
        }
        message("[i] Column name variations handled for ", year, ":\n", paste(msg_parts, collapse = "\n"))
      }

      # Only warn about truly missing columns
      if (length(truly_missing) > 0) {
        warning(
          "[!] Missing columns in ", basename(file), " with no alternatives found:\n  ",
          paste(truly_missing, collapse = ", "),
          "\n\nConsider removing these from your import list if not needed for this year range.",
          call. = FALSE
        )
      }
    } else if (length(missing_other) > 0) {
      # Fallback: original warning if no rename_mapping
      warning(
        "The following requested columns were not found in ", basename(file), ":\n  ",
        paste(missing_other, collapse = ", "),
        "\n\nTo explore expected columns for this year and file type, use:\n",
        "  get_year_columns(year = YYYY, file_type = 'Core')",
        call. = FALSE
      )
    }

    if (length(available_cols) == 0) {
      stop(
        "No valid columns found in ", basename(file),
        ".\nFile may be corrupted or from wrong HCUP year/file type.",
        "\n\nRequested columns: ", paste(head(import_cols, 10), collapse = ", "), "..."
      )
    }

    if (!is.null(n_max)) {
      ds <- arrow::open_dataset(file)
      ds <- dplyr::select(ds, dplyr::all_of(available_cols))
      dplyr::collect(head(ds, n_max))
    } else {
      arrow::read_parquet(file, col_select = dplyr::all_of(available_cols), as_data_frame = TRUE)
    }
  })
}

#' Read NIS Data for a Given Year
#'
#' Orchestrates reading parquet files for a year, handling special cases like
#' 2015 (Q1Q3/Q4 split) and merging DISCWT weights for years <= 2011.
#'
#' @param current_year Integer. Year to read
#' @param parquet_dir Character. Directory containing parquet files
#' @param import_cols Character vector or NULL. Columns to import
#' @param rename_mapping List. Column name mapping for standardization
#' @param old_weights Integer. Use old weights (0 or 1)
#' @param weights_dir Character. Directory for DISCWT ASC files
#' @param discwt_data data.frame or NULL. Pre-loaded DISCWT data
#' @return data.frame with data for the year
#' @keywords internal
read_year_data <- function(current_year, parquet_dir, import_cols, rename_mapping,
                           old_weights, weights_dir, discwt_data, n_max = NULL) {
  # current_year can be integer or string like "2015Q1Q3" / "2015Q4"
  year_str <- as.character(current_year)
  numeric_year <- as.integer(gsub("Q.*", "", year_str))

  message("Loading data for year ", year_str, ".")

  # Determine which parquet file to read
  if (year_str == "2015Q1Q3") {
    file_name <- "NIS_2015Q1Q3_Core.parquet"
  } else if (year_str == "2015Q4") {
    file_name <- "NIS_2015Q4_Core.parquet"
  } else {
    file_name <- paste0("NIS_", year_str, "_Core.parquet")
  }

  full_file <- file.path(parquet_dir, file_name)
  if (!file.exists(full_file)) {
    stop(
      "Parquet file not found for year ", year_str,
      "\n\nExpected file: ", full_file,
      "\n\nAvailable parquet files in directory:\n  ",
      paste(list.files(parquet_dir, pattern = "\\.parquet$"), collapse = "\n  ")
    )
  }

  # Auto-detect columns from data dictionary if not provided
  if (is.null(import_cols)) {
    import_cols <- get_year_columns(year_str, file_type = "Core")
    message("Auto-detected ", length(import_cols), " columns for year ", year_str, " from data dictionary.")
  }

  df <- safe_read_parquet(full_file, import_cols, numeric_year, n_max, rename_mapping)
  df <- standardize_columns(df, rename_mapping)

  # Apply trend weights if provided for years <= 2011 (for 2011-2012 boundary crossing)
  # If weights_dir is NULL, use the existing DISCWT from parquet file
  if (numeric_year <= 2011 && old_weights == 0 && !is.null(weights_dir)) {
    if (is.null(discwt_data)) {
      weights_file <- file.path(weights_dir, paste0("NIS_", numeric_year, "_HOSPITAL_TrendWt.ASC"))
      if (!file.exists(weights_file)) {
        stop("Trend weight file for year ", numeric_year, " not found: ", weights_file,
             "\n\nExpected: NIS_", numeric_year, "_HOSPITAL_TrendWt.ASC")
      }
      message("Loading trend weights for year ", numeric_year, " (for 2012 redesign comparability).")
      discwt_data <- readr::read_csv(weights_file, col_names = FALSE, trim_ws = FALSE) %>%
        dplyr::mutate(
          YEAR = as.numeric(substr(X1, 1, 4)),
          HOSPID_final = as.numeric(substr(X1, 5, 9)),
          DISCWT = as.numeric(substr(X1, 11, 19))
        ) %>%
        dplyr::select(-X1)
    }
    if (!("HOSPID_final" %in% names(df))) {
      stop("HOSPID_final column not found after standardization.")
    }
    df$HOSPID_final <- as.numeric(df$HOSPID_final)
    message("Replacing original DISCWT with trend weights for year ", numeric_year, ".")
    df <- dplyr::left_join((df %>% dplyr::select(-DISCWT)), discwt_data, by = c("YEAR", "HOSPID_final"))
    if (any(is.na(df$DISCWT))) {
      n_na <- sum(is.na(df$DISCWT))
      warning(n_na, " records have NA discharge weights after trend weight merge. ",
              "These records had no matching hospital in the trend weight file.",
              call. = FALSE)
    }
  }

  message("Data for year ", year_str, " loaded with ", nrow(df), " rows.")
  return(df)
}
