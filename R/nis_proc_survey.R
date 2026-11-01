#' Survey Design Options for Lonely PSUs
#'
#' Guide for handling lonely PSUs (primary sampling units) in survey design.
#' Lonely PSUs occur when a stratum has only one cluster, making variance
#' estimation impossible within that stratum.
#'
#' @section Survey Options:
#' Set BEFORE creating survey objects using: \code{options(survey.lonely.psu = "METHOD")}
#'
#' Available methods:
#' \describe{
#'   \item{\strong{"adjust"} (RECOMMENDED)}{
#'     Centers lonely PSU at the sample grand mean rather than stratum mean.
#'     \strong{Pros:} Conservative variance estimates, epidemiologically sound,
#'     doesn't inflate false precision.
#'     \strong{Cons:} Slightly larger standard errors.
#'     \strong{Use when:} Analyzing health outcomes where precision matters (most HCUP analyses).
#'   }
#'   \item{"certainty"}{
#'     Treats lonely PSUs as certainty units (contributes to point estimate but not variance).
#'     \strong{Pros:} Variance calculation proceeds normally.
#'     \strong{Cons:} Underestimates variance, overconfident inference.
#'     \strong{Use when:} You know the PSU was sampled with certainty (rare in NIS).
#'   }
#'   \item{"remove"}{
#'     Removes lonely PSUs from analysis.
#'     \strong{Pros:} Clean variance estimation.
#'     \strong{Cons:} Loses data, biased estimates if lonely PSUs differ systematically.
#'     \strong{Use when:} Very few lonely PSUs and removal doesn't bias population representation.
#'   }
#'   \item{"average"}{
#'     Uses average of all stratum variances for lonely PSU strata.
#'     \strong{Pros:} Retains data.
#'     \strong{Cons:} Assumes lonely strata similar to others (often false).
#'     \strong{Use when:} Rarely appropriate for HCUP data.
#'   }
#'   \item{"fail"}{
#'     Throws error when lonely PSUs encountered.
#'     \strong{Use when:} Debugging or forcing explicit handling.
#'   }
#' }
#'
#' @section HCUP NIS Recommendation:
#' Use \code{options(survey.lonely.psu = "adjust")} for epidemiologically sound
#' variance estimation. This is conservative and appropriate for clinical/public
#' health inference.
#'
#' @references
#' Lumley T (2010). "Complex Surveys: A Guide to Analysis Using R"
#' @name survey_options_guide
NULL

#' NIS 2012 Redesign and Trend Weights
#'
#' Understanding the 2012 NIS sampling redesign and how to handle it.
#'
#' @section The 2012 Redesign:
#' In 2012, the NIS switched from \strong{hospital-level} to \strong{discharge-level}
#' sampling. This fundamental change means:
#' \itemize{
#'   \item Pre-2012: ~20% of hospitals sampled, ALL discharges from those hospitals included
#'   \item Post-2012: ALL hospitals contribute, but only ~20% of discharges from each
#' }
#'
#' The original DISCWT weights are \strong{not comparable} across this boundary.
#' Using them for trend analysis spanning 2011-2012 will produce biased estimates.
#'
#' @section Trend Weights:
#' HCUP provides "trend weight" files (1993-2011) that reweight pre-2012 data to be
#' comparable with post-2012 methodology. When applied:
#' \itemize{
#'   \item Some hospitals receive DISCWT = 0 (no post-2012 comparator)
#'   \item These observations are excluded from trend analyses
#'   \item This is \strong{expected and correct} behavior
#' }
#'
#' @section How HCUPkit Handles This:
#' When \code{flag_nis()} processes years spanning 2011-2012:
#' \enumerate{
#'   \item If \code{weights_dir} is provided: Trend weights are applied to years <= 2011
#'   \item Hospitals without post-2012 comparators get DISCWT = 0

#'   \item \code{create_survey_object()} removes zero-weight observations
#'   \item An informative message explains what happened
#' }
#'
#' @section Recommendations:
#' \describe{
#'   \item{For trend analysis (2011-2022):}{
#'     Use trend weights (default). Accept that ~1-2% of pre-2012 observations
#'     will be excluded. This ensures valid trend estimates.
#'   }
#'   \item{For single-year analysis (e.g., 2011 only):}{
#'     You may use original weights by setting \code{old_weights = 1}.
#'     The full sample is retained, but results are not comparable with post-2012 years.
#'   }
#'   \item{For post-2012 only (2012-2022):}{
#'     No special handling needed. Original DISCWT weights are valid.
#'   }
#' }
#'
#' @section Inspecting Trend Weights:
#' Use \code{\link{inspect_trend_weights}()} to see which hospitals are affected.
#'
#' @references
#' HCUP NIS Redesign Reports: \url{https://hcup-us.ahrq.gov/db/nation/nis/nisrelatedreports.jsp}
#' @name nis_2012_redesign
NULL

#' Inspect Trend Weight File
#'
#' Examine a trend weight file to see which hospitals are assigned zero weights.
#' Useful for understanding data exclusions in pre-2012 years.
#'
#' @param year Integer. Year to inspect (1993-2011).
#' @param weights_dir Character. Directory containing trend weight files.
#'   Default uses package installation path.
#' @param return_data Logical. If TRUE, returns the full weight data frame.
#'   If FALSE (default), just prints a summary.
#'
#' @return If \code{return_data = TRUE}, a data frame with YEAR, HOSPID_final, DISCWT.
#'   Otherwise, invisible NULL.
#'
#' @examples
#' \dontrun{
#' # See summary of 2011 trend weights
#' inspect_trend_weights(2011)
#'
#' # Get the actual data
#' weights_2011 <- inspect_trend_weights(2011, return_data = TRUE)
#' }
#'
#' @seealso \code{\link{nis_2012_redesign}} for background on the 2012 redesign.
#' @export
inspect_trend_weights <- function(year,
                                   weights_dir = NULL,
                                   return_data = FALSE) {
  if (year < 1993 || year > 2011) {
    stop("Trend weights are only available for years 1993-2011.")
  }

  if (is.null(weights_dir)) {
    weights_dir <- system.file("extdata", "trend_weights", package = "HCUPkit")
    if (weights_dir == "") {
      weights_dir <- "HCUPkit/inst/extdata/trend_weights"
    }
  }

  weights_file <- file.path(weights_dir, paste0("NIS_", year, "_HOSPITAL_TrendWt.ASC"))

  if (!file.exists(weights_file)) {
    stop("Trend weight file not found: ", weights_file)
  }

  discwt_data <- readr::read_csv(weights_file, col_names = FALSE,
                                  trim_ws = FALSE, show_col_types = FALSE) %>%
    dplyr::mutate(
      YEAR = as.numeric(substr(.data$X1, 1, 4)),
      HOSPID_final = as.numeric(substr(.data$X1, 5, 9)),
      DISCWT = as.numeric(substr(.data$X1, 11, 19))
    ) %>%
    dplyr::select(-"X1")

  n_total <- nrow(discwt_data)
  n_zero <- sum(discwt_data$DISCWT == 0)
  zero_hospitals <- discwt_data$HOSPID_final[discwt_data$DISCWT == 0]

  message("\n", paste(rep("=", 60), collapse = ""))
  message("Trend Weight Summary for ", year)
  message(paste(rep("=", 60), collapse = ""))
  message("\nTotal hospitals in file: ", n_total)
  message("Hospitals with DISCWT = 0: ", n_zero, " (", round(100 * n_zero / n_total, 1), "%)")
  message("DISCWT range (non-zero): ",
          round(min(discwt_data$DISCWT[discwt_data$DISCWT > 0]), 2), " - ",
          round(max(discwt_data$DISCWT), 2))

  if (n_zero > 0) {
    message("\nHospitals assigned zero weight (no post-2012 comparator):")
    message("  ", paste(head(zero_hospitals, 10), collapse = ", "),
            if (n_zero > 10) paste0(", ... (", n_zero - 10, " more)") else "")
  }

  message("\nThese hospitals' discharges will be excluded from trend analyses.")
  message(paste(rep("=", 60), collapse = ""), "\n")

  if (return_data) {
    return(discwt_data)
  } else {
    invisible(NULL)
  }
}

