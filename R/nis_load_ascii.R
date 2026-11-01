#' Load NIS Data from Stata Do Files
#'
#' @description
#' Main function to load NIS data using official Stata .Do files as schema.
#' Handles all NIS years (1993-2022) with proper type preservation, labels,
#' and column-specific missing values.
#'
#' @param do_path Character. Path to the Stata .Do file
#' @param asc_path Character. Path to ASCII file (optional - extracted from Do if NULL)
#' @param output_dir Character. Directory to save the .fst file
#' @param file_type Character. Override file type detection (optional)
#' @param compress Integer. FST compression level 0-100 (default 50)
#' @param replace Logical. Replace existing output file? (default TRUE)
#' @param verbose Logical. Print progress messages (default TRUE)
#'
#' @return Invisibly, a list with \code{n_rows}, \code{n_cols},
#'   \code{data_path} (the written .fst file), \code{year} (integer calendar
#'   year), \code{year_label} (character; preserves quarterly designations
#'   such as "2015Q1Q3"), and \code{file_type}.
#' @export
#'
#' @examples
#' \dontrun{
#' # Basic usage - extracts ASC filename automatically
#' result <- load_nis_data(
#'   do_path = "StataLoad_NIS_2022_Core.Do",
#'   output_dir = "output"
#' )
#'
#' # Later, load for analysis with column selection
#' data <- fst::read_fst(result$data_path,
#'                       columns = c("AGE", "DIED", "TOTCHG"),
#'                       as.data.table = TRUE)
#' }
load_nis_data <- function(do_path,
                         asc_path = NULL,
                         output_dir,
                         file_type = NULL,
                         compress = 50,
                         replace = TRUE,
                         verbose = TRUE) {

  # Input validation
  if (!file.exists(do_path)) {
    stop("Stata .Do file not found: ", do_path)
  }

  # Load and parse .Do file
  if (verbose) message("Reading Stata .Do file: ", basename(do_path))
  do_lines <- readLines(do_path)

  # Extract ASC filename if not provided
  if (is.null(asc_path)) {
    asc_filename <- extract_asc_filename(do_lines)
    if (is.null(asc_filename)) {
      stop("Could not extract ASC filename from .Do file and asc_path not provided")
    }
    # Look for ASC file in same directory as Do file
    asc_path <- file.path(dirname(do_path), asc_filename)
    if (!file.exists(asc_path)) {
      # Try without path (just filename)
      stop("ASC file not found: ", asc_filename,
           "\nPlease provide full path via asc_path parameter")
    }
    if (verbose) message("Found ASC file: ", asc_filename)
  }

  if (!file.exists(asc_path)) {
    stop("ASCII data file not found: ", asc_path)
  }

  # Create output directory if needed
  if (!dir.exists(output_dir)) {
    if (verbose) message("Creating output directory: ", output_dir)
    dir.create(output_dir, recursive = TRUE)
  }

  # Extract year. Quarterly designations ("2015Q1Q3", "2015Q4") keep their
  # label for the output filename so the ICD-9 and ICD-10 eras stay distinct
  # on disk, but the YEAR column and return value are the integer calendar
  # year (as.integer("2015Q1Q3") would be NA).
  year <- extract_year_from_do(do_lines)
  year_int <- suppressWarnings(
    as.integer(sub("^(\\d{4}).*$", "\\1", as.character(year)))
  )
  if (verbose) message("Processing NIS data for year: ", year)

  # Auto-detect file type if not specified
  if (is.null(file_type)) {
    file_type <- detect_file_type(do_path)
    if (verbose) message("Auto-detected file type: ", file_type)
  }

  # Parse complete schema with all metadata
  if (verbose) message("Parsing variable schema...")
  schema <- parse_stata_schema_complete(do_lines)

  # Extract variable labels
  if (verbose) message("Extracting variable labels...")
  labels <- extract_variable_labels(do_lines)

  # Extract column-specific missing values
  if (verbose) message("Extracting column-specific missing values...")
  missing_by_column <- extract_column_missing_values(do_lines)

  # Create output filename
  output_name <- create_output_filename(year, file_type)
  fst_path <- file.path(output_dir, paste0(output_name, ".fst"))

  # Check for existing file
  if (file.exists(fst_path) && !replace) {
    stop("Output file already exists: ", fst_path,
         "\nUse replace = TRUE to overwrite")
  } else if (file.exists(fst_path) && replace && verbose) {
    message("Replacing existing file: ", basename(fst_path))
  }

  # Read ASCII file
  if (verbose) message("Reading ASCII data file...")
  data <- read_fwf_with_schema_complete(
    asc_path = asc_path,
    schema = schema,
    missing_by_column = missing_by_column,
    labels = labels
  )

  # Add year column (integer calendar year, quarterly label stripped)
  data.table::setDT(data)
  data[, YEAR := year_int]

  # Save as .fst file
  if (verbose) message("Writing .fst file: ", basename(fst_path))
  fst::write_fst(data, fst_path, compress = compress)

  if (verbose) {
    message("Successfully loaded ", format(nrow(data), big.mark = ","),
            " records with ", ncol(data), " variables")
    message("To load with labels restored:")
    message('  data <- read_nis_fst("', fst_path, '")')
  }

  return(invisible(list(
    n_rows = nrow(data),
    n_cols = ncol(data),
    data_path = fst_path,
    year = year_int,
    year_label = as.character(year),
    file_type = file_type
  )))
}

