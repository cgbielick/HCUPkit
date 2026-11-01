# =============================================================================
# NIS Data Processing Helper Functions
#
# Functions for processing NIS data after import: standardizing column names,
# processing covariates, flagging ICD codes, and orchestrating year processing.
# =============================================================================

#' Check for state-level variables in grouping specification
#' @noRd
.check_state_level_vars <- function(by_vars) {
  state_vars <- c("HOSPST", "HOSPSTCO", "HFIPSSTCO", "hospst", "hospstco", "hfipsstco")
  found <- intersect(tolower(by_vars), tolower(state_vars))
  if (length(found) > 0) {
    stop(
      "State-level analysis is not supported with NIS data. ",
      "The NIS sampling frame does not produce representative state-level estimates. ",
      "Found state variable(s): ", paste(by_vars[tolower(by_vars) %in% tolower(state_vars)], collapse = ", "), ". ",
      "Use HCUP State Inpatient Databases (SID) for state-level analyses.",
      call. = FALSE
    )
  }
  invisible(NULL)
}

#' Check if TOTCHG is present without TOTCOST
#' @noRd
.check_charge_vs_cost <- function(data) {
  if ("TOTCHG" %in% names(data) && !"TOTCOST" %in% names(data)) {
    warning(
      "TOTCHG (total charges) found without TOTCOST (estimated costs). ",
      "Hospital charges are NOT the same as costs. ",
      "Use apply_cost_conversion() to convert charges to costs via HCUP CCR files.",
      call. = FALSE
    )
  }
  invisible(NULL)
}

#' Standardize Column Names Based on Mapping
#'
#' Renames columns according to a mapping to ensure consistency across years.
#'
#' @param df data.frame. Input data
#' @param mapping List. Named list where names are target columns and values are
#'   vectors of possible source column names
#' @return data.frame with standardized column names
#' @keywords internal
standardize_columns <- function(df, mapping) {
  for (std_name in names(mapping)) {
    raw_names <- mapping[[std_name]]
    # Remove the target name from candidates to prevent self-overwrite
    candidate_names <- setdiff(raw_names, std_name)
    present_names <- intersect(candidate_names, names(df))

    # Check if we have a candidate that needs renaming
    if (length(present_names) > 0) {
      # If target already exists but it's not from our candidate, remove it
      if (std_name %in% names(df) && !(std_name %in% present_names)) {
        df[[std_name]] <- NULL
        message("Removed existing ", std_name, " to replace with standardized version")
      }

      # Now rename the first present candidate
      if (!(std_name %in% names(df))) {
        names(df)[names(df) == present_names[1]] <- std_name
        # Message suppressed - already shown in safe_read_parquet's consolidated message
      }
    }
  }
  return(df)
}

