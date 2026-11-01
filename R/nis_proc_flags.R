#' Flag ICD Codes in NIS Core Data
#'
#' Process National Inpatient Sample (NIS) Parquet files, apply condition flags
#' based on ICD-9/ICD-10 codes, and write processed files. This is the main
#' entry point for NIS data processing.
#'
#' @section 2011-2012 Boundary:
#' The 2012 NIS redesign changed from hospital-level to discharge-level sampling.
#' If your analysis spans 2011-2012, you MUST provide trend weights (weights_dir)
#' to ensure comparability, OR explicitly override with \code{old_weights = 1}
#' (not recommended for trend analysis). See \code{\link{nis_2012_redesign}}.
#'
#' @param parquet_dir Character. Directory containing NIS Core parquet files.
#' @param output_dir Character. Directory for output files.
#' @param years Integer vector. Years to process (e.g., 2011:2022).
#' @param conditions Character vector. Condition names from the built-in library.
#'   Use \code{\link{list_conditions}()} to see available conditions.
#'   Groups like "opp_infections" expand to individual conditions.
#' @param use_ccs Logical. Enable CCS functionality for ICD-9 years (default TRUE).
#' @param ccs_codes Named list. CCS category codes for flagging (resolved to ICD-9 via \code{ccs_to_icd9()}).
#' @param ccs_codes_9 Named list. CCS category codes for ICD-9 flagging.
#' @param ccsr_codes Named list. CCSR category codes for ICD-10 flagging (resolved to ICD-10 codes).
#' @param aggregate_flags Named list. Define aggregate flags from constituent flags.
#' @param dx_codes_9 Named list. Manual ICD-9 diagnosis codes.
#' @param dx_codes_10 Named list. Manual ICD-10 diagnosis codes.
#' @param exclude_icd9 Named list. ICD-9 codes to exclude after CCS resolution (per flag).
#' @param exclude_icd10 Named list. ICD-10 codes to exclude after CCSR resolution (per flag).
#' @param pr_codes_9 Named list. Manual ICD-9 procedure codes.
#' @param pr_codes_10 Named list. Manual ICD-10 procedure codes.
#' @param flag_type Character. "binary" (0/1) or "sum" (counts).
#' @param old_weights Integer. Set to 1 to use original weights for years <= 2011.
#' @param weights_dir Character. Directory containing trend weight ASC files.
#' @param discwt_data Optional. Pre-loaded tibble for DISCWT merging.
#' @param dry_run Logical. If TRUE, do not write output files.
#' @param num_cores Integer. Number of cores for parallel processing.
#' @param icd_version Character. "9", "10", or "both".
#' @param import_cols Character vector. Columns to import (NULL = auto-detect).
#' @param max_dx Integer or "min". Max DX columns to import.
#' @param max_dx10 Integer or "min". Max I10_DX columns to import.
#' @param max_dxccs Integer or "min". Max DXCCS columns to import.
#' @param max_pr Integer or "min". Max PR columns to import.
#' @param max_pr10 Integer or "min". Max I10_PR columns to import.
#' @param n_max Integer. Optional row limit for testing.
#' @param rename_mapping Named list. Column renaming rules.
#' @param convert_costs Logical. Convert charges to costs using CCR.
#' @param ccr_dir Character. Directory with CCR files.
#' @param elixhauser Logical. Calculate Elixhauser comorbidity flags (default FALSE).
#' @param skip_code_validation Logical. If TRUE, skip ICD code validation against
#'   reference mappings (default FALSE). Set to TRUE only if you are confident
#'   your codes are correct.
#' @param elix_groups Character vector. Optional Elixhauser group flags to add.
#'   Options: "substance", "cardiovascular", "pulmonary", "metabolic",
#'   "hepatorenal", "heme_onc", "neuropsych", or "all" for all groups.
#' @param compute_pqi Logical. Compute AHRQ Prevention Quality Indicator (PQI)
#'   flags (default FALSE).
#' @param pqi_indicators Integer vector of PQI numbers to compute, or NULL for
#'   all supported indicators (default NULL).
#' @param pqi_exclusion_overrides Character vector of PQI exclusion rules to
#'   override (default \code{character(0)}, meaning no overrides).
#' @param pqi_include_intermediate_flags Logical. Retain intermediate PQI
#'   numerator and exclusion flags in the output (default FALSE).
#'
#' @return Invisible list of per-year processing results.
#'
#' @examples
#' \dontrun{
#' # Simple: Use condition library
#' flag_nis(
#'   parquet_dir = "data/nis/parquet",
#'   output_dir = "output/flagged",
#'   years = 2015:2022,
#'   conditions = c("HIV", "opp_infections")
#' )
#'
#' # Advanced: Custom codes
#' flag_nis(
#'   parquet_dir = "data/nis/parquet",
#'   output_dir = "output/flagged",
#'   years = 2015:2022,
#'   dx_codes_9 = list(myCondition = c("123", "456")),
#'   dx_codes_10 = list(myCondition = c("A12", "B34"))
#' )
#' }
#'
#' @seealso \code{\link{process_parquet_to_survey}} for creating survey objects,
#'   \code{\link{list_conditions}} for available conditions,
#'   \code{\link{nis_2012_redesign}} for trend weight information.
#'
#' @importFrom data.table := .SD .N setDT
#' @export
flag_nis <- function(parquet_dir,
                     output_dir,
                     years,
                     # --- Condition Library Parameters ---
                     conditions = NULL,            # Character vector of condition names from icd_code_library
                     # --- CCS Parameters ---
                     use_ccs = TRUE,               # Enable/disable CCS functionality for ICD-9
                     ccs_codes = NULL,             # Named list of CCS category codes
                     # --- CCS Classification Parameters ---
                     ccs_codes_9 = NULL,           # Named list of CCS codes for ICD-9 (direct DXCCS search)
                     ccsr_codes = NULL,            # Named list of CCSR codes for ICD-10 (resolved via internal lookup)
                     # --- Aggregate Flags ---
                     aggregate_flags = NULL,       # Named list: flag_name -> vector of constituent flags
                     # --- Manual ICD Code Parameters ---
                     dx_codes_9 = NULL,
                     dx_codes_10 = NULL,
                     exclude_icd9 = NULL,          # Named list: codes to exclude after CCS resolution
                     exclude_icd10 = NULL,         # Named list: codes to exclude after CCSR resolution
                     pr_codes_9 = NULL,
                     pr_codes_10 = NULL,
                     flag_type = "binary",         # "binary" (0/1) or "sum" (counts)
                     old_weights = 0,              # Set to 1 to use old weights even for years <= 2011
                     weights_dir = NULL,           # Directory for DISCWT ASC files
                     discwt_data = NULL,           # Optional pre-loaded tibble for DISCWT merging
                     dry_run = FALSE,              # If TRUE, do not write output files
                     num_cores = 1,
                     icd_version = "both",         # "9", "10", or "both"
                     import_cols = NULL,           # Columns to import (NULL = auto-detect)
                     max_dx = NULL,               # Max DX columns (NULL = all, "min" = minimum across years)
                     max_dx10 = NULL,             # Max I10_DX columns
                     max_dxccs = NULL,            # Max DXCCS columns
                     max_pr = NULL,               # Max PR columns
                     max_pr10 = NULL,             # Max I10_PR columns
                     n_max = NULL,                # Optional row limit for reading parquet files (mainly for testing)
                     rename_mapping = list(
                       HOSPID_final = c("HOSP_NIS", "HOSPID"),
                       KEY_final = c("KEY_NIS", "KEY"),
                       PL_NCHS_final = c("PL_NCHS", "PL_NCHS2006", "PL_NCHS_final")
                     ),
                     convert_costs = TRUE,        # Auto-convert charges to costs using CCR
                     ccr_dir = NULL,              # Directory with CCR files (default: inst/extdata/CCR)
                     elixhauser = FALSE,          # Calculate Elixhauser comorbidities
                     elix_groups = NULL,          # Optional group flags ("all" or vector of names)
                     skip_code_validation = FALSE,  # Skip ICD code validation (for advanced users)
                     # --- AHRQ Prevention Quality Indicator (PQI) flagging ---
                     compute_pqi = FALSE,         # Apply AHRQ PQI flagging (era-aware, per-indicator)
                     pqi_indicators = NULL,       # Integer vector of PQIs to flag (default: all 10)
                     pqi_exclusion_overrides = character(0),  # AHRQ format-block names whose exclusion is suppressed (e.g., c("IMMUNID") for PWH cohort per PQI-005)
                     pqi_include_intermediate_flags = FALSE   # Retain *_detected audit columns
) {

  # Honor conditions = "PQI" as a sugar for compute_pqi = TRUE. Strip "PQI"
  # from the conditions vector so it does not flow into the icd_code_library
  # path (which expects per-condition code lists).
  if (!is.null(conditions) && "PQI" %in% conditions) {
    compute_pqi <- TRUE
    conditions <- setdiff(conditions, "PQI")
    if (length(conditions) == 0) conditions <- NULL
  }

  # Set default CCR directory if not provided
  if (is.null(ccr_dir)) {
    ccr_dir <- system.file("extdata", "CCR", package = "HCUPkit")
    if (ccr_dir == "") {
      # Fallback for development: look in inst/extdata/CCR
      pkg_root <- system.file(package = "HCUPkit")
      if (pkg_root == "") {
        # Package not installed, try relative path from current directory
        ccr_dir <- "HCUPkit/inst/extdata/CCR"
      } else {
        ccr_dir <- file.path(dirname(pkg_root), "inst/extdata/CCR")
      }
    }
  }

  # Verify CCR directory exists if convert_costs is enabled
  if (convert_costs && !dir.exists(ccr_dir)) {
    warning("CCR directory not found at: ", ccr_dir,
            "\nCost conversion will be skipped. Set convert_costs = FALSE to suppress this warning.")
    convert_costs <- FALSE
  }

  # ---------------------------------------------------------------------------
  # Process conditions parameter if provided
  # ---------------------------------------------------------------------------
  if (!is.null(conditions)) {
    message("\n", paste(rep("=", 70), collapse = ""))
    message("Building code lists from condition library...")
    message(paste(rep("=", 70), collapse = ""))

    # Expand groups and track aggregate flag mappings
    expanded_conditions <- character()
    agg_flags_from_conditions <- list()

    for (cond in conditions) {
      if (!cond %in% names(icd_code_library)) {
        stop("Invalid condition name: ", cond,
             "\n\nAvailable conditions: ", paste(names(icd_code_library), collapse = ", "),
             "\n\nUse list_conditions() to see all available conditions.")
      }

      lib_entry <- icd_code_library[[cond]]

      # Check if this is a group
      if (!is.null(lib_entry$group)) {
        group_members <- lib_entry$group
        message("Expanding group '", cond, "' to: ", paste(group_members, collapse = ", "))
        expanded_conditions <- c(expanded_conditions, group_members)

        # Map to aggregate flag name
        aggregate_flag_name <- switch(cond,
          "opp_infections" = "anyOI",
          "opp_heme" = "anyHEME",
          "opp_neuro" = "anyNEURO",
          paste0("any_", cond)  # default
        )
        agg_flags_from_conditions[[aggregate_flag_name]] <- group_members
      } else {
        expanded_conditions <- c(expanded_conditions, cond)
      }
    }

    expanded_conditions <- unique(expanded_conditions)

    message("Building code lists for ", length(expanded_conditions), " condition(s)...")
    if (length(agg_flags_from_conditions) > 0) {
      message("Will create ", length(agg_flags_from_conditions), " aggregate flag(s): ",
              paste(names(agg_flags_from_conditions), collapse = ", "))
    }

    # Build code lists from library
    dx_codes_9_from_lib <- list()
    dx_codes_10_from_lib <- list()
    ccs_codes_9_from_lib <- list()
    ccsr_codes_10_from_lib <- list()

    for (cond in expanded_conditions) {
      lib_entry <- icd_code_library[[cond]]

      if (length(lib_entry$icd9) > 0) {
        dx_codes_9_from_lib[[cond]] <- lib_entry$icd9
      }
      if (length(lib_entry$icd10) > 0) {
        dx_codes_10_from_lib[[cond]] <- lib_entry$icd10
      }
      if (!is.null(lib_entry$ccs)) {
        ccs_codes_9_from_lib[[cond]] <- lib_entry$ccs
      }
      if (!is.null(lib_entry$ccsr)) {
        ccsr_codes_10_from_lib[[cond]] <- lib_entry$ccsr
      }

      info_parts <- c()
      if (length(lib_entry$icd9) > 0) {
        info_parts <- c(info_parts, paste0(length(lib_entry$icd9), " ICD-9"))
      }
      if (length(lib_entry$icd10) > 0) {
        info_parts <- c(info_parts, paste0(length(lib_entry$icd10), " ICD-10"))
      }
      if (!is.null(lib_entry$ccs)) {
        info_parts <- c(info_parts,
                        paste0("CCS(", paste(lib_entry$ccs, collapse = ","), ")"))
      }
      if (!is.null(lib_entry$ccsr)) {
        info_parts <- c(info_parts,
                        paste0("CCSR(", paste(lib_entry$ccsr, collapse = ","), ")"))
      }

      message("  - ", cond, ": ", paste(info_parts, collapse = " + "))
    }

    # Merge with any user-provided codes
    dx_codes_9 <- c(dx_codes_9, dx_codes_9_from_lib)
    dx_codes_10 <- c(dx_codes_10, dx_codes_10_from_lib)
    ccs_codes_9 <- c(ccs_codes_9, ccs_codes_9_from_lib)
    ccsr_codes <- c(ccsr_codes, ccsr_codes_10_from_lib)
    aggregate_flags <- c(aggregate_flags, agg_flags_from_conditions)

    message(paste(rep("=", 70), collapse = ""), "\n")
  }

  # Validate parquet directory exists
  if (!dir.exists(parquet_dir)) {
    stop(
      "Parquet directory not found: ", parquet_dir,
      "\n\nExpected structure:",
      "\n  parquet_dir/NIS_YYYY_Core.parquet",
      "\n  (e.g., NIS_2022_Core.parquet)",
      "\n\nEnsure parquet_dir points to the folder containing your converted NIS files."
    )
  }

  # Validate icd_version argument
  if(!icd_version %in% c("9", "10", "both")) {
    stop("Error: icd_version must be '9', '10', or 'both'.")
  }

  # ---------------------------------------------------------------------------
  # Resolve CCS/CCSR codes to ICD codes (if enabled)
  # ---------------------------------------------------------------------------
  if (use_ccs && (icd_version %in% c("9", "both"))) {
    if (!is.null(ccs_codes)) {
      message("Resolving CCS codes to ICD-9 for flagging...")
      resolved <- resolve_ccs_codes(
        ccs_codes = ccs_codes,
        exclude_icd9 = exclude_icd9
      )
      if (is.null(dx_codes_9)) dx_codes_9 <- list()
      for (fn in names(resolved$dx_codes_9)) {
        if (fn %in% names(dx_codes_9)) {
          dx_codes_9[[fn]] <- unique(c(dx_codes_9[[fn]], resolved$dx_codes_9[[fn]]))
        } else {
          dx_codes_9[[fn]] <- resolved$dx_codes_9[[fn]]
        }
      }
    }
  } else if (use_ccs == FALSE && !is.null(ccs_codes)) {
    warning("use_ccs = FALSE but CCS codes were provided. They will be ignored. ",
            "Set use_ccs = TRUE to enable CCS functionality.")
  }

  # Validate dx_codes_9 and dx_codes_10 inputs
  if (!is.null(dx_codes_9)) {
    if (!is.list(dx_codes_9)) {
      stop("Error: dx_codes_9 must be a list of character vectors (e.g., list(HIV = c(...), PJP = c(...))).")
    }
    for (flag in names(dx_codes_9)) {
      if (!is.character(dx_codes_9[[flag]])) {
        stop("Error: Element '", flag, "' in dx_codes_9 is not a character vector.")
      }
      if (length(dx_codes_9[[flag]]) == 0) {
        stop("Error: Element '", flag, "' in dx_codes_9 is empty.")
      }
    }
  }

  if (!is.null(dx_codes_10)) {
    if (!is.list(dx_codes_10)) {
      stop("Error: dx_codes_10 must be a list of character vectors (e.g., list(HIV = c(...), PJP = c(...))).")
    }
    for (flag in names(dx_codes_10)) {
      if (!is.character(dx_codes_10[[flag]])) {
        stop("Error: Element '", flag, "' in dx_codes_10 is not a character vector.")
      }
      if (length(dx_codes_10[[flag]]) == 0) {
        stop("Error: Element '", flag, "' in dx_codes_10 is empty.")
      }
    }
  }

  # Validate ccs_codes_9 input
  if (!is.null(ccs_codes_9)) {
    if (!is.list(ccs_codes_9)) {
      stop("Error: ccs_codes_9 must be a named list (e.g., list(HIV = c(5), SEPSIS = c(2))).")
    }
    for (flag in names(ccs_codes_9)) {
      if (!is.numeric(ccs_codes_9[[flag]])) {
        stop("Error: CCS codes for flag '", flag, "' must be numeric.")
      }
      if (length(ccs_codes_9[[flag]]) == 0) {
        stop("Error: CCS codes for flag '", flag, "' is empty.")
      }
    }
  }

  # Validate ccsr_codes input
  if (!is.null(ccsr_codes)) {
    if (!is.list(ccsr_codes)) {
      stop("Error: ccsr_codes must be a named list (e.g., list(HIV = 'INF006')).")
    }
    for (flag in names(ccsr_codes)) {
      if (!is.character(ccsr_codes[[flag]])) {
        stop("Error: CCSR codes for flag '", flag, "' must be character.")
      }
      if (length(ccsr_codes[[flag]]) == 0) {
        stop("Error: CCSR codes for flag '", flag, "' is empty.")
      }
    }
  }

  # ---------------------------------------------------------------------------
  # Smart column detection: Build column list
  # ---------------------------------------------------------------------------
  message("Building column list for import...")
  import_cols <- build_smart_columns(
    years = years,
    covariate_cols = import_cols,
    max_dx = max_dx,
    max_dx10 = max_dx10,
    max_dxccs = max_dxccs,
    max_pr = max_pr,
    max_pr10 = max_pr10
  )
  message("  Total columns to import: ", length(import_cols))

  # Inform user about CCS category usage for ICD-9
  if (!is.null(ccs_codes_9)) {
    message("CCS codes will be searched in DXCCS# columns for ICD-9 years:")
    for (flag_name in names(ccs_codes_9)) {
      message("  - ", flag_name, ": CCS ",
              ifelse(length(ccs_codes_9[[flag_name]]) == 1, "code ", "codes "),
              paste(ccs_codes_9[[flag_name]], collapse = ", "))
    }
  }

  # Pre-process CCSR codes for ICD-10: Resolve to ICD-10 and merge into dx_codes_10
  if (!is.null(ccsr_codes)) {
    message("Resolving CCSR codes to ICD-10 for flagging...")
    resolved_10 <- resolve_ccs_codes(
      ccsr_codes = ccsr_codes,
      exclude_icd10 = exclude_icd10
    )
    if (is.null(dx_codes_10)) dx_codes_10 <- list()
    for (fn in names(resolved_10$dx_codes_10)) {
      if (fn %in% names(dx_codes_10)) {
        dx_codes_10[[fn]] <- unique(c(dx_codes_10[[fn]], resolved_10$dx_codes_10[[fn]]))
      } else {
        dx_codes_10[[fn]] <- resolved_10$dx_codes_10[[fn]]
      }
    }
  }

  # ---------------------------------------------------------------------------
  # ICD Code Validation
  # ---------------------------------------------------------------------------
  if (!skip_code_validation) {
    all_user_codes <- list()
    if (!is.null(dx_codes_9)) {
      for (nm in names(dx_codes_9)) {
        all_user_codes <- c(all_user_codes, list(data.frame(
          flag = nm, code = dx_codes_9[[nm]], version = "icd9",
          stringsAsFactors = FALSE
        )))
      }
    }
    if (!is.null(dx_codes_10)) {
      for (nm in names(dx_codes_10)) {
        all_user_codes <- c(all_user_codes, list(data.frame(
          flag = nm, code = dx_codes_10[[nm]], version = "icd10",
          stringsAsFactors = FALSE
        )))
      }
    }
    if (!is.null(pr_codes_9)) {
      for (nm in names(pr_codes_9)) {
        all_user_codes <- c(all_user_codes, list(data.frame(
          flag = nm, code = pr_codes_9[[nm]], version = "icd9",
          stringsAsFactors = FALSE
        )))
      }
    }
    if (!is.null(pr_codes_10)) {
      for (nm in names(pr_codes_10)) {
        all_user_codes <- c(all_user_codes, list(data.frame(
          flag = nm, code = pr_codes_10[[nm]], version = "icd10",
          stringsAsFactors = FALSE
        )))
      }
    }

    if (length(all_user_codes) > 0) {
      all_codes_df <- do.call(rbind, all_user_codes)
      invalid_reports <- list()

      for (ver in unique(all_codes_df$version)) {
        ver_codes <- unique(all_codes_df$code[all_codes_df$version == ver])
        report <- tryCatch(
          validate_icd_codes(ver_codes, version = ver),
          error = function(e) NULL
        )
        if (!is.null(report)) {
          bad <- report[!report$valid, , drop = FALSE]
          if (nrow(bad) > 0) {
            bad$icd_version <- ver
            # Add flag context
            bad$used_in_flags <- vapply(bad$submitted_code, function(cd) {
              flags <- all_codes_df$flag[all_codes_df$code == cd & all_codes_df$version == ver]
              paste(unique(flags), collapse = ", ")
            }, character(1))
            invalid_reports <- c(invalid_reports, list(bad))
          }
        }
      }

      if (length(invalid_reports) > 0) {
        all_invalid <- do.call(rbind, invalid_reports)
        msg_lines <- c(
          paste0("\n", paste(rep("=", 70), collapse = "")),
          paste0("ICD CODE VALIDATION: ", nrow(all_invalid), " code(s) not found in reference mappings"),
          paste(rep("=", 70), collapse = ""),
          ""
        )
        for (i in seq_len(nrow(all_invalid))) {
          row <- all_invalid[i, ]
          msg_lines <- c(msg_lines, sprintf(
            "  [%s] '%s' (flag: %s) -- %s",
            toupper(row$icd_version), row$submitted_code,
            row$used_in_flags,
            if (!is.na(row$suggestion)) row$suggestion else "Not found"
          ))
        }
        msg_lines <- c(msg_lines, "",
          "Set skip_code_validation = TRUE to proceed with unvalidated codes.",
          paste(rep("=", 70), collapse = "")
        )
        stop(paste(msg_lines, collapse = "\n"), call. = FALSE)
      }
    }
  }

  # Create output directory if needed
  if (!dir.exists(output_dir)) {
    message("Creating output directory: ", output_dir)
    dir.create(output_dir, recursive = TRUE)
  }

  # ---------------------------------------------------------------------------
  # Validate trend weights for 2011-2012 boundary crossing
  # ---------------------------------------------------------------------------
  crossing_boundary <- any(years <= 2011) & any(years >= 2012)

  if (crossing_boundary) {
    if (old_weights == 0) {
      # Trend weights required for comparability across the redesign
      if (is.null(weights_dir)) {
        stop(
          "Error: Crossing 2011-2012 boundary requires trend weights for comparability.\n",
          "\nYour analysis spans years: ", min(years), "-", max(years),
          "\n\nThe 2012 NIS redesign changed from hospital-level to discharge-level sampling,",
          "\nmaking weights incomparable across this boundary. HCUP provides updated trend",
          "\nweights (1993-2011) that allow valid comparisons with post-2012 data.",
          "\n\nTo proceed, either:",
          "\n  1. Provide weights_dir with trend weight files (recommended)",
          "\n  2. Set old_weights = 1 to use original weights (NOT recommended for trend analysis)",
          "\n\nSee HCUP documentation on the 2012 redesign for details."
        )
      }
      # Verify weights_dir exists if provided
      if (!dir.exists(weights_dir)) {
        stop(
          "Error: weights_dir does not exist: ", weights_dir,
          "\n\nExpected directory structure:",
          "\n  weights_dir/NIS_YYYY_HOSPITAL_TrendWt.ASC",
          "\n  (for years 1993-2011)"
        )
      }
      message("Crossing 2011-2012 boundary: Will apply trend weights to years <= 2011 for comparability.")
    } else {
      # old_weights = 1: Allow but warn
      warning(
        "WARNING: Crossing 2011-2012 boundary with old_weights = 1\n",
        "\nYou are analyzing years ", min(years), "-", max(years), " using original DISCWT weights.",
        "\n\nThe 2012 NIS redesign changed from hospital-level to discharge-level sampling.",
        "\nUsing original weights for pre-2012 data makes estimates INCOMPARABLE with post-2012 data.",
        "\n\nThis is NOT RECOMMENDED for trend analysis across the 2011-2012 boundary.",
        "\nConsider setting old_weights = 0 and providing weights_dir with trend weights.",
        immediate. = TRUE
      )
    }
  }

  # ---------------------------------------------------------------------------
  # Main Loop: Process Each Year
  # ---------------------------------------------------------------------------
  message("\n", paste(rep("=", 70), collapse = ""))
  message("Processing ", length(years), " year(s): ", paste(years, collapse = ", "))
  message(paste(rep("=", 70), collapse = ""))

  overall_start_time <- Sys.time()
  year_results <- list()

  # Expand 2015 into separate Q1Q3 (ICD-9) and Q4 (ICD-10) processing steps
  process_years <- character()
  for (yr in years) {
    if (yr == 2015) {
      process_years <- c(process_years, "2015Q1Q3", "2015Q4")
    } else {
      process_years <- c(process_years, as.character(yr))
    }
  }

  for (i in seq_along(process_years)) {
    yr <- process_years[i]
    message("\n[", i, "/", length(process_years), "] Starting year ", yr, "...")

    year_start <- Sys.time()
    year_result <- process_year(
      yr, parquet_dir, output_dir, import_cols, rename_mapping, discwt_data,
      dx_codes_9, dx_codes_10, pr_codes_9, pr_codes_10,
      ccs_codes_9, aggregate_flags,
      flag_type, old_weights, weights_dir, num_cores, dry_run, icd_version, n_max,
      convert_costs, ccr_dir, elixhauser, elix_groups,
      compute_pqi = compute_pqi, pqi_indicators = pqi_indicators,
      pqi_exclusion_overrides = pqi_exclusion_overrides,
      pqi_include_intermediate_flags = pqi_include_intermediate_flags
    )
    year_results[[as.character(yr)]] <- year_result
    year_elapsed <- difftime(Sys.time(), year_start, units = "secs")

    gc(verbose = FALSE)
    if (is.list(year_result) && identical(year_result$status, "ok")) {
      message("[ok] Year ", yr, " complete in ", round(year_elapsed, 1), " seconds")
    } else {
      message("[failed] Year ", yr, " ended with an error after ",
              round(year_elapsed, 1), " seconds")
    }

    # Show progress
    remaining_years <- length(process_years) - i
    if (remaining_years > 0) {
      avg_time <- as.numeric(difftime(Sys.time(), overall_start_time, units = "secs")) / i
      est_remaining <- avg_time * remaining_years
      message("  Estimated time remaining: ", round(est_remaining / 60, 1), " minutes")
    }
  }

  total_elapsed <- difftime(Sys.time(), overall_start_time, units = "mins")

  message("\n", paste(rep("=", 70), collapse = ""))
  failed_years <- names(year_results)[vapply(
    year_results,
    function(x) !is.list(x) || !identical(x$status, "ok"),
    logical(1)
  )]
  if (length(failed_years)) {
    message("Processing complete with failed year(s): ",
            paste(failed_years, collapse = ", "))
    warning(
      "flag_nis completed with ", length(failed_years),
      " failed year(s); inspect the returned status list: ",
      paste(failed_years, collapse = ", "),
      call. = FALSE
    )
  } else {
    message("All processing complete!")
  }
  message("Total time: ", round(total_elapsed, 2), " minutes")
  message(paste(rep("=", 70), collapse = ""))

  invisible(year_results)
}