#' Read NIS FST File with Metadata Restoration from Package Schemas
#'
#' Reads an FST file created by load_nis_data() and restores labels from
#' package YAML schemas. Parses filename to determine year and file type.
#'
#' @param fst_path Path to .fst file (must follow naming: NIS_YYYY_Type.fst or nis_yyyy_type.fst)
#' @param columns Optional character vector of columns to load (passed to fst::read_fst)
#' @param from Optional row number to start reading from
#' @param to Optional row number to read until
#' @param as.data.table Logical. Return as data.table? Default TRUE.
#' @param restore_labels Logical. Restore variable labels from package schemas? Default TRUE.
#' @param year Optional. Override year detection from filename
#' @param file_type Optional. Override file type detection from filename
#' @param verbose Logical. Print progress messages? Default TRUE.
#'
#' @return data.table or data.frame with labels restored from package schemas
#' @export
#'
#' @examples
#' \dontrun{
#' # Load full dataset with labels (auto-detects year and type from filename)
#' data <- read_nis_fst("NIS_2022_Core.fst")
#'
#' # Load specific columns
#' data <- read_nis_fst("NIS_2022_Core.fst", columns = c("AGE", "DIED", "TOTCHG"))
#'
#' # Load row range
#' data <- read_nis_fst("NIS_2022_Core.fst", from = 1, to = 1000)
#'
#' # Override auto-detection
#' data <- read_nis_fst("renamed_file.fst", year = 2022, file_type = "core")
#' }
read_nis_fst <- function(fst_path,
                         columns = NULL,
                         from = 1,
                         to = NULL,
                         as.data.table = TRUE,
                         restore_labels = TRUE,
                         year = NULL,
                         file_type = NULL,
                         verbose = TRUE) {

  if (!file.exists(fst_path)) {
    stop("FST file not found: ", fst_path)
  }

  # Read FST data
  if (verbose) message("Reading FST file: ", basename(fst_path))

  data <- fst::read_fst(
    path = fst_path,
    columns = columns,
    from = from,
    to = to,
    as.data.table = as.data.table
  )

  if (verbose) {
    message("Loaded ", format(nrow(data), big.mark = ","),
            " rows x ", ncol(data), " columns")
  }

  if (!restore_labels) {
    if (verbose) message("Skipping label restoration (restore_labels = FALSE)")
    return(data)
  }

  # Parse filename to get year and file type if not provided
  filename <- basename(fst_path)

  if (is.null(year)) {
    year_match <- stringr::str_extract(filename, "\\d{4}")
    if (is.na(year_match)) {
      warning("Cannot detect year from filename: ", filename,
              "\nExpected format: NIS_YYYY_Type.fst (e.g., NIS_2022_Core.fst)",
              "\nLabels will not be restored. Use year= parameter to override.")
      return(data)
    }
    year <- as.integer(year_match)
  }

  if (is.null(file_type)) {
    # Try to detect file type from filename
    if (grepl("core", filename, ignore.case = TRUE)) {
      file_type <- "core"
    } else if (grepl("hospital", filename, ignore.case = TRUE)) {
      file_type <- "hospital"
    } else if (grepl("severity", filename, ignore.case = TRUE)) {
      file_type <- "severity"
    } else if (grepl("dx_pr_grps", filename, ignore.case = TRUE)) {
      file_type <- "dx_pr_grps"
    } else {
      warning("Cannot detect file type from filename: ", filename,
              "\nExpected format: NIS_YYYY_Type.fst (Type = Core, Hospital, Severity, DX_PR_GRPS)",
              "\nLabels will not be restored. Use file_type= parameter to override.")
      return(data)
    }
  }

  if (verbose) {
    message("Detected: year = ", year, ", file_type = ", file_type)
  }

  # Load schema from package YAML (shipped in inst/extdata/schemas/)
  schema <- tryCatch({
    if (!requireNamespace("yaml", quietly = TRUE)) {
      stop("Package 'yaml' is required to restore labels. ",
           "Install it or set restore_labels = FALSE.")
    }

    yaml_file <- system.file("extdata", "schemas",
                             paste0("nis_schema_", year, ".yaml"),
                             package = "HCUPkit")

    if (yaml_file == "" || !file.exists(yaml_file)) {
      stop("Schema not found for year ", year)
    }

    yaml_data <- yaml::read_yaml(yaml_file)

    if (!(file_type %in% names(yaml_data))) {
      stop("Schema not found for file type '", file_type, "' in year ", year)
    }

    yaml_data[[file_type]]
  }, error = function(e) {
    warning("Failed to load schema for year=", year, ", file_type=", file_type,
            "\nError: ", e$message,
            "\nReturning data without labels.")
    return(NULL)
  })

  if (is.null(schema)) {
    return(data)
  }

  # Extract labels from schema
  labels <- list()
  if (!is.null(schema$variables)) {
    for (var in schema$variables) {
      if (!is.null(var$label) && var$label != "" && !is.null(var$name)) {
        labels[[var$name]] <- var$label
      }
    }
  }

  if (length(labels) == 0) {
    if (verbose) warning("No labels found in schema")
    return(data)
  }

  # Restore labels
  labels_restored <- 0

  for (col_name in names(labels)) {
    if (col_name %in% names(data)) {
      attr(data[[col_name]], "label") <- labels[[col_name]]
      labels_restored <- labels_restored + 1
    }
  }

  if (verbose) {
    message("Restored labels for ", labels_restored, " of ", length(labels), " variables")
  }

  # Add schema info as attribute
  if (as.data.table) {
    attr(data, "nis_year") <- year
    attr(data, "nis_file_type") <- file_type
  }

  return(data)
}

