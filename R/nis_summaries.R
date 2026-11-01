#' Calculate Survey-Weighted Summaries for Conditions
#'
#' Calculates weighted totals, standard errors, and unweighted counts for
#' specified conditions using srvyr's native survey methods. Processes
#' conditions sequentially to avoid memory issues with large survey objects.
#'
#' @param survey_obj A srvyr tbl_svy survey design object.
#' @param conditions Character vector of condition variable names to summarize.
#' @param by_vars Character vector of stratification variables (e.g., "YEAR", "REGION").
#' @param death_var Character. Name of death indicator variable (default "DIED").
#'   Set to NULL to skip mortality calculations.
#' @param include_unweighted Logical. Include unweighted counts (default TRUE).
#' @param check_dua Logical. Check for HCUP DUA cell suppression violations (default TRUE).
#' @param suppress_small_cells Logical. If TRUE, replace values in cells with n <= 10
#'   with NA and add suppression flag (default FALSE - just warns).
#' @param min_cell_size Integer. Minimum cell size for DUA compliance (default 10).
#' @param verbose Logical. Print progress messages (default TRUE).
#'
#' @return A data.table with columns:
#' \describe{
#'   \item{by_vars}{Stratification variables (YEAR, REGION, etc.)}
#'   \item{condition}{Condition name}
#'   \item{n_unweighted}{Unweighted count (if include_unweighted = TRUE)}
#'   \item{n_condition}{Weighted total with condition}
#'   \item{n_condition_se}{Standard error of weighted total}
#'   \item{n_deaths}{Weighted deaths with condition (if death_var specified)}
#'   \item{n_deaths_se}{Standard error of weighted deaths}
#'   \item{dua_flag}{TRUE if cell requires suppression (if check_dua = TRUE)}
#' }
#'
#' @details
#' ## HCUP Data Use Agreement Compliance
#'
#' The HCUP DUA requires that cell sizes <= 10 not be published. This function:
#' - Checks unweighted counts against min_cell_size
#' - Issues warnings for cells requiring suppression
#' - Optionally suppresses values automatically (suppress_small_cells = TRUE)
#' - Flags cells with dua_flag column for downstream handling
#'
#' Back-calculation prevention is the user's responsibility when publishing.
#' If one cell in a category is suppressed, complementary cells may also need
#' suppression to prevent deriving the suppressed value.
#'
#' ## Why No Parallelization
#'
#' This function processes conditions sequentially. Parallel approaches like
#' foreach %dopar% copy the entire survey object to each worker, causing
#' memory explosion. The survey package's multicore option uses forking which
#' is incompatible with srvyr's tbl_svy objects. Sequential processing is
#' the safe, reliable approach for large HCUP datasets.
#'
#' @examples
#' \dontrun{
#' # Basic usage
#' summaries <- calculate_survey_summaries(
#'   survey_obj = hiv_survey,
#'   conditions = c("PJP", "cryptococcosis", "anyOI"),
#'   by_vars = "YEAR"
#' )
#'
#' # Regional stratification with DUA suppression
#' regional <- calculate_survey_summaries(
#'   survey_obj = hiv_survey,
#'   conditions = c("PJP", "toxoplasmosis"),
#'   by_vars = c("YEAR", "REGION"),
#'   suppress_small_cells = TRUE
#' )
#'
#' # Quarterly summaries without mortality
#' quarterly <- calculate_survey_summaries(
#'   survey_obj = hiv_survey,
#'   conditions = "anyOI",
#'   by_vars = c("YEAR", "DQTR"),
#'   death_var = NULL
#' )
#' }
#'
#' @importFrom srvyr survey_total unweighted
#' @importFrom dplyr group_by summarise across all_of mutate if_else sym
#' @importFrom data.table as.data.table rbindlist
#' @export
calculate_survey_summaries <- function(survey_obj,
                                        conditions,
                                        by_vars = "YEAR",
                                        death_var = "DIED",
                                        include_unweighted = TRUE,
                                        check_dua = TRUE,
                                        suppress_small_cells = FALSE,
                                        min_cell_size = 10,
                                        verbose = TRUE) {

  # Validate inputs
  .check_state_level_vars(by_vars)

  if (!inherits(survey_obj, "tbl_svy")) {
    stop("survey_obj must be an srvyr tbl_svy object. Use as_survey_design() to convert.")
  }

  # Check for charges without cost conversion
  .check_charge_vs_cost(survey_obj$variables)

  available_vars <- names(survey_obj$variables)

  # Check conditions exist
  missing_conds <- setdiff(conditions, available_vars)
  if (length(missing_conds) > 0) {
    stop("Conditions not found in survey object: ", paste(missing_conds, collapse = ", "))
  }

  # Check by_vars exist
  missing_by <- setdiff(by_vars, available_vars)
  if (length(missing_by) > 0) {
    stop("Stratification variables not found: ", paste(missing_by, collapse = ", "))
  }

  # Check death_var if specified
  if (!is.null(death_var) && !death_var %in% available_vars) {
    warning("Death variable '", death_var, "' not found. Skipping mortality calculations.")
    death_var <- NULL
  }

  # Calculate summaries for each condition using srvyr's native approach
  if (verbose) message("Calculating summaries for ", length(conditions), " conditions...")

  results_list <- lapply(conditions, function(cond) {

    if (verbose) message("  ", cond, "...")

    condition_var <- dplyr::sym(cond)

    # Build the summarise call dynamically
    if (!is.null(death_var)) {
      death_flag_name <- paste0(cond, "_died")

      result <- survey_obj %>%
        dplyr::mutate(
          .death_flag = dplyr::if_else(!!condition_var == 1 &
                                         .data[[death_var]] == 1, 1, 0)
        ) %>%
        dplyr::group_by(dplyr::across(dplyr::all_of(by_vars))) %>%
        srvyr::summarise(
          n_unweighted = if (include_unweighted) srvyr::unweighted(sum(!!condition_var == 1, na.rm = TRUE)) else NULL,
          n_condition = srvyr::survey_total(!!condition_var, na.rm = TRUE, vartype = "se"),
          n_deaths = srvyr::survey_total(.death_flag, na.rm = TRUE, vartype = "se"),
          .groups = "drop"
        )
    } else {
      result <- survey_obj %>%
        dplyr::group_by(dplyr::across(dplyr::all_of(by_vars))) %>%
        srvyr::summarise(
          n_unweighted = if (include_unweighted) srvyr::unweighted(sum(!!condition_var == 1, na.rm = TRUE)) else NULL,
          n_condition = srvyr::survey_total(!!condition_var, na.rm = TRUE, vartype = "se"),
          .groups = "drop"
        )
    }

    # Add condition name and convert to data.table
    result %>%
      dplyr::mutate(condition = cond) %>%
      data.table::as.data.table()
  })

  # Combine results
  result <- data.table::rbindlist(results_list, use.names = TRUE, fill = TRUE)

  # Remove NULL columns if unweighted was not requested
  if (!include_unweighted && "n_unweighted" %in% names(result)) {
    result[, n_unweighted := NULL]
  }

  # DUA compliance checking
  if (check_dua && include_unweighted) {
    result <- check_dua_compliance(
      result,
      count_var = "n_unweighted",
      min_cell_size = min_cell_size,
      suppress = suppress_small_cells,
      verbose = verbose
    )
  }

  if (verbose) message("Done. ", nrow(result), " rows returned.")

  result
}