#' Process Covariates
#'
#' Processes AGE, SEX, RACE, REGION, URBAN, PAY1, ZIPINC_QRTL, and other
#' covariates with factorization and recoding.
#'
#' @param df data.frame or data.table. Input data
#' @param current_year Integer. Year being processed
#' @return data.table with processed covariates
#' @keywords internal
process_covariates <- function(df, current_year) {
  # Preserve variable labels before converting to data.table
  if (!data.table::is.data.table(df)) {
    var_labels <- lapply(df, function(x) attr(x, "label"))
    data.table::setDT(df)
    # Restore labels
    for (col in names(var_labels)) {
      if (!is.null(var_labels[[col]])) {
        data.table::setattr(df[[col]], "label", var_labels[[col]])
      }
    }
  }

  df[, YEAR_ALL := "all"]
  message("Processing covariates for year ", current_year, ".")

  # AGE Grouping
  df[, AGE_grp := data.table::fifelse(AGE <= 24, 1L,
                          data.table::fifelse(AGE >= 25 & AGE <= 34, 2L,
                                  data.table::fifelse(AGE >= 35 & AGE <= 44, 3L,
                                          data.table::fifelse(AGE >= 45 & AGE <= 54, 4L,
                                                  data.table::fifelse(AGE >= 55 & AGE <= 64, 5L, 6L)))))]
  df[, AGE_grp := factor(AGE_grp, levels = 1:6,
                         labels = c("18-24", "25-34", "35-44", "45-54", "55-64", "65+"))]
  df[, AGE_grp := relevel(AGE_grp, ref = "45-54")]

  # SEX Processing
  if ("SEX" %in% names(df)) {
    df[, SEX := factor(SEX, levels = c(0, 1), labels = c("Male", "Female"))]
    df[, SEX := relevel(SEX, ref = "Male")]
  }

  # RACE Processing
  if ("RACE" %in% names(df)) {
    df[, RACE := factor(RACE,
                        levels = c(1, 2, 3, 4, 5, 6),
                        labels = c("White", "Black", "Hispanic",
                                   "Asian American or Pacific Islander", "Other", "Other"))]
    df[, RACE := relevel(RACE, ref = "White")]
  }

  # REGION & URBAN processing via NIS_STRATUM
  if ("NIS_STRATUM" %in% names(df)) {
    df[, ns := as.character(NIS_STRATUM)]
    df[, is_2011minus := (YEAR <= 2011)]
    df[, is_2012plus := (YEAR >= 2012)]

    # Fix REGION mapping
    df[, REGION_num := data.table::fcase(
      is_2011minus & startsWith(ns, "1"), 1L,
      is_2011minus & startsWith(ns, "2"), 2L,
      is_2011minus & startsWith(ns, "3"), 3L,
      is_2011minus & startsWith(ns, "4"), 4L,
      is_2012plus & startsWith(ns, "1"), 1L,
      is_2012plus & startsWith(ns, "2"), 1L,
      is_2012plus & startsWith(ns, "3"), 2L,
      is_2012plus & startsWith(ns, "4"), 2L,
      is_2012plus & startsWith(ns, "5"), 3L,
      is_2012plus & startsWith(ns, "6"), 3L,
      is_2012plus & startsWith(ns, "7"), 3L,
      is_2012plus & startsWith(ns, "8"), 4L,
      is_2012plus & startsWith(ns, "9"), 4L,
      default = NA_integer_
    )]

    # Create REGION with all 4 levels
    df[, REGION := factor(REGION_num,
                        levels = 1:4,
                        labels = c("Northeast", "Midwest", "South", "West"))]

    # URBAN processing (Conditional on Year)
    df[, URBAN_val := NA_integer_] # Initialize column

    # For years <= 2011, use NIS_STRATUM
    df[is_2011minus == TRUE, URBAN_val := data.table::fcase(
      nchar(ns) == 4 & substring(ns, 3, 3) == "1", 0L, # Rural
      nchar(ns) == 4 & substring(ns, 3, 3) %in% c("2", "3"), 1L, # Urban
      default = NA_integer_
    )]

    # For years >= 2012, use PL_NCHS_final
    if ("PL_NCHS_final" %in% names(df) && any(df$is_2012plus)) {
        df[is_2012plus == TRUE, PL_NCHS_numeric := as.numeric(as.character(PL_NCHS_final))]
        df[is_2012plus == TRUE, URBAN_val := data.table::fcase(
            PL_NCHS_numeric %in% c(1, 2, 3, 4), 1L,  # Urban
            PL_NCHS_numeric %in% c(5, 6), 0L,        # Rural
            default = URBAN_val # Keep existing value if no match
        )]
        df[, PL_NCHS_numeric := NULL]
    }

    df[, URBAN := factor(URBAN_val,
                        levels = c(0, 1),
                        labels = c("Rural", "Urban"))]

    # Add DIVISION for post-2012 data
    df[, DIVISION := data.table::fifelse(YEAR >= 2012,
                            as.integer(substring(ns, 1, 1)),
                            NA_integer_)]

    # Clean up temporary columns
    df[, c("URBAN_val", "ns", "is_2011minus", "is_2012plus", "REGION_num") := NULL]
  }

  # DIED and PAY1 Processing
  if ("DIED" %in% names(df)) df[, DIED := as.numeric(DIED)]
  if ("PAY1" %in% names(df)) {
    df[, PAY1_recoded := data.table::fifelse(PAY1 == 6, 5L, PAY1)]
    df[, PAY1 := factor(PAY1_recoded,
                        levels = c(1, 2, 3, 4, 5),
                        labels = c("Medicare", "Medicaid", "Private Insurance",
                                   "Self-pay", "Other"))]
    df[, PAY1 := relevel(PAY1, ref = "Medicaid")]
    df[, PAY1_recoded := NULL]
  }

  # ZIPINC_QRTL Processing
  if ("ZIPINC_QRTL" %in% names(df)) {
    df[, ZIPINC_QRTL := factor(ZIPINC_QRTL,
                               levels = c(1, 2, 3, 4),
                               labels = c("0-25th Percentile",
                                          "26th-50th Percentile",
                                          "51st to 75th Percentile",
                                          "76th to 100th Percentile"))]
    df[, ZIPINC_QRTL := relevel(ZIPINC_QRTL, ref = "0-25th Percentile")]
  }

  # PL_NCHS_final Processing
  if ("PL_NCHS_final" %in% names(df)) {
    # Create a numeric version if needed, ensuring it handles factors correctly
    df[, PL_NCHS_numeric := as.numeric(as.character(PL_NCHS_final))]

    # Recode to 1 (Urban) and 2 (Rural) if values are 1-6
    df[, PL_NCHS_final := data.table::fcase(
      PL_NCHS_numeric %in% c(1, 2, 3, 4), 1L,  # Urban
      PL_NCHS_numeric %in% c(5, 6), 2L,        # Rural
      default = as.integer(PL_NCHS_numeric)    # Convert to integer for consistency
    )]

    # Remove temporary column
    df[, PL_NCHS_numeric := NULL]
  }

  message("Finished processing covariates for year ", current_year, ".")
  return(df)
}