#' Extract ASC Filename from Do File
#'
#' @param do_lines Character vector of Do file lines
#' @return Character. The ASC filename or NULL if not found
#' @keywords internal
extract_asc_filename <- function(do_lines) {
  # Find line with "using" statement
  using_line <- grep('^\\s*using\\s+".*\\.ASC"', do_lines, value = TRUE, ignore.case = TRUE)

  if (length(using_line) == 0) {
    return(NULL)
  }

  # Extract filename between quotes
  filename <- stringr::str_extract(using_line[1], '"([^"]+\\.ASC)"')
  filename <- stringr::str_remove_all(filename, '"')

  return(filename)
}

#' Parse Complete Stata Schema with Type Preservation
#'
#' @param do_lines Character vector of Do file lines
#' @return data.table with complete schema including proper types
#' @keywords internal
parse_stata_schema_complete <- function(do_lines) {

  # Find the infix section
  read_section_start <- grep("^\\*\\*\\* Read data elements from the ASCII file \\*\\*\\*",
                            do_lines)
  if (length(read_section_start) == 0) {
    stop("Read data elements section not found in .Do file")
  }

  # Find the using line
  using_line <- grep("^\\s*using", do_lines)
  if (length(using_line) == 0) {
    stop("End of infix section (using statement) not found")
  }

  # Extract lines between markers
  infix_lines <- do_lines[(read_section_start + 1):(using_line - 1)]

  # Clean up lines
  infix_lines <- trimws(infix_lines)
  infix_lines <- sub("///.*$", "", infix_lines)  # Remove continuation markers

  # Remove "infix" keyword from first line if present
  infix_lines[1] <- sub("^infix\\s+", "", infix_lines[1])

  # Pattern for variable definitions (handle leading whitespace)
  # Supports both "start-end" and single "position" formats
  pattern <- "^\\s*(int|byte|double|long|str|float)\\s+(\\S+)\\s+(\\d+)(?:-\\s*(\\d+))?"

  # Extract matches
  matches_list <- stringr::str_match_all(infix_lines, pattern)
  matches <- do.call(rbind, matches_list)

  if (nrow(matches) == 0) {
    stop("No variable definitions found in .Do file")
  }

  # Create schema data.table with PRESERVED Stata types
  # For single-position fields (width=1), end position will be NA, so set end = start
  schema_dt <- data.table::data.table(
    stata_type = matches[, 2],    # Keep original Stata type
    varname    = matches[, 3],
    start      = as.integer(matches[, 4]),
    end        = ifelse(is.na(matches[, 5]) | matches[, 5] == "",
                       as.integer(matches[, 4]),  # Single position: end = start
                       as.integer(matches[, 5]))  # Range: use specified end
  )

  # Calculate width
  schema_dt[, width := end - start + 1]

  # Map to R types CORRECTLY
  # byte: 0-255 -> integer
  # int: -32,767 to 32,740 -> integer
  # long: larger integers -> integer (or integer64 for very large)
  # float/double: -> double
  # str: -> character
  schema_dt[, r_type := data.table::fcase(
    stata_type == "byte",   "integer",
    stata_type == "int",    "integer",
    stata_type == "long",   "integer",
    stata_type == "float",  "double",
    stata_type == "double", "double",
    stata_type == "str",    "character",
    default = "character"
  )]

  # Map to readr col types for read_fwf
  schema_dt[, readr_type := data.table::fcase(
    r_type == "integer",   "i",
    r_type == "double",    "d",
    r_type == "character", "c",
    default = "c"
  )]

  return(schema_dt)
}