#' Check HCUP DUA Cell Size Compliance
#'
#' Checks a results table for HCUP Data Use Agreement compliance regarding
#' minimum cell sizes. Optionally suppresses non-compliant cells.
#'
#' @param data A data.frame or data.table with summary results.
#' @param count_var Character. Name of the unweighted count column to check.
#' @param min_cell_size Integer. Minimum allowed cell size (default 10).
#' @param suppress Logical. If TRUE, replace values in non-compliant rows with NA.
#' @param value_vars Character vector. Columns to suppress if suppress = TRUE.
#'   Default suppresses n_condition, n_condition_se, n_deaths, n_deaths_se.
#' @param group_var Character. Variable defining groups for complementary suppression
#'   (default "condition"). Within each group, if any cell is suppressed, the
#'   next-smallest unsuppressed cell is also flagged to prevent back-calculation
#'   from marginal totals. Set to NULL to skip complementary suppression.
#' @param verbose Logical. Print warnings about violations.
#'
#' @return The input data with added columns:
#'   - 'dua_flag' (TRUE = requires suppression, including complementary)
#'   - 'dua_complementary' (TRUE = flagged via complementary suppression only)
#'   If suppress = TRUE, values in flagged rows are set to NA.
#'
#' @details
#' Per HCUP DUA requirements, cell sizes <= 10 must not be published.
#' This function:
#' 1. Identifies rows where count_var <= min_cell_size (primary suppression)
#' 2. Within each group defined by group_var, if any cell is suppressed,
#'    also suppresses the next-smallest unsuppressed cell (complementary suppression)
#' 3. Adds dua_flag and dua_complementary columns
#' 4. Optionally sets value columns to NA for flagged rows
#' 5. Warns about the number of cells requiring suppression
#'
#' ## Complementary Suppression
#'
#' When one cell in a group is suppressed, the remaining cells plus a known
#' marginal total could allow back-calculation. For example, if reporting
#' Male/Female counts and Female is suppressed, Male + suppressed = Total
#' allows calculation. Complementary suppression flags the next-smallest
#' unsuppressed cell within the same group to prevent this.
#'
#' @examples
#' \dontrun{
#' # Check compliance without suppressing
#' checked <- check_dua_compliance(my_results, count_var = "n_unweighted")
#'
#' # Check and suppress
#' suppressed <- check_dua_compliance(my_results, count_var = "n_unweighted",
#'                                     suppress = TRUE)
#' }
#'
#' @export
check_dua_compliance <- function(data,
                                  count_var = "n_unweighted",
                                  min_cell_size = 10,
                                  suppress = FALSE,
                                  value_vars = c("n_condition", "n_condition_se",
                                                "n_deaths", "n_deaths_se"),
                                  group_var = "condition",
                                  verbose = TRUE) {

  if (!inherits(data, "data.table")) {
    data <- data.table::as.data.table(data)
  }

  if (!count_var %in% names(data)) {
    warning("Count variable '", count_var, "' not found. Skipping DUA check.")
    return(data)
  }

  # Flag cells that violate DUA (primary suppression)
  data[, dua_flag := get(count_var) <= min_cell_size]

  # Complementary suppression: within each group, if any cell is suppressed,

  # also suppress the next-smallest unsuppressed cell to prevent back-calculation
  # from marginal totals.
  if (group_var %in% names(data)) {
    data[, dua_complementary := FALSE]
    groups <- unique(data[[group_var]])
    for (grp in groups) {
      grp_idx <- which(data[[group_var]] == grp)
      grp_flagged <- data$dua_flag[grp_idx]
      n_flagged <- sum(grp_flagged, na.rm = TRUE)
      n_unflagged <- sum(!grp_flagged, na.rm = TRUE)

      # If at least one cell is suppressed and at least one is not,
      # the unsuppressed cells could allow back-calculation
      if (n_flagged > 0 && n_unflagged > 0) {
        unflagged_idx <- grp_idx[!grp_flagged]
        unflagged_counts <- data[[count_var]][unflagged_idx]
        # Suppress the smallest unsuppressed cell
        min_idx <- unflagged_idx[which.min(unflagged_counts)]
        data[min_idx, dua_flag := TRUE]
        data[min_idx, dua_complementary := TRUE]
      }
    }
  }

  n_violations <- sum(data$dua_flag, na.rm = TRUE)
  n_complementary <- if ("dua_complementary" %in% names(data)) sum(data$dua_complementary, na.rm = TRUE) else 0L

  if (n_violations > 0) {
    if (verbose) {
      comp_msg <- if (n_complementary > 0) {
        paste0("\n  Including ", n_complementary,
               " complementary suppression(s) to prevent back-calculation.")
      } else ""
      warning(
        "HCUP DUA VIOLATION: ", n_violations, " cells have n <= ", min_cell_size,
        " and must be suppressed before publication.", comp_msg, "\n",
        "  Use suppress_small_cells = TRUE to automatically mask values,\n",
        "  or manually handle cells where dua_flag = TRUE.",
        call. = FALSE
      )
    }

    if (suppress) {
      # Suppress values in flagged rows
      value_vars_present <- intersect(value_vars, names(data))
      for (v in value_vars_present) {
        data[dua_flag == TRUE, (v) := NA_real_]
      }
      if (verbose) {
        message("  Suppressed ", n_violations, " cells (set to NA): ",
                paste(value_vars_present, collapse = ", "))
      }
    }
  } else if (verbose) {
    message("DUA compliance check passed: all cells have n > ", min_cell_size)
  }

  data
}