#' Internal: Get Available System Memory
#'
#' Cross-platform helper to detect available RAM.
#'
#' @return Numeric, available memory in GB. Returns `Inf` if detection fails.
#' @keywords internal
.get_available_memory <- function() {
  tryCatch({
    os <- Sys.info()["sysname"]

    if (os == "Linux") {
      # Parse /proc/meminfo for MemAvailable
      meminfo <- readLines("/proc/meminfo", warn = FALSE)
      avail_line <- grep("^MemAvailable:", meminfo, value = TRUE)
      if (length(avail_line) > 0) {
        kb <- as.numeric(gsub("[^0-9]", "", avail_line[1]))
        return(kb / 1e6)
      }
    } else if (os == "Darwin") {
      # macOS: use vm_stat
      vm_stat <- system("vm_stat 2>/dev/null", intern = TRUE)
      page_size <- 16384  # default, try to detect
      ps_line <- grep("page size of", vm_stat, value = TRUE)
      if (length(ps_line) > 0) {
        page_size <- as.numeric(gsub("[^0-9]", "", ps_line[1]))
      }
      free_line <- grep("Pages free:", vm_stat, value = TRUE)
      inactive_line <- grep("Pages inactive:", vm_stat, value = TRUE)
      free_pages <- if (length(free_line) > 0) {
        as.numeric(gsub("[^0-9]", "", free_line[1]))
      } else 0
      inactive_pages <- if (length(inactive_line) > 0) {
        as.numeric(gsub("[^0-9]", "", inactive_line[1]))
      } else 0
      return((free_pages + inactive_pages) * page_size / 1e9)
    } else if (os == "Windows") {
      # Windows: use memory.size() if available
      if (exists("memory.limit", where = "package:utils")) {
        mem_limit <- utils::memory.limit()
        mem_used <- utils::memory.size()
        return((mem_limit - mem_used) / 1024)
      }
    }

    # Fallback: cannot detect
    return(Inf)
  }, error = function(e) {
    return(Inf)
  })
}

#' Load Parquet Files with Parallel Processing
#'
#' Reads NIS parquet files from a directory and combines them into a single
#' data.table. Supports filtering by year and selecting specific columns
#' to reduce memory usage. Survey design columns (HOSPID_final, NIS_STRATUM,
#' DISCWT, YEAR) are always included regardless of \code{col_select}.
#'
#' @param parquet_dir Character. Directory containing .parquet files.
#' @param years Integer vector. Years to load (e.g., 2015:2022). NULL = all files.
#' @param col_select Character vector. Columns to load. NULL = all columns.
#'   Survey design columns are always included.
#' @param parallel Logical. Use parallel processing (default TRUE).
#' @param num_cores Integer. Number of cores for parallel processing (default: detectCores() - 1).
#' @param verbose Logical. If TRUE, prints progress messages.
#'
#' @return A data.table combining the data from all parquet files.
#' @importFrom arrow read_parquet open_dataset
#' @importFrom data.table rbindlist setDT
#' @importFrom parallel detectCores makeCluster stopCluster
#' @importFrom doParallel registerDoParallel
#' @importFrom foreach foreach
#' @export
#'
#' @examples
#' \dontrun{
#' # Load all years
#' data <- load_parquet_files("data/flagged_lean")
#'
#' # Load specific years with column selection
#' data <- load_parquet_files(
#'   "data/flagged_lean",
#'   years = 2016:2022,
#'   col_select = c("HIV", "anyOI", "AGE", "DIED")
#' )
#' }
load_parquet_files <- function(parquet_dir,
                                years = NULL,
                                col_select = NULL,
                                parallel = TRUE,
                                num_cores = NULL,
                                verbose = TRUE) {

  # Validate directory exists

  if (!dir.exists(parquet_dir)) {
    stop("Directory not found: ", parquet_dir,
         "\n\nPlease check the path and ensure parquet files exist.")
  }

  # Find parquet files
  all_files <- list.files(parquet_dir, pattern = "\\.parquet$", full.names = TRUE)
  if (length(all_files) == 0) {
    stop("No parquet files found in directory: ", parquet_dir)
  }

  # Filter by year if specified. Match against the FILENAME only: a
  # year-like string in the directory path must not select every file.
  if (!is.null(years)) {
    year_pattern <- paste0("(", paste(years, collapse = "|"), ")")
    parquet_files <- all_files[grepl(year_pattern, basename(all_files))]
    if (length(parquet_files) == 0) {
      stop("No parquet files found for years: ", paste(years, collapse = ", "),
           "\n\nAvailable files: ", paste(basename(all_files), collapse = ", "))
    }
    if (verbose) {
      message("Filtering to years: ", paste(years, collapse = ", "))
    }
  } else {
    parquet_files <- all_files
  }

  # Ensure required survey columns are always included
  required_cols <- c("HOSPID_final", "NIS_STRATUM", "DISCWT", "YEAR")
  if (!is.null(col_select)) {
    col_select <- unique(c(required_cols, col_select))
    if (verbose) {
      message("Loading ", length(col_select), " columns (including required survey columns)")
    }
  }

  # Calculate and display memory estimate
  total_size_bytes <- sum(file.info(parquet_files)$size)
  total_size_gb <- total_size_bytes / 1e9
  # Parquet is compressed; estimate ~3-5x expansion in memory
  estimated_ram_gb <- total_size_gb * 4

  if (verbose) {
    message("\n", paste(rep("=", 60), collapse = ""))
    message("Loading ", length(parquet_files), " parquet file(s)")
    message(paste(rep("=", 60), collapse = ""))
    message("  Files on disk: ", round(total_size_gb, 2), " GB")
    message("  Estimated RAM: ", round(estimated_ram_gb, 1), " GB")
    if (estimated_ram_gb > 8) {
      message("  \u26A0 Large dataset - ensure sufficient memory available")
    }
    message("")
  }

  # Set up cores
  if (is.null(num_cores)) {
    num_cores <- 1
  }

  # Make %dopar% available

  `%dopar%` <- foreach::`%dopar%`

  # NOTE: Parallel loading with foreach + rbindlist combine causes memory explosion
  # on large datasets (intermediate copies during combine phase). Arrow Dataset API
  # is more memory-efficient and handles parallelism internally.
  # Only use foreach for very small datasets (< 4 GB estimated, < 4 files)
  if (parallel && length(parquet_files) > 1 && length(parquet_files) <= 3 && estimated_ram_gb < 4) {
    # Only use parallel foreach for tiny datasets where memory isn't a concern
    if (verbose) message("Using parallel processing with ", num_cores, " cores...")

    cl <- parallel::makeCluster(num_cores)
    doParallel::registerDoParallel(cl)

    combined_df <- foreach::foreach(
      i = seq_along(parquet_files),
      .combine = function(...) data.table::rbindlist(list(...), use.names = TRUE, fill = TRUE),
      .multicombine = TRUE,
      .packages = c("arrow", "data.table")
    ) %dopar% {
      file_path <- parquet_files[i]
      if (!is.null(col_select)) {
        arrow::read_parquet(file_path, col_select = col_select, as_data_frame = TRUE)
      } else {
        arrow::read_parquet(file_path, as_data_frame = TRUE)
      }
    }

    parallel::stopCluster(cl)
    rm(cl)
    gc()

  } else {
    # Use Arrow Dataset API - much more memory-efficient than loading files into a list
    # Arrow handles streaming and memory management internally
    if (verbose) {
      message("Using Arrow Dataset API for memory-efficient loading...")
    }

    # Open all parquet files as a unified dataset
    ds <- arrow::open_dataset(parquet_files)

    # Apply column selection and collect
    if (!is.null(col_select)) {
      # Only select columns that actually exist in the dataset
      available_cols <- names(ds)
      cols_to_use <- intersect(col_select, available_cols)
      missing_cols <- setdiff(col_select, available_cols)

      if (length(missing_cols) > 0 && verbose) {
        message("  Note: ", length(missing_cols), " requested columns not found in data: ",
                paste(head(missing_cols, 5), collapse = ", "),
                if (length(missing_cols) > 5) paste0(" (and ", length(missing_cols) - 5, " more)") else "")
      }

      if (verbose) {
        message("  Selecting ", length(cols_to_use), " columns from dataset...")
      }

      combined_df <- ds %>%
        dplyr::select(dplyr::all_of(cols_to_use)) %>%
        dplyr::collect()
    } else {
      combined_df <- dplyr::collect(ds)
    }

    # Convert to data.table for efficiency
    data.table::setDT(combined_df)
    gc()
  }

  if (nrow(combined_df) == 0) {
    stop("No valid data loaded from parquet files")
  }

  if (!data.table::is.data.table(combined_df)) {
    data.table::setDT(combined_df)
  }

  if (verbose) {
    message("\n", paste(rep("-", 60), collapse = ""))
    message("Loaded: ", format(nrow(combined_df), big.mark = ","), " rows x ",
            ncol(combined_df), " columns")
    actual_ram <- object.size(combined_df) / 1e9
    message("Actual RAM used: ", round(actual_ram, 2), " GB")
    message(paste(rep("-", 60), collapse = ""))
  }

  combined_df
}