#' Extract Variable Labels from Do File
#'
#' @param do_lines Character vector of Do file lines
#' @return Named list of variable labels
#' @keywords internal
extract_variable_labels <- function(do_lines) {

  # Find label var lines
  label_lines <- grep("^label var", do_lines, value = TRUE)

  if (length(label_lines) == 0) {
    return(list())
  }

  labels <- list()

  for (line in label_lines) {
    # Extract variable name and label
    # Pattern: label var VARNAME "Label text"
    match <- stringr::str_match(line, '^label var\\s+(\\S+)\\s+"([^"]*)"')

    if (!is.na(match[1])) {
      var_name <- match[2]
      label_text <- match[3]
      labels[[var_name]] <- label_text
    }
  }

  return(labels)
}

#' Extract Column-Specific Missing Values
#'
#' @param do_lines Character vector of Do file lines
#' @return Named list of missing values by column
#' @keywords internal
extract_column_missing_values <- function(do_lines) {

  # Find the missing values section
  missing_section_start <- grep("^\\*\\*\\* Convert special values to missing values \\*\\*\\*",
                               do_lines)

  if (length(missing_section_start) == 0) {
    return(list())
  }

  # Get recode lines
  recode_lines <- do_lines[grepl("^recode", do_lines)]

  if (length(recode_lines) == 0) {
    return(list())
  }

  missing_by_column <- list()

  for (line in recode_lines) {
    # Extract variable name
    var_match <- stringr::str_match(line, "^recode\\s+(\\S+)")

    if (!is.na(var_match[1])) {
      var_name <- var_match[2]

      # Extract values between parentheses and equals
      # Pattern: (value1 value2 value3=.)
      values_match <- stringr::str_extract(line, "\\(([^)=]+)=")

      if (!is.na(values_match)) {
        values_str <- stringr::str_remove_all(values_match, "[\\(=]")
        vals <- unlist(strsplit(values_str, "\\s+"))
        vals <- vals[vals != ""]

        # Convert to numeric, preserving decimals
        numeric_vals <- as.numeric(vals)
        missing_by_column[[var_name]] <- numeric_vals
      }
    }
  }

  return(missing_by_column)
}