#' Flag ICD Codes Using Exact Matching
#'
#' Flags records containing specified ICD codes using exact %in% matching.
#'
#' @param df_chunk data.frame or data.table. Chunk of data to flag
#' @param target_cols Character vector. Column names to search (e.g., DX1-DX25)
#' @param codes_list Named list. List of code vectors to flag
#' @param flag_type Character. "binary" (0/1) or "sum" (count matches)
#' @param current_year Integer. Year being processed (for messaging)
#' @return data.frame with flag columns added
#' @keywords internal
flag_codes <- function(df_chunk, target_cols, codes_list, flag_type, current_year = NA) {
  if (!is.list(codes_list)) {
    stop("Error in flag_codes: codes_list must be a list.")
  }
  for (flag in names(codes_list)) {
    codes <- codes_list[[flag]]
    if (!is.character(codes) || length(codes) == 0) {
      stop("Error in flag_codes: Code vector for flag '", flag, "' must be a non-empty character vector.")
    }
  }

  message("Starting flagging for year ", current_year, " with ", length(codes_list), " flag(s).")
  valid_cols <- intersect(target_cols, names(df_chunk))
  if (length(valid_cols) > 0) {
    for (flag in names(codes_list)) {
      code_vector <- codes_list[[flag]]
      if (flag_type == "binary") {
        match_found <- Reduce("|", lapply(valid_cols, function(col) {
          df_chunk[[col]] %in% code_vector
        }))
        df_chunk[[flag]] <- as.integer(match_found)
      } else if (flag_type == "sum") {
        df_chunk[[flag]] <- rowSums(sapply(valid_cols, function(col) {
          as.integer(df_chunk[[col]] %in% code_vector)
        }))
      } else {
        stop("Unknown flag_type: ", flag_type)
      }
    }
  }
  return(df_chunk)
}