#' Create a Survey Design Object
#'
#' Creates a survey design object from a data.table/tibble using srvyr.
#' Includes validation of required variables, weight checking, and HOSPID type coercion.
#'
#' @param data A data.table or tibble containing the survey data.
#' @param id_var Character. Column name for the primary clustering variable (default "HOSPID_final").
#' @param weight_var Character. Column name for the weight variable (default "DISCWT").
#' @param strata_var Character. Column name for the stratification variable (default "NIS_STRATUM").
#' @param nest Logical. Passed to as_survey_design (default TRUE).
#' @param lonely_psu Character. Method for handling lonely PSUs. One of: "adjust" (default),
#'   "certainty", "remove", "average", "fail". See \code{?survey_options_guide} for details.
#' @param validate_weights Logical. If TRUE (default), checks for invalid weights and removes them.
#' @param cross_year_ids Logical. If TRUE and multiple years are present in \code{YEAR},
#'   crosses \code{id_var} and \code{strata_var} with \code{YEAR} so that recurring annual
#'   hospital and stratum codes are treated as distinct across independent NIS sample years
#'   (default FALSE).
#' @param verbose Logical. If TRUE, prints progress messages.
#'
#' @return A tbl_svy survey design object.
#' @importFrom srvyr as_survey_design
#' @importFrom rlang sym
#' @importFrom dplyr filter
#' @export
#'
#' @examples
#' \dontrun{
#' # Create survey object from loaded NIS data
#' survey <- create_survey_object(nis_data)
#'
#' # With custom lonely PSU handling
#' survey <- create_survey_object(nis_data, lonely_psu = "certainty")
#' }
create_survey_object <- function(data,
                                 id_var = "HOSPID_final",
                                 weight_var = "DISCWT",
                                 strata_var = "NIS_STRATUM",
                                 nest = TRUE,
                                 lonely_psu = "adjust",
                                 validate_weights = TRUE,
                                 cross_year_ids = FALSE,
                                 verbose = TRUE) {

  valid_methods <- c("adjust", "certainty", "remove", "average", "fail")
  if (!lonely_psu %in% valid_methods) {
    stop("Invalid lonely_psu method. Must be one of: ", paste(valid_methods, collapse = ", "),
         "\nSee ?survey_options_guide for details.")
  }
  options(survey.lonely.psu = lonely_psu)
  if (verbose) {
    message("Survey option set: survey.lonely.psu = '", lonely_psu, "'")
  }

  mandatory_vars <- c(id_var, weight_var, strata_var)
  missing_vars <- setdiff(mandatory_vars, names(data))
  if (length(missing_vars) > 0) {
    stop("ERROR: Missing required survey design variable(s): ",
         paste(missing_vars, collapse = ", "))
  }

  # Check for charges without cost conversion
  .check_charge_vs_cost(data)

  # CRITICAL: Ensure HOSPID is numeric (not factor or character)
  if (is.factor(data[[id_var]]) || is.character(data[[id_var]])) {
    if (verbose) message("Converting ", id_var, " from ", class(data[[id_var]]), " to numeric...")
    if (data.table::is.data.table(data)) {
      data[, (id_var) := as.numeric(as.character(get(id_var)))]
    } else {
      data[[id_var]] <- as.numeric(as.character(data[[id_var]]))
    }
  }

  # Validate weights
  if (validate_weights) {
    n_na <- sum(is.na(data[[weight_var]]))
    n_zero <- sum(data[[weight_var]] == 0, na.rm = TRUE)
    n_negative <- sum(data[[weight_var]] < 0, na.rm = TRUE)
    n_invalid <- n_na + n_zero + n_negative

    if (n_invalid > 0) {
      # Check if this is likely due to trend weights (2011 or earlier with zeros)
      has_year <- "YEAR" %in% names(data)
      is_trend_weight_issue <- has_year && n_zero > 0 &&
        any(data[["YEAR"]] <= 2011, na.rm = TRUE)

      if (is_trend_weight_issue) {
        # Informative message for trend weight scenario
        message("\n", paste(rep("-", 70), collapse = ""))
        message("NOTE: Removing ", format(n_invalid, big.mark = ","),
                " observations with zero/invalid weights.")
        message("\nThis is expected when using HCUP trend weights for pre-2012 data.")
        message("The 2012 NIS redesign changed sampling methodology. HCUP provides trend")
        message("weights that assign DISCWT=0 to hospitals without post-2012 comparators,")
        message("ensuring valid cross-year trend analyses.")
        message("\nFor details, see: https://hcup-us.ahrq.gov/db/nation/nis/nisrelatedreports.jsp")
        message(paste(rep("-", 70), collapse = ""), "\n")
      } else {
        # Generic warning for other cases
        warning("Found ", format(n_invalid, big.mark = ","),
                " observations with invalid weights",
                if (n_na > 0) paste0(" (", n_na, " NA)") else "",
                if (n_zero > 0) paste0(" (", n_zero, " zero)") else "",
                if (n_negative > 0) paste0(" (", n_negative, " negative)") else "",
                ". Removing...",
                call. = FALSE)
      }

      if (data.table::is.data.table(data)) {
        data <- data[!is.na(get(weight_var)) & get(weight_var) > 0]
      } else {
        data <- dplyr::filter(data, !is.na(.data[[weight_var]]) & .data[[weight_var]] > 0)
      }
    }
  }

  # Cross cluster and stratum identifiers with YEAR for pooled multi-year designs
  if (isTRUE(cross_year_ids) && "YEAR" %in% names(data) &&
      length(unique(data[["YEAR"]][!is.na(data[["YEAR"]])])) > 1L) {
    if (verbose) {
      message("Crossing ", id_var, " and ", strata_var,
              " with YEAR for multi-year pooled survey design...")
    }
    if (data.table::is.data.table(data)) {
      data <- data.table::copy(data)
      data[, (id_var) := as.numeric(interaction(get("YEAR"), get(id_var), drop = TRUE, sep = "_"))]
      data[, (strata_var) := interaction(get("YEAR"), get(strata_var), drop = TRUE, sep = "_")]
    } else {
      data[[id_var]] <- as.numeric(interaction(data[["YEAR"]], data[[id_var]], drop = TRUE, sep = "_"))
      data[[strata_var]] <- interaction(data[["YEAR"]], data[[strata_var]], drop = TRUE, sep = "_")
    }
  }

  # Ensure strata is a factor
  if (!is.factor(data[[strata_var]])) {
    if (data.table::is.data.table(data)) {
      data[, (strata_var) := as.factor(get(strata_var))]
    } else {
      data[[strata_var]] <- as.factor(data[[strata_var]])
    }
  }

  # Check for constant (unweighted) data
  wts_valid <- data[[weight_var]][!is.na(data[[weight_var]])]
  if (length(wts_valid) > 0 && length(unique(wts_valid)) == 1) {
    stop(
      "All weights in '", weight_var, "' are identical (value = ",
      unique(data[[weight_var]]), "). ",
      "This suggests unweighted data, which will produce invalid national estimates. ",
      "NIS requires discharge-level sampling weights (DISCWT) for valid inference. ",
      "Check that the correct weight variable is specified and that weight data ",
      "has been properly merged.",
      call. = FALSE
    )
  }

  # Check for pre-filtered data (subpopulation warning)
  n_strata <- length(unique(as.character(data[[strata_var]])))
  if (n_strata < 50) {
    warning(
      "Only ", n_strata, " unique stratum value(s) detected (typical NIS data has 100-200). ",
      "If you filtered your data before creating the survey design, ",
      "variance estimates will be INCORRECT. Use apply_analysis_exclusions() ",
      "on the full survey object instead.",
      call. = FALSE
    )
  }

  if (verbose) {
    message("Creating survey design object with:")
    message("  Cluster ID = ", id_var)
    message("  Weight = ", weight_var)
    message("  Strata = ", strata_var)
    message("  Observations = ", format(nrow(data), big.mark = ","))
  }

  survey_obj <- data %>%
    srvyr::as_survey_design(
      ids = rlang::sym(id_var),
      strata = rlang::sym(strata_var),
      weights = rlang::sym(weight_var),
      nest = nest
    )

  if (verbose) {
    n_strata <- length(unique(survey_obj$variables[[strata_var]]))
    n_clusters <- length(unique(survey_obj$variables[[id_var]]))
    message("  Unique strata: ", n_strata)
    message("  Unique clusters: ", n_clusters)
  }

  survey_obj
}