#' Read Fixed-Width File with Complete Schema and Metadata
#'
#' @param asc_path Path to ASCII file
#' @param schema Schema data.table from parse_stata_schema_complete
#' @param missing_by_column Named list of column-specific missing values
#' @param labels Named list of variable labels
#' @return data.table with properly typed columns and attributes
#' @keywords internal
read_fwf_with_schema_complete <- function(asc_path, schema, missing_by_column, labels) {

  # Create readr col_positions
  positions <- readr::fwf_positions(
    start = schema$start,
    end = schema$end,
    col_names = schema$varname
  )

  # Create col_types specification using readr types
  col_spec <- paste0(schema$readr_type, collapse = "")

  # Read the file
  data <- data.table::as.data.table(
    readr::read_fwf(
      file = asc_path,
      col_positions = positions,
      col_types = col_spec,
      progress = FALSE
    )
  )

  # Apply column-specific missing values
  for (col_name in names(missing_by_column)) {
    if (col_name %in% names(data)) {
      missing_vals <- missing_by_column[[col_name]]

      # Set specific values to NA
      for (mv in missing_vals) {
        if (is.numeric(data[[col_name]])) {
          # For numeric columns, handle both exact and approximate matches
          # (for floating point precision issues)
          # Convert mv to numeric (in case it comes from YAML as character)
          mv_numeric <- as.numeric(mv)
          data[abs(get(col_name) - mv_numeric) < 1e-6, (col_name) := NA]
        } else {
          # For character columns (shouldn't happen with HCUP but be safe)
          data[get(col_name) == as.character(mv), (col_name) := NA]
        }
      }
    }
  }

  # Apply labels as attributes
  for (col_name in names(labels)) {
    if (col_name %in% names(data)) {
      attr(data[[col_name]], "label") <- labels[[col_name]]
    }
  }

  # Store full metadata as data.table attributes
  attr(data, "schema") <- schema
  attr(data, "missing_values") <- missing_by_column
  attr(data, "variable_labels") <- labels

  return(data)
}

#' Helper Functions
#'

#' Extract Year from Do File (including quarterly designations like 2015Q1Q3)
#' @keywords internal
extract_year_from_do <- function(do_lines) {
  # Try patterns that capture full year including quarterly suffixes
  year_patterns <- c(
    "NIS_(\\d{4}Q\\d(?:Q\\d)?)",  # NIS_2015Q1Q3_ or NIS_2015Q4_
    "NIS_(\\d{4})_",               # StataLoad_NIS_2022_Core.Do
    "_NIS_(\\d{4}Q\\d(?:Q\\d)?)",  # Alternative with quarter
    "_NIS_(\\d{4})",               # Alternative pattern
    "/(\\d{4}Q\\d(?:Q\\d)?)/",     # In path with quarter
    "/(\\d{4})/",                  # In path
    "\\b(\\d{4}Q\\d(?:Q\\d)?)\\b", # Standalone with quarter
    "\\b(19\\d{2}|20\\d{2})\\b"    # Any 4-digit year (fallback)
  )

  for (pattern in year_patterns) {
    for (line in do_lines[1:10]) {  # Check first 10 lines
      year_match <- stringr::str_extract(line, pattern)
      if (!is.na(year_match)) {
        # Extract the captured group (year with or without quarter)
        year_str <- stringr::str_match(year_match, pattern)[2]
        if (!is.na(year_str)) {
          # Return as character to preserve quarterly suffixes (e.g., "2015Q1Q3")
          # Try to convert to integer; if it fails (has Q), return as string
          year_int <- suppressWarnings(as.integer(year_str))
          if (!is.na(year_int)) {
            return(year_int)
          } else {
            return(year_str)  # Return string for quarterly years
          }
        }
      }
    }
  }

  return(NA)
}