#' Flag Elixhauser Comorbidities
#'
#' Flags Elixhauser comorbidities using the same vectorized pattern as flag_codes().
#' No data copying, no row loops.
#'
#' @param df_chunk data.frame. Chunk of data to flag
#' @param target_cols Character vector. Diagnosis column names to search
#' @param icd_lookup data.frame. Pre-loaded lookup with icd_code and comorbidity columns
#' @param elix_groups Character vector or "all". Optional group flags to add
#' @return data.frame with Elixhauser columns added
#' @keywords internal
flag_elixhauser <- function(df_chunk, target_cols, icd_lookup, elix_groups = NULL) {
  valid_cols <- intersect(target_cols, names(df_chunk))
  if (length(valid_cols) == 0) return(df_chunk)

  # Get unique comorbidities from lookup
  all_comorbs <- unique(icd_lookup$comorbidity)

  # Flag each comorbidity using same pattern as flag_codes
  for (comorb in all_comorbs) {
    code_vector <- icd_lookup$icd_code[icd_lookup$comorbidity == comorb]
    match_found <- Reduce("|", lapply(valid_cols, function(col) {
      dx_vec <- trimws(toupper(as.character(df_chunk[[col]])))
      dx_nodot <- gsub(".", "", dx_vec, fixed = TRUE)
      dx_stem <- sub("\\..*", "", dx_vec)
      (dx_nodot %in% code_vector) | (dx_stem %in% code_vector)
    }))
    df_chunk[[comorb]] <- as.integer(match_found)
  }

  # Apply AHRQ severity hierarchy so complicated forms zero out uncomplicated forms
  for (pair in list(c("elix_HTNCX", "elix_HTN"),
                    c("elix_METS",  "elix_TUMOR"),
                    c("elix_DMCX",  "elix_DM"))) {
    severe <- pair[1]
    milder <- pair[2]
    if (severe %in% names(df_chunk) && milder %in% names(df_chunk)) {
      df_chunk[[milder]][df_chunk[[severe]] == 1L] <- 0L
    }
  }

  # elix_total: sum of all comorbidity flags
  comorb_cols <- intersect(all_comorbs, names(df_chunk))
  df_chunk$elix_total <- rowSums(as.data.frame(df_chunk)[, comorb_cols, drop = FALSE], na.rm = TRUE)

  # elix_total_no_aids: sum excluding AIDS
  no_aids_cols <- setdiff(comorb_cols, "elix_AIDS")
  df_chunk$elix_total_no_aids <- rowSums(as.data.frame(df_chunk)[, no_aids_cols, drop = FALSE], na.rm = TRUE)

  # Van Walraven weighted score
  vw_weights <- c(
    elix_AIDS = 0, elix_ALCOHOL = 0, elix_ANEMDEF = -2, elix_ARTH = 0,
    elix_BLDLOSS = -2, elix_CHF = 7, elix_CHRNLUNG = 3, elix_COAG = 3,
    elix_DEPRESS = -3, elix_DM = 0, elix_DMCX = 0, elix_DRUG = -7,
    elix_HTN = 0, elix_HTNCX = 0, elix_HYPOTHY = 0, elix_LIVER = 11,
    elix_LYMPH = 9, elix_LYTES = 5, elix_METS = 12, elix_NEURO = 6,
    elix_OBESE = -4, elix_PARA = 7, elix_PSYCH = 0, elix_PULMCIRC = 4,
    elix_PVD = 2, elix_RENLFAIL = 5, elix_TUMOR = 4, elix_ULCER = 0,
    elix_VALVE = -1, elix_WGHTLOSS = 6
  )
  present_weights <- intersect(names(vw_weights), names(df_chunk))
  if (length(present_weights) > 0) {
    score_matrix <- as.matrix(as.data.frame(df_chunk)[, present_weights, drop = FALSE])
    weight_vec <- vw_weights[present_weights]
    df_chunk$elix_vw_score <- as.vector(score_matrix %*% weight_vec)
  } else {
    df_chunk$elix_vw_score <- 0L
  }

  # Group flags if requested
  if (!is.null(elix_groups)) {
    group_defs <- list(
      substance = c("elix_ALCOHOL", "elix_DRUG"),
      cardiovascular = c("elix_CHF", "elix_HTN", "elix_HTNCX", "elix_VALVE", "elix_PVD"),
      pulmonary = c("elix_CHRNLUNG", "elix_PULMCIRC"),
      metabolic = c("elix_DM", "elix_DMCX", "elix_HYPOTHY", "elix_OBESE", "elix_WGHTLOSS", "elix_LYTES"),
      hepatorenal = c("elix_LIVER", "elix_RENLFAIL"),
      heme_onc = c("elix_LYMPH", "elix_METS", "elix_TUMOR", "elix_COAG", "elix_ANEMDEF", "elix_BLDLOSS"),
      neuropsych = c("elix_NEURO", "elix_PARA", "elix_DEPRESS", "elix_PSYCH")
    )

    if (length(elix_groups) == 1 && elix_groups == "all") {
      elix_groups <- names(group_defs)
    }

    for (grp in elix_groups) {
      if (grp %in% names(group_defs)) {
        grp_cols <- intersect(group_defs[[grp]], names(df_chunk))
        if (length(grp_cols) > 0) {
          grp_name <- paste0("elix_", grp)
          df_chunk[[grp_name]] <- as.integer(rowSums(as.data.frame(df_chunk)[, grp_cols, drop = FALSE], na.rm = TRUE) > 0)
        }
      }
    }
  }

  return(df_chunk)
}