#' Get Standard HCUP Condition Variable Names
#'
#' Returns character vectors of standard condition variable names used in
#' HCUP analyses. Useful for passing to calculate_survey_summaries().
#'
#' @param type Character. Type of conditions to return:
#'   \describe{
#'     \item{"oi"}{AIDS-defining opportunistic infections (default)}
#'     \item{"oi_fungal"}{Fungal OIs only}
#'     \item{"oi_viral"}{Viral OIs only}
#'     \item{"oi_parasitic"}{Parasitic OIs only}
#'     \item{"oi_bacterial"}{Bacterial OIs only}
#'     \item{"neuro"}{HIV-associated neurological conditions}
#'     \item{"neuro_vascular"}{Vascular neuro conditions (TIA, stroke)}
#'     \item{"neuro_infectious"}{Infectious neuro conditions}
#'     \item{"neuro_inflammatory"}{Inflammatory neuro conditions}
#'     \item{"heme"}{HIV-associated malignancies}
#'     \item{"heme_lymphoma"}{Lymphoma conditions}
#'     \item{"heme_other"}{Other HIV-associated cancers}
#'   }
#' @param include_any Logical. Include the aggregate flag (anyOI/anyNEURO/anyHEME) (default TRUE).
#'
#' @return Character vector of condition variable names.
#'
#' @details
#' These variable names correspond to the flagged condition columns created
#' by the HCUPkit flagging functions. Variable names use lowercase with
#' underscores (e.g., "candida_eso", "cva_isc").
#'
#' ## Condition Categories
#'
#' **Opportunistic Infections (OI)**: AIDS-defining infections including
#' fungal (PJP, candidiasis, cryptococcosis), viral (CMV), parasitic
#' (toxoplasmosis, cryptosporidiosis), and bacterial (TB, MAC).
#'
#' **Neurological (NEURO)**: HIV-associated neurological conditions including
#' vascular (TIA, ischemic/hemorrhagic stroke), infectious (neurosyphilis),
#' and inflammatory (HAND, CIDP, mononeuritis, vacuolar myelopathy).
#'
#' **Hematologic/Oncologic (HEME)**: HIV-associated malignancies including
#' lymphomas (PCNSL, DLBCL, Burkitt) and other cancers (Kaposi sarcoma,
#' cervical cancer, anal cancer).
#'
#' @examples
#' # Get all OI conditions
#' hcup_conditions("oi")
#'
#' # Get all neuro conditions
#' hcup_conditions("neuro")
#'
#' # Get all heme/malignancy conditions
#' hcup_conditions("heme")
#'
#' # Use with calculate_survey_summaries
#' \dontrun{
#' summaries <- calculate_survey_summaries(
#'   survey_obj = hiv_survey,
#'   conditions = hcup_conditions("neuro"),
#'   by_vars = "YEAR"
#' )
#' }
#'
#' # Get only fungal OIs without anyOI flag
#' hcup_conditions("oi_fungal", include_any = FALSE)
#'
#' @export
hcup_conditions <- function(type = "oi", include_any = TRUE) {

  # ---- OI condition groups ----
  oi_fungal <- c("candida_lung", "candida_eso", "coccidioidomycosis",
                 "cryptococcosis", "histoplasmosis", "PJP")
  oi_viral <- c("cytomegalovirus")
  oi_parasitic <- c("cryptosporidiosis", "isosporiasis", "toxoplasmosis")
  oi_bacterial <- c("dissem_MAC", "anyTB")

  # ---- NEURO condition groups ----
  neuro_vascular <- c("TIA", "CVA_ischemic", "CVA_hem")
  neuro_infectious <- c("neurosyphilis")
  neuro_inflammatory <- c("HAND", "CIDP", "mono_plex", "vacuolar")

  # ---- HEME condition groups ----
  heme_lymphoma <- c("PCNSL", "DLBCL", "burkitt")
  heme_other <- c("kaposi", "cervical", "analCA")

  # Select based on type
  conditions <- switch(type,
    # OI conditions
    "oi" = c(oi_fungal, oi_viral, oi_parasitic, oi_bacterial),
    "oi_fungal" = oi_fungal,
    "oi_viral" = oi_viral,
    "oi_parasitic" = oi_parasitic,
    "oi_bacterial" = oi_bacterial,
    # NEURO conditions
    "neuro" = c(neuro_vascular, neuro_infectious, neuro_inflammatory),
    "neuro_vascular" = neuro_vascular,
    "neuro_infectious" = neuro_infectious,
    "neuro_inflammatory" = neuro_inflammatory,
    # HEME conditions
    "heme" = c(heme_lymphoma, heme_other),
    "heme_lymphoma" = heme_lymphoma,
    "heme_other" = heme_other,
    stop("Unknown condition type: ", type,
         ". Options: 'oi', 'oi_fungal', 'oi_viral', 'oi_parasitic', 'oi_bacterial', ",
         "'neuro', 'neuro_vascular', 'neuro_infectious', 'neuro_inflammatory', ",
         "'heme', 'heme_lymphoma', 'heme_other'")
  )

  # Add aggregate flag if requested
  if (include_any) {
    if (type == "oi") {
      conditions <- c(conditions, "anyOI")
    } else if (type == "neuro") {
      conditions <- c(conditions, "anyNEURO")
    } else if (type == "heme") {
      conditions <- c(conditions, "anyHEME")
    }
  }

  conditions
}