#' Process Parquet Files into a Survey Design Object
#'
#' Main wrapper function that reads and combines parquet files from a directory,
#' then creates a survey design object. This is the recommended way to create
#' survey objects for NIS analysis.
#'
#' @param parquet_dir Character. Directory containing .parquet files.
#' @param output_file Character. Path to save RDS file. If NULL or NA, does not save.
#'   Relative paths are relative to the current working directory (not parquet_dir).
#' @param years Integer vector. Years to load (e.g., 2015:2022). NULL = all files.
#' @param col_select Character vector. Columns to load. NULL = all columns.
#'   Survey design columns are always included automatically.
#' @param subset_formula Formula. Optional filter to apply after survey creation.
#'   Example: \code{~ HIV == 1} or \code{~ YEAR >= 2015 & anyOI == 1}.
#'   Filtering after design creation properly accounts for survey weights.
#' @param id_var Character. Clustering variable name; default "HOSPID_final".
#' @param weight_var Character. Weight variable name; default "DISCWT".
#' @param strata_var Character. Stratification variable name; default "NIS_STRATUM".
#' @param nest Logical. Passed to as_survey_design; default TRUE.
#' @param lonely_psu Character. Method for handling lonely PSUs; default "adjust".
#'   See \code{\link{survey_options_guide}} for details.
#' @param validate_weights Logical. Check and remove invalid weights; default TRUE.
#' @param cross_year_ids Logical. If TRUE and multiple years are present in \code{YEAR},
#'   crosses \code{id_var} and \code{strata_var} with \code{YEAR} so that recurring annual
#'   hospital and stratum codes are treated as distinct across independent NIS sample years
#'   (default FALSE).
#' @param parallel Logical. Use parallel processing for file loading; default TRUE.
#' @param num_cores Integer. Number of cores for parallel processing (default: detectCores() - 1).
#' @param complete_case_vars Character vector. Variable names to require non-missing.
#'   E.g. \code{c("AGE", "DIED", "FEMALE", "RACE")}. Applied via survey subset().
#'   NULL = no complete-case filtering (default).
#' @param exclusion_report_file Character. Path to save an exclusion report .rds file.
#'   NULL = don't save (default).
#' @param max_memory_gb Numeric. Maximum RAM (GB) to allow for the estimated dataset.
#'   Default \code{NULL} auto-detects available system memory. Set to \code{Inf} to bypass
#'   memory checks entirely. When estimated RAM exceeds 80 percent of available, a warning
#'   is issued with suggestions. When it exceeds 95 percent, an error is raised.
#' @param verbose Logical. If TRUE, prints progress messages.
#'
#' @return A survey design object (tbl_svy). If \code{complete_case_vars} is used,
#'   the object has an \code{"exclusion_report"} attribute attached.
#'
#' @examples
#' \dontrun{
#' # Load all years, all columns
#' survey <- process_parquet_to_survey("data/flagged_lean")
#'
#' # Load specific years
#' survey <- process_parquet_to_survey(
#'   "data/flagged_lean",
#'   years = 2015:2022
#' )
#'
#' # Load only needed columns (reduces memory)
#' survey <- process_parquet_to_survey(
#'   "data/flagged_lean",
#'   col_select = c("HIV", "anyOI", "AGE", "FEMALE", "RACE", "DIED")
#' )
#'
#' # Apply subset after creation (proper survey methodology)
#' hiv_survey <- process_parquet_to_survey(
#'   "data/flagged_lean",
#'   subset_formula = ~ HIV == 1
#' )
#' }
#'
#' @seealso \code{\link{flag_nis}} for creating flagged parquet files,
#'   \code{\link{create_survey_object}} for the underlying survey creation,
#'   \code{\link{survey_options_guide}} for lonely PSU handling options.
#'
#' @export
process_parquet_to_survey <- function(parquet_dir,
                                       output_file = NULL,
                                       years = NULL,
                                       col_select = NULL,
                                       subset_formula = NULL,
                                       id_var = "HOSPID_final",
                                       weight_var = "DISCWT",
                                       strata_var = "NIS_STRATUM",
                                       nest = TRUE,
                                       lonely_psu = "adjust",
                                       validate_weights = TRUE,
                                       cross_year_ids = FALSE,
                                       parallel = TRUE,
                                       num_cores = NULL,
                                       complete_case_vars = NULL,
                                       exclusion_report_file = NULL,
                                       max_memory_gb = NULL,
                                       verbose = TRUE) {

  # Validate subset_formula if provided
  if (!is.null(subset_formula) && !inherits(subset_formula, "formula")) {
    stop("subset_formula must be a formula (e.g., ~ HIV == 1), not a ",
         class(subset_formula)[1],
         "\n\nExample: process_parquet_to_survey(..., subset_formula = ~ HIV == 1)")
  }

  if (verbose) {
    message("\n", paste(rep("=", 70), collapse = ""))
    message("CREATING SURVEY DESIGN OBJECT")
    message(paste(rep("=", 70), collapse = ""))
    message("Source directory: ", parquet_dir)
    if (!is.null(years)) {
      message("Years: ", paste(range(years), collapse = "-"))
    }
    if (!is.null(col_select)) {
      message("Columns: ", length(col_select), " selected")
    }
    message("")
  }

  # --- Memory check ---
  if (!identical(max_memory_gb, Inf)) {
    # Estimate dataset size from parquet files
    all_files <- list.files(parquet_dir, pattern = "\\.parquet$", full.names = TRUE)
    if (!is.null(years)) {
      year_pattern <- paste0("(", paste(years, collapse = "|"), ")")
      check_files <- all_files[grepl(year_pattern, basename(all_files))]
    } else {
      check_files <- all_files
    }

    if (length(check_files) > 0) {
      total_size_bytes <- sum(file.info(check_files)$size)
      estimated_ram_gb <- total_size_bytes / 1e9 * 4  # ~4x compression ratio

      available_gb <- if (!is.null(max_memory_gb)) {
        max_memory_gb
      } else {
        .get_available_memory()
      }

      if (is.finite(available_gb) && estimated_ram_gb > 0) {
        usage_pct <- estimated_ram_gb / available_gb

        if (usage_pct > 0.95) {
          stop("Estimated dataset size (", round(estimated_ram_gb, 1), " GB) ",
               "exceeds 95% of available memory (",
               round(available_gb, 1), " GB).\n\n",
               "Suggestions:\n",
               "  - Use col_select to load fewer columns\n",
               "  - Load fewer years\n",
               "  - Set max_memory_gb = Inf to bypass this check\n",
               "  - Free memory by removing large objects: rm(...); gc()",
               call. = FALSE)
        } else if (usage_pct > 0.80) {
          warning("Estimated dataset size (", round(estimated_ram_gb, 1), " GB) ",
                  "uses >80% of available memory (",
                  round(available_gb, 1), " GB).\n",
                  "Consider using col_select to load fewer columns, ",
                  "or loading fewer years.",
                  call. = FALSE)
        }

        if (verbose) {
          message("Memory check: estimated ", round(estimated_ram_gb, 1),
                  " GB / ", round(available_gb, 1), " GB available (",
                  round(usage_pct * 100), "%)")
        }
      }
    }
  }

  # Load parquet files with year/column filtering
  cleaned_df <- load_parquet_files(
    parquet_dir = parquet_dir,
    years = years,
    col_select = col_select,
    parallel = parallel,
    num_cores = num_cores,
    verbose = verbose
  )

  if (verbose) message("\nCreating survey design...")

  # Create the survey design object
  survey_obj <- create_survey_object(
    data = cleaned_df,
    id_var = id_var,
    weight_var = weight_var,
    strata_var = strata_var,
    nest = nest,
    lonely_psu = lonely_psu,
    validate_weights = validate_weights,
    cross_year_ids = cross_year_ids,
    verbose = verbose
  )

  # CRITICAL: Remove intermediate data to free memory
  rm(cleaned_df)
  gc()
  if (verbose) message("Memory freed after survey object creation.")

  # Apply analytic subsetting after survey design creation, if provided
  if (!is.null(subset_formula)) {
    if (verbose) {
      message("\nApplying subset: ", deparse(subset_formula))
    }
    n_before <- nrow(survey_obj)
    survey_obj <- subset(survey_obj, eval(rlang::f_rhs(subset_formula)))
    n_after <- nrow(survey_obj)
    if (verbose) {
      message("  Rows: ", format(n_before, big.mark = ","), " -> ",
              format(n_after, big.mark = ","),
              " (", round(100 * n_after / n_before, 1), "% retained)")
    }
  }

  # Apply analysis exclusions (complete-case) if requested
  if (!is.null(complete_case_vars)) {
    result <- apply_analysis_exclusions(
      survey_obj,
      complete_case_vars = complete_case_vars,
      save_report = exclusion_report_file,
      verbose = verbose
    )
    survey_obj <- result$survey
    attr(survey_obj, "exclusion_report") <- result$exclusion_report
    rm(result); gc(verbose = FALSE)
  }

  # Save the survey object if output_file is provided
  if (!is.null(output_file) && !is.na(output_file)) {
    # Create directory if needed
    output_dir <- dirname(output_file)
    if (output_dir != "." && !dir.exists(output_dir)) {
      dir.create(output_dir, recursive = TRUE)
      if (verbose) message("\nCreated output directory: ", output_dir)
    }

    if (verbose) message("\nSaving survey object...")
    tryCatch({
      saveRDS(survey_obj, output_file, compress = TRUE)
      file_size_mb <- round(file.info(output_file)$size / 1e6, 1)
      if (verbose) {
        message("  Saved to: ", normalizePath(output_file, mustWork = FALSE))
        message("  File size: ", file_size_mb, " MB")
      }
    }, error = function(e) {
      warning("Failed to save survey object: ", e$message, call. = FALSE)
    })
  }

  if (verbose) {
    message("\n", paste(rep("=", 70), collapse = ""))
    message("SURVEY OBJECT READY")
    message("  Observations: ", format(nrow(survey_obj), big.mark = ","))
    message("  Variables: ", ncol(survey_obj$variables))
    message(paste(rep("=", 70), collapse = ""), "\n")
  }

  survey_obj
}