#' Flag CCS Categories and Add to Existing Flag
#'
#' Searches DXCCS columns for exact numeric matches to CCS categories.
#' If flag column already exists (from ICD code search), ORs with existing values.
#' Otherwise creates new flag column.
#'
#' @param df_chunk data.frame or data.table. Chunk of data to flag
#' @param dxccs_cols Character vector. DXCCS column names to search
#' @param flag_name Character. Name of flag column to create/update
#' @param category_vector Numeric vector. CCS category codes to search for
#' @param flag_type Character. "binary" (0/1) or "sum" (count matches)
#' @return data.frame with flag column added/updated
#' @keywords internal
flag_ccs_add_to_existing <- function(df_chunk, dxccs_cols, flag_name,
                                      category_vector, flag_type) {

  valid_cols <- intersect(dxccs_cols, names(df_chunk))

  if (length(valid_cols) == 0) {
    return(df_chunk)
  }

  # Search CCS columns for exact numeric matches
  if (flag_type == "binary") {
    ccs_match <- Reduce("|", lapply(valid_cols, function(col) {
      as.numeric(df_chunk[[col]]) %in% category_vector
    }))
    ccs_value <- as.integer(ccs_match)
  } else if (flag_type == "sum") {
    ccs_value <- rowSums(sapply(valid_cols, function(col) {
      as.integer(as.numeric(df_chunk[[col]]) %in% category_vector)
    }))
  } else {
    stop("Unknown flag_type: ", flag_type)
  }

  # If flag already exists (from ICD search), OR with existing
  if (flag_name %in% names(df_chunk)) {
    if (flag_type == "binary") {
      df_chunk[[flag_name]] <- as.integer(df_chunk[[flag_name]] | ccs_value)
    } else {
      df_chunk[[flag_name]] <- df_chunk[[flag_name]] + ccs_value
    }
  } else {
    df_chunk[[flag_name]] <- ccs_value
  }

  return(df_chunk)
}