#' Detect File Type from .Do File Header
#' @keywords internal
detect_file_type <- function(do_path) {
  # Read first few lines to get header
  do_lines <- readLines(do_path, n = 10, warn = FALSE)

  # Try multiple formats:
  # Format 1: "* This program will load the NIS_[YEAR]_[FILE_TYPE] ASCII File into Stata."
  # Format 2: "* This program will load the [YEAR] NIS ASCII [FILE_TYPE] File into Stata."

  for (line in do_lines[1:5]) {
    # Try Format 1: Extract from NIS_YEAR_FILETYPE pattern
    match1 <- stringr::str_match(line, "NIS_(?:\\d{4}(?:Q\\d(?:Q\\d)?)?|\\d{4})_(\\w+)")
    if (!is.na(match1[2])) {
      file_type <- tolower(match1[2])
      return(file_type)
    }

    # Try Format 2: Extract between "ASCII " and " File"
    match2 <- stringr::str_match(line, "ASCII\\s+(.+?)\\s+File")
    if (!is.na(match2[2])) {
      file_type <- match2[2]
      # Remove year prefix if present
      file_type <- stringr::str_replace(file_type, "^\\d{4}\\s+NIS\\s+ASCII\\s+", "")
      file_type <- stringr::str_replace(file_type, "^NIS_\\d{4}_", "")
      file_type <- tolower(file_type)
      file_type <- stringr::str_replace_all(file_type, "\\s+", "_")
      return(file_type)
    }
  }

  stop("Could not extract file type from .Do file header: ", do_path)
}

#' Create Output Filename
#' @keywords internal
create_output_filename <- function(year, file_type) {
  paste0("nis_", year, "_", file_type)
}

#' Backward Compatibility Wrappers
#' @name compatibility
#' @rdname compatibility
#' @param do_path Path to the Stata \code{.Do} load-program file for the year and file type.
#' @param asc_path Path to the fixed-width NIS \code{.ASC} data file.
#' @param output_dir Directory where the parsed output is written.
NULL

#' @describeIn compatibility Load NIS Core file
#' @export
load_nis_core <- function(do_path, asc_path, output_dir) {
  load_nis_data(
    do_path = do_path,
    asc_path = asc_path,
    output_dir = output_dir,
    file_type = "core",
    replace = TRUE  # For backward compatibility
  )
}

#' @describeIn compatibility Load NIS Hospital file
#' @export
load_nis_hospital <- function(do_path, asc_path, output_dir) {
  load_nis_data(
    do_path = do_path,
    asc_path = asc_path,
    output_dir = output_dir,
    file_type = "hospital",
    replace = TRUE
  )
}

#' @describeIn compatibility Load NIS Severity file
#' @export
load_nis_severity <- function(do_path, asc_path, output_dir) {
  load_nis_data(
    do_path = do_path,
    asc_path = asc_path,
    output_dir = output_dir,
    file_type = "severity",
    replace = TRUE
  )
}

#' @describeIn compatibility Load NIS DX_PR_GRPS file
#' @export
load_nis_dx_pr_grps <- function(do_path, asc_path, output_dir) {
  load_nis_data(
    do_path = do_path,
    asc_path = asc_path,
    output_dir = output_dir,
    file_type = "dx_pr_grps",
    replace = TRUE
  )
}