#' Summarize a Survey Design Object
#'
#' Provides a quick overview of a survey design object including sample size,
#' years covered, strata/cluster counts, and condition flags present.
#' Useful for validating survey objects before analysis.
#'
#' @param survey_obj A srvyr survey design object (tbl_svy).
#' @param condition_patterns Character vector. Regex patterns to identify condition
#'   flag columns (default: common OI/comorbidity patterns).
#' @param print Logical. If TRUE (default), prints summary to console.
#'   If FALSE, returns summary list silently.
#'
#' @return Invisibly returns a list with summary components:
#'   \itemize{
#'     \item n_obs: Total observations
#'     \item n_weighted: Weighted population estimate
#'     \item years: Vector of years in data
#'     \item n_strata: Number of unique strata
#'     \item n_clusters: Number of unique clusters (PSUs)
#'     \item n_variables: Number of variables
#'     \item conditions: Character vector of condition flag columns found
#'     \item weight_summary: Summary statistics for weights
#'   }
#'
#' @examples
#' \dontrun{
#' # Quick summary
#' summarize_survey(survey_obj)
#'
#' # Capture summary without printing
#' info <- summarize_survey(survey_obj, print = FALSE)
#' info$n_obs
#' info$conditions
#' }
#'
#' @export
summarize_survey <- function(survey_obj,
                              condition_patterns = c("^HIV$", "^anyOI$", "OI$", "_died$",
                                                     "candida", "PJP", "crypto", "toxo",
                                                     "TB$", "cmv", "histo", "MAC"),
                              print = TRUE) {

  # Validate input
  if (!inherits(survey_obj, "tbl_svy")) {
    stop("survey_obj must be a srvyr survey design object (tbl_svy).\n",
         "Create one with process_parquet_to_survey() or as_survey_design().")
  }

  vars_data <- survey_obj$variables

  # Basic counts
  n_obs <- nrow(vars_data)

  # Weighted total
  n_weighted <- tryCatch({
    sum(vars_data$DISCWT, na.rm = TRUE)
  }, error = function(e) NA_real_)

  # Years
  years <- if ("YEAR" %in% names(vars_data)) {
    sort(unique(vars_data$YEAR))
  } else {
    NA
  }

  # Strata and clusters
  strata_var <- if ("NIS_STRATUM" %in% names(vars_data)) "NIS_STRATUM" else NULL
  cluster_var <- if ("HOSPID_final" %in% names(vars_data)) {
    "HOSPID_final"
  } else if ("HOSP_NIS" %in% names(vars_data)) {
    "HOSP_NIS"
  } else {
    NULL
  }

  n_strata <- if (!is.null(strata_var)) length(unique(vars_data[[strata_var]])) else NA
  n_clusters <- if (!is.null(cluster_var)) length(unique(vars_data[[cluster_var]])) else NA

  # Variables
  n_variables <- ncol(vars_data)
  all_vars <- names(vars_data)

  # Find condition flags
  conditions <- character(0)
  for (pattern in condition_patterns) {
    matches <- grep(pattern, all_vars, value = TRUE, ignore.case = TRUE)
    conditions <- unique(c(conditions, matches))
  }
  conditions <- sort(conditions)

  # Weight summary
  weight_summary <- if ("DISCWT" %in% names(vars_data)) {
    list(
      min = min(vars_data$DISCWT, na.rm = TRUE),
      median = stats::median(vars_data$DISCWT, na.rm = TRUE),
      max = max(vars_data$DISCWT, na.rm = TRUE),
      n_zero = sum(vars_data$DISCWT == 0, na.rm = TRUE),
      n_na = sum(is.na(vars_data$DISCWT))
    )
  } else {
    NULL
  }

  # Build result
  result <- list(
    n_obs = n_obs,
    n_weighted = n_weighted,
    years = years,
    n_strata = n_strata,
    n_clusters = n_clusters,
    n_variables = n_variables,
    conditions = conditions,
    weight_summary = weight_summary
  )

  # Print if requested
  if (print) {
    cat("\n", paste(rep("=", 60), collapse = ""), "\n", sep = "")
    cat("SURVEY OBJECT SUMMARY\n")
    cat(paste(rep("=", 60), collapse = ""), "\n\n", sep = "")

    cat("Observations:   ", format(n_obs, big.mark = ","), "\n", sep = "")
    if (!is.na(n_weighted)) {
      cat("Weighted total: ", format(round(n_weighted), big.mark = ","), "\n", sep = "")
    }

    if (!all(is.na(years))) {
      cat("Years:          ", paste(range(years), collapse = "-"),
          " (", length(years), " years)\n", sep = "")
    }

    if (!is.na(n_strata)) cat("Strata:         ", n_strata, "\n", sep = "")
    if (!is.na(n_clusters)) cat("Clusters:       ", format(n_clusters, big.mark = ","), "\n", sep = "")
    cat("Variables:      ", n_variables, "\n", sep = "")

    if (length(conditions) > 0) {
      cat("\nCondition flags found (", length(conditions), "):\n", sep = "")
      # Print in columns
      n_cols <- 3
      for (i in seq(1, length(conditions), by = n_cols)) {
        chunk <- conditions[i:min(i + n_cols - 1, length(conditions))]
        cat("  ", paste(sprintf("%-20s", chunk), collapse = ""), "\n", sep = "")
      }
    }

    if (!is.null(weight_summary)) {
      cat("\nWeights (DISCWT):\n")
      cat("  Range: ", round(weight_summary$min, 1), " - ", round(weight_summary$max, 1), "\n", sep = "")
      cat("  Median: ", round(weight_summary$median, 1), "\n", sep = "")
      if (weight_summary$n_zero > 0) {
        cat("  Zero weights: ", format(weight_summary$n_zero, big.mark = ","),
            " (trend weights)\n", sep = "")
      }
      if (weight_summary$n_na > 0) {
        cat("  Missing weights: ", weight_summary$n_na, "\n", sep = "")
      }
    }

    cat("\n", paste(rep("=", 60), collapse = ""), "\n", sep = "")
  }

  invisible(result)
}