#' Process a Single Year
#'
#' Orchestrates all processing for a single year: reading data, processing
#' covariates, parallel flagging of ICD codes, and writing output.
#'
#' @param current_year Integer. Year to process
#' @param parquet_dir Character. Directory containing input parquet files
#' @param output_dir Character. Directory for output files
#' @param import_cols Character vector or NULL. Columns to import
#' @param rename_mapping List. Column renaming mapping
#' @param discwt_data data.frame or NULL. Pre-loaded DISCWT data
#' @param dx_codes_9 List or NULL. ICD-9 diagnosis codes to flag
#' @param dx_codes_10 List or NULL. ICD-10 diagnosis codes to flag
#' @param pr_codes_9 List or NULL. ICD-9 procedure codes to flag
#' @param pr_codes_10 List or NULL. ICD-10 procedure codes to flag
#' @param flag_type Character. "binary" or "sum"
#' @param old_weights Integer. Use old weights (0 or 1)
#' @param weights_dir Character or NULL. Directory for DISCWT files
#' @param num_cores Integer. Number of parallel cores
#' @param dry_run Logical. If TRUE, don't write output
#' @param icd_version Character. "9", "10", or "both"
#' @keywords internal
process_year <- function(current_year, parquet_dir, output_dir, import_cols, rename_mapping,
                         discwt_data, dx_codes_9, dx_codes_10, pr_codes_9, pr_codes_10,
                         ccs_codes_9, aggregate_flags,
                         flag_type, old_weights, weights_dir, num_cores, dry_run, icd_version, n_max = NULL,
                         convert_costs = TRUE, ccr_dir = NULL,
                         elixhauser = FALSE, elix_groups = NULL,
                         compute_pqi = FALSE, pqi_indicators = NULL,
                         pqi_exclusion_overrides = character(0),
                         pqi_include_intermediate_flags = FALSE) {
  overall_start <- Sys.time()
  total_rows <- NA_integer_

  # current_year can be integer or string like "2015Q1Q3" / "2015Q4"
  year_str <- as.character(current_year)
  numeric_year <- as.integer(gsub("Q.*", "", year_str))

  result <- tryCatch({
    full_data <- read_year_data(current_year, parquet_dir, import_cols, rename_mapping,
                                old_weights, weights_dir, discwt_data, n_max)

    # Ensure HOSPID_final is numeric before processing covariates
    if (is.factor(full_data$HOSPID_final) || is.character(full_data$HOSPID_final)) {
      full_data$HOSPID_final <- as.numeric(as.character(full_data$HOSPID_final))
    }

    full_data <- process_covariates(full_data, numeric_year)

    # Detect available diagnosis and procedure columns
    dx9_cols <- names(full_data)[grepl("^DX[0-9]+$", names(full_data))]
    dx10_cols <- names(full_data)[grepl("^I10_DX[0-9]+$", names(full_data))]
    pr9_cols <- names(full_data)[grepl("^PR[0-9]+$", names(full_data))]
    pr10_cols <- names(full_data)[grepl("^I10_PR[0-9]+$", names(full_data))]
    dxccs_cols <- names(full_data)[grepl("^DXCCS[0-9]+$", names(full_data))]

    # Determine ICD version: 2015Q1Q3 and <=2014 are ICD-9, 2015Q4 and >=2016 are ICD-10
    is_icd9_year <- (numeric_year <= 2014) || (year_str == "2015Q1Q3")
    is_icd10_year <- (numeric_year >= 2016) || (year_str == "2015Q4")

    message("  ICD version: ", ifelse(is_icd9_year, "ICD-9", "ICD-10"))

    # Show available columns for this year
    diag_msg <- character()
    if (length(dx9_cols) > 0) diag_msg <- c(diag_msg, paste0("DX# (", length(dx9_cols), ")"))
    if (length(dx10_cols) > 0) diag_msg <- c(diag_msg, paste0("I10_DX# (", length(dx10_cols), ")"))
    if (length(dxccs_cols) > 0) diag_msg <- c(diag_msg, paste0("DXCCS# (", length(dxccs_cols), ")"))
    if (length(pr9_cols) > 0) diag_msg <- c(diag_msg, paste0("PR# (", length(pr9_cols), ")"))
    if (length(pr10_cols) > 0) diag_msg <- c(diag_msg, paste0("I10_PR# (", length(pr10_cols), ")"))

    if (length(diag_msg) > 0) {
      message("  Available columns: ", paste(diag_msg, collapse = ", "))
    }

    total_rows <- nrow(full_data)
    chunk_size <- ceiling(total_rows / num_cores)
    df_chunks <- split(full_data, ceiling(seq_len(total_rows) / chunk_size))
    rm(full_data); gc(verbose = FALSE)

    message("  Flagging ", format(total_rows, big.mark = ","), " rows using ",
            num_cores, " cores...")

    # Pre-load Elixhauser lookup if needed (for parallel workers)
    elix_lookup <- NULL
    if (elixhauser) {
      .load_elix <- function(ver) {
        fn <- paste0("elixhauser_", ver, "_lookup.rds")
        p <- system.file("extdata", fn, package = "HCUPkit")
        if (!file.exists(p) || p == "") {
          p <- file.path("inst/extdata", fn)
          if (!file.exists(p)) p <- file.path("HCUPkit/inst/extdata", fn)
        }
        if (file.exists(p)) readRDS(p) else NULL
      }

      if (is_icd9_year) {
        elix_lookup <- .load_elix("icd9")
        if (!is.null(elix_lookup)) message("  Elixhauser ICD-9 lookup loaded: ", nrow(elix_lookup), " codes")
      } else {
        elix_lookup <- .load_elix("icd10")
        if (!is.null(elix_lookup)) message("  Elixhauser ICD-10 lookup loaded: ", nrow(elix_lookup), " codes")
      }
    }

    # Safety cap: don't exceed available cores
    available_cores <- parallel::detectCores()
    if (!is.na(available_cores) && num_cores > available_cores) {
      warning("num_cores (", num_cores, ") exceeds available cores (", available_cores,
              "). Capping to ", available_cores - 1, ".", call. = FALSE)
      num_cores <- max(1, available_cores - 1)
    }
    if (num_cores > 1) {
      message("  Using ", num_cores, " cores for parallel processing. ",
              "Each worker copies the data chunk into memory.")
    }

    `%dopar%` <- foreach::`%dopar%`

    # A one-core request should be genuinely sequential. Creating a PSOCK
    # cluster for one worker adds overhead and can fail in restricted batch
    # environments even though no parallelism was requested.
    cl <- NULL
    if (num_cores > 1) {
      cl <- parallel::makeCluster(num_cores)
      on.exit(if (!is.null(cl)) parallel::stopCluster(cl), add = TRUE)
      doParallel::registerDoParallel(cl)
    } else {
      foreach::registerDoSEQ()
    }

    flagged_chunks <- foreach::foreach(chunk = df_chunks,
                              .packages = c("data.table", "dplyr"),
                              .export = c("flag_codes", "flag_ccs_add_to_existing",
                                          "flag_elixhauser")) %dopar% {

      if (is_icd9_year) {
        # ICD-9 year: Search DX# and DXCCS# columns
        if (!is.null(dx_codes_9) && length(dx9_cols) > 0) {
          for (flag in names(dx_codes_9)) {
            chunk <- flag_codes(chunk, dx9_cols,
                               setNames(list(dx_codes_9[[flag]]), flag),
                               flag_type, numeric_year)
          }
        }

        if (!is.null(ccs_codes_9) && length(dxccs_cols) > 0) {
          for (flag in names(ccs_codes_9)) {
            chunk <- flag_ccs_add_to_existing(chunk, dxccs_cols, flag,
                                              ccs_codes_9[[flag]], flag_type)
          }
        }

        if (!is.null(pr_codes_9) && length(pr9_cols) > 0) {
          for (flag in names(pr_codes_9)) {
            chunk <- flag_codes(chunk, pr9_cols,
                               setNames(list(pr_codes_9[[flag]]), flag),
                               flag_type, numeric_year)
          }
        }

      } else {
        # ICD-10 year: Search I10_DX# columns
        if (!is.null(dx_codes_10) && length(dx10_cols) > 0) {
          for (flag in names(dx_codes_10)) {
            chunk <- flag_codes(chunk, dx10_cols,
                               setNames(list(dx_codes_10[[flag]]), flag),
                               flag_type, numeric_year)
          }
        }

        if (!is.null(pr_codes_10) && length(pr10_cols) > 0) {
          for (flag in names(pr_codes_10)) {
            chunk <- flag_codes(chunk, pr10_cols,
                               setNames(list(pr_codes_10[[flag]]), flag),
                               flag_type, numeric_year)
          }
        }
      }

      # Create aggregate flags (anyOI, etc.) from individual flags
      if (!is.null(aggregate_flags)) {
        for (agg_name in names(aggregate_flags)) {
          member_flags <- aggregate_flags[[agg_name]]
          existing_members <- intersect(member_flags, names(chunk))
          if (length(existing_members) > 0) {
            if (flag_type == "binary") {
              chunk[[agg_name]] <- as.integer(Reduce("|", lapply(existing_members, function(f) chunk[[f]] == 1)))
            } else {
              chunk[[agg_name]] <- Reduce("+", lapply(existing_members, function(f) chunk[[f]]))
            }
          }
        }
      }

      # Elixhauser comorbidities (if requested)
      if (elixhauser && !is.null(elix_lookup)) {
        if (is_icd9_year && length(dx9_cols) > 0) {
          chunk <- flag_elixhauser(chunk, dx9_cols, elix_lookup, elix_groups)
        } else if (is_icd10_year && length(dx10_cols) > 0) {
          chunk <- flag_elixhauser(chunk, dx10_cols, elix_lookup, elix_groups)
        }
      }

      chunk
    }

    if (!is.null(cl)) {
      parallel::stopCluster(cl)
      cl <- NULL
    }
    rm(df_chunks); gc(verbose = FALSE)

    message("  Combining chunks...")
    processed_data <- dplyr::bind_rows(flagged_chunks)
    rm(flagged_chunks); gc(verbose = FALSE)

    # Show flag summary
    flag_cols <- grep("^(HIV|anyTB|TB|candida|coccidioid|crypto|cyto|histo|isosp|dissem_MAC|PJP|toxo|kaposi|PCNSL|DLBCL|burkitt|cervical|analCA|TIA|CVA|HAND|neuro|CIDP|mono|vacuolar|trans|anyOI|anyHEME|anyNEURO|elix_)", names(processed_data), value = TRUE)
    if (length(flag_cols) > 0) {
      message("  Flag summary:")
      flag_counts <- sapply(flag_cols, function(col) sum(processed_data[[col]], na.rm = TRUE))
      flag_counts <- flag_counts[flag_counts > 0]
      if (length(flag_counts) > 0) {
        for (fname in names(flag_counts)) {
          pct <- round(100 * flag_counts[fname] / nrow(processed_data), 2)
          message("    ", fname, ": ", format(flag_counts[fname], big.mark = ","),
                  " (", pct, "%)")
        }
      } else {
        message("    No flags found")
      }
    }

    # Convert charges to costs if requested
    if (convert_costs && "TOTCHG" %in% names(processed_data)) {
      message("  Converting charges to costs...")
      tryCatch({
        processed_data <- apply_cost_conversion(processed_data, year = numeric_year, ccr_dir = ccr_dir)
      }, error = function(e) {
        warning("Cost conversion failed for year ", year_str, ": ", e$message)
      })
    }

    # AHRQ Prevention Quality Indicator flagging (optional). Triggered by
    # compute_pqi = TRUE or by conditions = "PQI" in the flag_nis() call.
    # Adds tapqNN / tapqNN_eligible / excl_<BLOCK> columns era-awarely. See
    # nis_pqi_flags.R and ?compute_pqi_flags for details.
    if (isTRUE(compute_pqi)) {
      message("  Computing AHRQ Prevention Quality Indicator flags...")
      pqi_t0 <- Sys.time()
      tryCatch({
        compute_pqi_flags(processed_data,
                          indicators = pqi_indicators,
                          pqi_exclusion_overrides = pqi_exclusion_overrides,
                          include_intermediate_flags = pqi_include_intermediate_flags)
        pqi_elapsed <- round(as.numeric(difftime(Sys.time(), pqi_t0, units = "secs")), 1)
        pqi_cols <- grep("^tapq[0-9]+$", names(processed_data), value = TRUE)
        message(sprintf("    PQI flagging: %.1fs, %d indicator flag column(s) added",
                        pqi_elapsed, length(pqi_cols)))
      }, error = function(e) {
        warning("PQI flagging failed for year ", year_str, ": ", e$message)
      })
    }

    # Define output paths -- use year_str so 2015Q1Q3/2015Q4 get separate files
    full_file <- file.path(output_dir, paste0("core_", year_str, "_full.parquet"))
    lean_dir <- file.path(dirname(output_dir), "flagged_lean")
    lean_file <- file.path(lean_dir, paste0("core_", year_str, "_lean.parquet"))

    if (dry_run) {
      message("[DRY RUN] Full data for year ", year_str,
              " would be written to ", full_file)
      message("[DRY RUN] Lean data for year ", year_str,
              " would be written to ", lean_file)
    } else {
      # Create lean directory if it doesn't exist
      if (!dir.exists(lean_dir)) {
        dir.create(lean_dir, recursive = TRUE)
      }

      # Write full file with all columns
      message("  Writing full file...")
      arrow::write_parquet(processed_data, full_file, compression = "snappy")
      full_size_mb <- round(file.info(full_file)$size / 1024^2, 1)
      message("    [ok] Full file: ", basename(full_file), " (", full_size_mb, " MB)")

      # Create lean file by removing diagnosis and procedure columns
      dx_pr_cols <- grep("^(DX|I10_DX|DXCCS|PR|I10_PR)[0-9]+$", names(processed_data), value = TRUE)
      keep_cols <- setdiff(names(processed_data), dx_pr_cols)
      lean_data <- processed_data[, ..keep_cols]

      # Write lean file
      message("  Writing lean file (removing ", length(dx_pr_cols), " DX/PR columns)...")
      arrow::write_parquet(lean_data, lean_file, compression = "snappy")
      lean_size_mb <- round(file.info(lean_file)$size / 1024^2, 1)
      message("    [ok] Lean file: ", basename(lean_file), " (", lean_size_mb, " MB)")
    }

    list(
      year = year_str,
      rows = total_rows,
      status = "ok"
    )
  }, error = function(e) {
    # Check if this is a validation error that should stop processing
    validation_patterns <- c(
      "not found",
      "missing required",
      "directory not found",
      "must be provided"
    )

    is_validation_error <- any(sapply(validation_patterns, function(pattern) {
      grepl(pattern, e$message, ignore.case = TRUE)
    }))

    if (is_validation_error) {
      # Re-throw validation errors
      stop(e$message, call. = FALSE)
    } else {
      # Preserve multi-year processing, but return an explicit failure object so
      # callers cannot mistake a swallowed exception for success.
      message("Error processing year ", year_str, ": ", e$message)
      list(
        year = year_str,
        rows = total_rows,
        status = "error",
        error = conditionMessage(e)
      )
    }
  })

  elapsed <- Sys.time() - overall_start
  message("Year ", year_str, " elapsed time: ", round(as.numeric(elapsed, units = "secs"), 2), " seconds")
  invisible(result)
}