#' Check Missing Data in Survey Object
#'
#' Examines missingness in key variables, providing both unweighted counts
#' and weighted estimates. Useful for assessing data quality before analysis.
#'
#' @param survey_obj A srvyr survey design object (tbl_svy).
#' @param vars Character vector. Variables to check for missingness.
#'   If NULL (default), checks common demographic/outcome variables.
#' @param warn_threshold Numeric. Warn if any variable exceeds this percent missing
#'   (default: 5).
#' @param print Logical. If TRUE (default), prints summary to console.
#'
#' @return Invisibly returns a data.frame with columns:
#'   \itemize{
#'     \item variable: Variable name
#'     \item n_missing: Unweighted count of missing
#'     \item pct_missing: Unweighted percent missing
#'     \item n_missing_weighted: Weighted count of missing
#'     \item pct_missing_weighted: Weighted percent missing
#'   }
#'
#' @examples
#' \dontrun{
#' # Check default variables
#' check_missing(survey_obj)
#'
#' # Check specific variables
#' check_missing(survey_obj, vars = c("AGE", "RACE", "PAY1", "TOTCHG"))
#'
#' # Capture results
#' missing_info <- check_missing(survey_obj, print = FALSE)
#' }
#'
#' @export
check_missing <- function(survey_obj,
                           vars = NULL,
                           warn_threshold = 5,
                           print = TRUE) {

  # Validate input
  if (!inherits(survey_obj, "tbl_svy")) {
    stop("survey_obj must be a srvyr survey design object (tbl_svy).")
  }

  vars_data <- survey_obj$variables

  # Default variables to check
  if (is.null(vars)) {
    default_vars <- c("AGE", "AGE_grp", "FEMALE", "RACE", "PAY1", "DIED",
                      "LOS", "TOTCHG", "TOTCOST", "REGION", "DQTR", "ZIPINC_QRTL")
    vars <- intersect(default_vars, names(vars_data))

    if (length(vars) == 0) {
      stop("No default variables found in data. Please specify 'vars' parameter.")
    }
  }

  # Check which vars exist
  missing_vars <- setdiff(vars, names(vars_data))
  if (length(missing_vars) > 0) {
    warning("Variables not found in data: ", paste(missing_vars, collapse = ", "))
    vars <- intersect(vars, names(vars_data))
  }

  if (length(vars) == 0) {
    stop("No valid variables to check.")
  }

  n_total <- nrow(vars_data)
  has_weights <- "DISCWT" %in% names(vars_data)
  total_weight <- if (has_weights) sum(vars_data$DISCWT, na.rm = TRUE) else NA

  # Calculate missingness for each variable
  results <- lapply(vars, function(v) {
    n_miss <- sum(is.na(vars_data[[v]]))
    pct_miss <- 100 * n_miss / n_total

    if (has_weights) {
      # Weighted missing count
      n_miss_wt <- sum(vars_data$DISCWT[is.na(vars_data[[v]])], na.rm = TRUE)
      pct_miss_wt <- 100 * n_miss_wt / total_weight
    } else {
      n_miss_wt <- NA
      pct_miss_wt <- NA
    }

    data.frame(
      variable = v,
      n_missing = n_miss,
      pct_missing = round(pct_miss, 2),
      n_missing_weighted = round(n_miss_wt),
      pct_missing_weighted = round(pct_miss_wt, 2),
      stringsAsFactors = FALSE
    )
  })

  result_df <- do.call(rbind, results)
  rownames(result_df) <- NULL

  # Check for high missingness
  high_missing <- result_df$variable[result_df$pct_missing > warn_threshold]

  # Print if requested
  if (print) {
    cat("\n", paste(rep("-", 60), collapse = ""), "\n", sep = "")
    cat("MISSING DATA CHECK\n")
    cat(paste(rep("-", 60), collapse = ""), "\n\n", sep = "")

    cat("Total observations: ", format(n_total, big.mark = ","), "\n\n", sep = "")

    # Print table
    cat(sprintf("%-15s %12s %8s", "Variable", "N Missing", "Pct"))
    if (has_weights) {
      cat(sprintf(" %14s %8s", "Weighted N", "Wt Pct"))
    }
    cat("\n")
    cat(paste(rep("-", if (has_weights) 60 else 38), collapse = ""), "\n", sep = "")

    for (i in seq_len(nrow(result_df))) {
      row <- result_df[i, ]
      cat(sprintf("%-15s %12s %7.1f%%",
                  row$variable,
                  format(row$n_missing, big.mark = ","),
                  row$pct_missing))
      if (has_weights) {
        cat(sprintf(" %14s %7.1f%%",
                    format(row$n_missing_weighted, big.mark = ","),
                    row$pct_missing_weighted))
      }
      cat("\n")
    }

    cat(paste(rep("-", if (has_weights) 60 else 38), collapse = ""), "\n", sep = "")

    if (length(high_missing) > 0) {
      cat("\n! WARNING: >", warn_threshold, "% missing in: ",
          paste(high_missing, collapse = ", "), "\n", sep = "")
    } else {
      cat("\nAll variables below ", warn_threshold, "% missing threshold.\n", sep = "")
    }
  }

  invisible(result_df)
}


#' Apply Analysis Exclusions to Survey Object
#'
#' Applies complete-case exclusion and/or custom filters
#' to a survey design object with full reporting of exclusion counts (unweighted
#' and weighted, overall and per-year).
#'
#' @param survey_obj A srvyr survey design object (tbl_svy).
#' @param complete_case_vars Character vector. Variable names to require non-missing.
#'   E.g. \code{c("AGE", "DIED", "FEMALE", "RACE")}. NULL = no complete-case filtering.
#' @param custom_filter Formula. Optional additional filter to apply, e.g. \code{~ HIV == 1}.
#' @param year_var Character. Name of the year variable (default "YEAR").
#' @param weight_var Character. Name of the weight variable (default "DISCWT").
#' @param save_report Character. Path to save the exclusion report as an .rds file.
#'   NULL = don't save.
#' @param verbose Logical. If TRUE (default), prints a formatted summary.
#'
#' @return A list with two elements:
#' \describe{
#'   \item{survey}{The filtered tbl_svy survey design object.}
#'   \item{exclusion_report}{A list containing:
#'     \describe{
#'       \item{steps}{data.frame of per-step exclusion counts}
#'       \item{per_year}{data.frame of per-step, per-year exclusion counts}
#'       \item{cumulative}{data.frame of overall cumulative exclusion summary}
#'       \item{parameters}{list of parameters used}
#'     }
#'   }
#' }
#'
#' @examples
#' \dontrun{
#' result <- apply_analysis_exclusions(
#'   survey_obj,
#'   complete_case_vars = c("AGE", "DIED", "FEMALE", "RACE"),
#'   save_report = "output/exclusion_report.rds"
#' )
#' survey_obj <- result$survey
#' }
#'
#' @seealso \code{\link{process_parquet_to_survey}} which can call this automatically.
#' @export
apply_analysis_exclusions <- function(survey_obj,
                                       complete_case_vars = NULL,
                                       custom_filter = NULL,
                                       year_var = "YEAR",
                                       weight_var = "DISCWT",
                                       save_report = NULL,
                                       verbose = TRUE) {

  if (!inherits(survey_obj, "tbl_svy")) {
    stop("survey_obj must be a srvyr survey design object (tbl_svy).")
  }

  if (!is.null(custom_filter) && !inherits(custom_filter, "formula")) {
    stop("custom_filter must be a formula (e.g., ~ HIV == 1).")
  }

  vars_data <- survey_obj$variables
  .check_charge_vs_cost(vars_data)
  has_year <- year_var %in% names(vars_data)
  has_weight <- weight_var %in% names(vars_data)
  n_original <- nrow(vars_data)

  # Storage for report
  steps_list <- list()
  per_year_list <- list()

  # Helper: compute exclusion counts from a logical keep vector on $variables.
  # This avoids holding two survey objects -- we only read the data.table reference.
  record_step_from_mask <- function(step_name, keep_mask) {
    vd <- survey_obj$variables
    n_b <- nrow(vd)
    n_a <- sum(keep_mask)
    n_rm <- n_b - n_a

    wt_rm <- if (has_weight) {
      sum(vd[[weight_var]][!keep_mask], na.rm = TRUE)
    } else {
      NA_real_
    }

    pct_rm <- if (n_b > 0) round(100 * n_rm / n_b, 2) else 0

    step_row <- data.frame(
      step_name = step_name,
      n_before = n_b,
      n_after = n_a,
      n_removed = n_rm,
      n_removed_weighted = round(wt_rm),
      pct_removed = pct_rm,
      stringsAsFactors = FALSE
    )

    # Per-year breakdown
    yr_rows <- NULL
    if (has_year) {
      yr_vec <- vd[[year_var]]
      years_all <- sort(unique(yr_vec))
      yr_rows <- do.call(rbind, lapply(years_all, function(y) {
        in_year <- yr_vec == y
        nb <- sum(in_year)
        na_val <- sum(in_year & keep_mask)
        nrm <- nb - na_val
        wt_rm_yr <- if (has_weight) sum(vd[[weight_var]][in_year & !keep_mask], na.rm = TRUE) else NA_real_

        data.frame(
          step_name = step_name,
          YEAR = as.integer(y),
          n_before = nb,
          n_after = na_val,
          n_removed = nrm,
          n_removed_weighted = round(wt_rm_yr),
          pct_removed = if (nb > 0) round(100 * nrm / nb, 2) else 0,
          stringsAsFactors = FALSE
        )
      }))
    }

    list(step = step_row, per_year = yr_rows)
  }

  # ---------------------------------------------------------------------------
  # Build all exclusion masks on vars_data FIRST (no copies), then apply once.
  # Each step reports relative to the population surviving all prior steps,
  # but the actual subset() call happens only once at the end.
  # ---------------------------------------------------------------------------

  keep_final <- rep(TRUE, nrow(vars_data))

  # --- Step 1: Complete-case ---
  if (!is.null(complete_case_vars)) {
    existing_vars <- intersect(complete_case_vars, names(vars_data))
    missing_vars <- setdiff(complete_case_vars, names(vars_data))

    if (length(missing_vars) > 0) {
      warning("complete_case_vars not found in data: ", paste(missing_vars, collapse = ", "))
    }

    if (length(existing_vars) > 0) {
      if (verbose) {
        message("\nApplying complete-case exclusion on: ", paste(existing_vars, collapse = ", "))
      }

      cc_mask <- rep(TRUE, nrow(vars_data))
      for (v in existing_vars) {
        cc_mask <- cc_mask & !is.na(vars_data[[v]])
      }

      # Report complete-case relative to current population
      cc_in_prior <- keep_final
      n_b <- sum(cc_in_prior)
      n_a <- sum(cc_in_prior & cc_mask)
      n_rm <- n_b - n_a
      wt_rm <- if (has_weight) sum(vars_data[[weight_var]][cc_in_prior & !cc_mask], na.rm = TRUE) else NA_real_
      pct_rm <- if (n_b > 0) round(100 * n_rm / n_b, 2) else 0

      cc_step <- data.frame(step_name = "complete_case", n_before = n_b, n_after = n_a,
                            n_removed = n_rm, n_removed_weighted = round(wt_rm),
                            pct_removed = pct_rm, stringsAsFactors = FALSE)
      steps_list <- c(steps_list, list(cc_step))

      # Per-year for complete-case
      if (has_year) {
        yr_vec <- vars_data[[year_var]]
        years_all <- sort(unique(yr_vec))
        yr_rows <- do.call(rbind, lapply(years_all, function(y) {
          in_year_prior <- cc_in_prior & yr_vec == y
          nb <- sum(in_year_prior)
          na_val <- sum(in_year_prior & cc_mask)
          nrm <- nb - na_val
          wt_rm_yr <- if (has_weight) sum(vars_data[[weight_var]][in_year_prior & !cc_mask], na.rm = TRUE) else NA_real_
          data.frame(step_name = "complete_case", YEAR = as.integer(y),
                     n_before = nb, n_after = na_val, n_removed = nrm,
                     n_removed_weighted = round(wt_rm_yr),
                     pct_removed = if (nb > 0) round(100 * nrm / nb, 2) else 0,
                     stringsAsFactors = FALSE)
        }))
        per_year_list <- c(per_year_list, list(yr_rows))
      }

      if (verbose) {
        message("  Removed: ", format(n_rm, big.mark = ","),
                " records with missing data (", pct_rm, "%)")
        if (has_weight) {
          message("  Weighted removed: ", format(round(wt_rm), big.mark = ","))
        }
      }

      keep_final <- keep_final & cc_mask
      rm(cc_mask, cc_in_prior)
    }
  }

  # --- Step 2: Custom subset ---
  if (!is.null(custom_filter)) {
    if (verbose) message("\nApplying custom exclusion: ", deparse(custom_filter))

    custom_mask <- eval(rlang::f_rhs(custom_filter), envir = vars_data)
    custom_mask[is.na(custom_mask)] <- FALSE

    # Report relative to population surviving prior steps
    prior_keep <- keep_final
    n_b <- sum(prior_keep)
    n_a <- sum(prior_keep & custom_mask)
    n_rm <- n_b - n_a
    wt_rm <- if (has_weight) sum(vars_data[[weight_var]][prior_keep & !custom_mask], na.rm = TRUE) else NA_real_
    pct_rm <- if (n_b > 0) round(100 * n_rm / n_b, 2) else 0

    custom_step <- data.frame(step_name = "custom_filter", n_before = n_b, n_after = n_a,
                              n_removed = n_rm, n_removed_weighted = round(wt_rm),
                              pct_removed = pct_rm, stringsAsFactors = FALSE)
    steps_list <- c(steps_list, list(custom_step))

    if (has_year) {
      yr_vec <- vars_data[[year_var]]
      years_all <- sort(unique(yr_vec))
      yr_rows <- do.call(rbind, lapply(years_all, function(y) {
        in_year_prior <- prior_keep & yr_vec == y
        nb <- sum(in_year_prior)
        na_val <- sum(in_year_prior & custom_mask)
        nrm <- nb - na_val
        wt_rm_yr <- if (has_weight) sum(vars_data[[weight_var]][in_year_prior & !custom_mask], na.rm = TRUE) else NA_real_
        data.frame(step_name = "custom_filter", YEAR = as.integer(y),
                   n_before = nb, n_after = na_val, n_removed = nrm,
                   n_removed_weighted = round(wt_rm_yr),
                   pct_removed = if (nb > 0) round(100 * nrm / nb, 2) else 0,
                   stringsAsFactors = FALSE)
      }))
      per_year_list <- c(per_year_list, list(yr_rows))
    }

    if (verbose) {
      message("  Removed: ", format(n_rm, big.mark = ","),
              " records (", pct_rm, "%)")
      if (has_weight) {
        message("  Weighted removed: ", format(round(wt_rm), big.mark = ","))
      }
    }

    keep_final <- keep_final & custom_mask
    rm(custom_mask, prior_keep)
  }

  # --- Single subset() call ---
  if (!all(keep_final)) {
    if (verbose) message("\nApplying combined exclusions (single subset call)...")
    survey_obj <- subset(survey_obj, keep_final)
    rm(keep_final); gc(verbose = FALSE)
    if (verbose) message("  Done. Observations remaining: ", format(nrow(survey_obj), big.mark = ","))
  } else {
    rm(keep_final)
    if (verbose) message("\nNo exclusions to apply.")
  }

  # --- Build report ---
  steps_df <- if (length(steps_list) > 0) do.call(rbind, steps_list) else data.frame()
  per_year_df <- if (length(per_year_list) > 0) do.call(rbind, per_year_list) else data.frame()
  rownames(steps_df) <- NULL
  rownames(per_year_df) <- NULL

  n_final <- nrow(survey_obj)
  n_total_removed <- n_original - n_final
  wt_total_removed <- if (has_weight && nrow(steps_df) > 0) {
    sum(steps_df$n_removed_weighted, na.rm = TRUE)
  } else {
    NA_real_
  }
  pct_total_removed <- if (n_original > 0) round(100 * n_total_removed / n_original, 2) else 0

  cumulative_df <- data.frame(
    n_original = n_original,
    n_final = n_final,
    n_total_removed = n_total_removed,
    n_total_removed_weighted = round(wt_total_removed),
    pct_total_removed = pct_total_removed,
    stringsAsFactors = FALSE
  )

  exclusion_report <- list(
    steps = steps_df,
    per_year = per_year_df,
    cumulative = cumulative_df,
    parameters = list(
      complete_case_vars = complete_case_vars,
      custom_filter = if (!is.null(custom_filter)) deparse(custom_filter) else NULL,
      timestamp = Sys.time()
    )
  )

  # Print cumulative summary
  if (verbose) {
    message("\n", paste(rep("-", 60), collapse = ""))
    message("EXCLUSION SUMMARY")
    message(paste(rep("-", 60), collapse = ""))
    message("  Original:  ", format(n_original, big.mark = ","))
    message("  Final:     ", format(n_final, big.mark = ","))
    message("  Removed:   ", format(n_total_removed, big.mark = ","),
            " (", pct_total_removed, "%)")
    if (has_weight) {
      message("  Weighted removed: ", format(round(wt_total_removed), big.mark = ","))
    }
    message(paste(rep("-", 60), collapse = ""))
  }

  # Save report if path given
  if (!is.null(save_report)) {
    report_dir <- dirname(save_report)
    if (!dir.exists(report_dir)) {
      dir.create(report_dir, recursive = TRUE)
    }
    saveRDS(exclusion_report, save_report)
    if (verbose) message("Exclusion report saved to: ", save_report)
  }

  list(survey = survey_obj, exclusion_report = exclusion_report)
}
