#' Calculate Elixhauser Comorbidity Indicators
#'
#' @description
#' Calculates Elixhauser comorbidity indicators from ICD-9-CM or ICD-10-CM
#' diagnosis codes using official AHRQ software mappings. Supports two
#' explicitly versioned AHRQ implementations via the `version` parameter:
#' - `"classic"` (default): Classic 30-category Elixhauser Comorbidity Software
#'   using AHRQ ICD-9-CM v3.7 (2012-2013 format file) and AHRQ ICD-10-CM v1.0
#'   (FY2016 format file), with van Walraven et al. (2009) point weights.
#' - `"cmr"`: AHRQ Elixhauser Comorbidity Software Refined for ICD-10-CM
#'   (`v2025.1`, covering ICD-10-CM through FY2025), including the 38 refined
#'   `CMR_*` comorbidity measures (or the 20 POA-neutral NIS measures when
#'   `poa_mode = "nis_neutral"`) and AHRQ's `CMR_Index_Mortality` and
#'   `CMR_Index_Readmission` composite indices.
#'
#' @param data Data frame containing diagnosis codes.
#' @param dx_cols Character vector of diagnosis column names.
#' @param icd_version Character, either `"icd9"` or `"icd10"` (auto-detected if
#'   not specified).
#' @param include_score Logical, whether to calculate summary scores (default
#'   `TRUE`).
#' @param elix_groups Character vector of group names to add, or `"all"` for all
#'   groups (available for `version = "classic"`). Available groups:
#'   `substance`, `cardiovascular`, `pulmonary`, `metabolic`, `hepatorenal`,
#'   `heme_onc`, `neuropsych`. Default `NULL` (no groups).
#' @param icd_lookup Optional pre-loaded lookup table (data.frame with
#'   `icd_code` and `comorbidity` columns). If `NULL` (default), loaded
#'   automatically via the memoized cache.
#' @param version Character, either `"classic"` (default, 30-category Elixhauser)
#'   or `"cmr"` (AHRQ Elixhauser Comorbidity Software Refined v2025.1 for
#'   ICD-10-CM).
#' @param poa_mode Character, used when `version = "cmr"`. Either `"assume_poa"`
#'   (default, treats secondary diagnoses as present on admission to compute all
#'   38 `CMR_*` measures plus `CMR_Index_Mortality` and `CMR_Index_Readmission`)
#'   or `"nis_neutral"` (computes only the 20 POA-neutral `CMR_*` measures that
#'   AHRQ ships in the NIS Diagnosis and Procedure Groups file).
#' @param exclude_principal_dx Logical or `NULL`. In AHRQ's SAS comorbidity
#'   programs, only secondary diagnoses (`DX2..DXn` / `I10_DX2..I10_DXn`) are
#'   scanned for comorbidities. When `NULL` (default), `exclude_principal_dx`
#'   defaults to `FALSE` for `version = "classic"` (scanning all columns passed
#'   in `dx_cols` for backward compatibility) and `TRUE` for `version = "cmr"`
#'   when multiple diagnosis columns starting with `I10_DX1` or `DX1` are
#'   supplied (matching AHRQ's `CMR_Mapping_Program_v2025-1.sas` and the
#'   pre-computed `CMR_*` columns in NIS `DX_PR_GRPS` files).
#'
#' @return Data frame with additional Elixhauser comorbidity columns.
#'   For `version = "classic"`:
#'   - 30 individual comorbidity flags (`elix_AIDS`, `elix_CHF`, etc.)
#'   - `elix_total`: count of comorbidities present
#'   - `elix_total_no_aids`: count excluding AIDS (for HIV studies)
#'   - `elix_vw_score`: van Walraven weighted score, using the weights from
#'     van Walraven et al. 2009 (Med Care 47:626-633), Table 1.
#'   - Optional group flags (`elix_substance`, `elix_cardiovascular`, etc.)
#'   For `version = "cmr"`:
#'   - 38 `CMR_*` comorbidity flags (`poa_mode = "assume_poa"`) or 20
#'     POA-neutral `CMR_*` flags (`poa_mode = "nis_neutral"`)
#'   - `cmr_total`: count of `CMR_*` comorbidities present
#'   - `cmr_total_no_aids`: count excluding `CMR_AIDS`
#'   - `CMR_Index_Mortality` and `CMR_Index_Readmission` (when
#'     `poa_mode = "assume_poa"` and `include_score = TRUE`)
#'
#' @details
#' For `version = "classic"`, the AHRQ v3.7 severity hierarchy is applied to the
#' flags (`elix_HTNCX` zeroes `elix_HTN`, `elix_METS` zeroes `elix_TUMOR`, and
#' `elix_DMCX` zeroes `elix_DM`), so `elix_total` counts each condition once at
#' its more severe form.
#'
#' For `version = "cmr"`, the exact AHRQ `CMR_Mapping_Program_v2025-1.sas`
#' combination-code expansions, cerebrovascular disease (`CMR_CBVD`) derivation,
#' and severity hierarchies are applied (`CMR_DIAB_CX` zeroes `CMR_DIAB_UNCX`,
#' `CMR_HTN_CX` zeroes `CMR_HTN_UNCX`, `CMR_CANCER_METS` zeroes
#' `CMR_CANCER_SOLID` and `CMR_CANCER_NSITU`, `CMR_CANCER_SOLID` zeroes
#' `CMR_CANCER_NSITU`, `CMR_LIVER_SEV` zeroes `CMR_LIVER_MLD`, and
#' `CMR_RENLFL_SEV` zeroes `CMR_RENLFL_MOD`).
#'
#' @export
#'
#' @examples
#' \dontrun{
#' # Classic 30-measure Elixhauser (default)
#' data_with_elix <- calculate_elixhauser(
#'   data = my_data,
#'   dx_cols = paste0("I10_DX", 1:40),
#'   icd_version = "icd10"
#' )
#'
#' # AHRQ CMR v2025.1 (38 refined measures + Mortality & Readmission indices)
#' data_with_cmr <- calculate_elixhauser(
#'   data = my_data,
#'   dx_cols = paste0("I10_DX", 1:40),
#'   version = "cmr",
#'   poa_mode = "assume_poa"
#' )
#'
#' # AHRQ CMR v2025.1 matching NIS DX_PR_GRPS 20 POA-neutral measures
#' data_nis_cmr <- calculate_elixhauser(
#'   data = my_data,
#'   dx_cols = paste0("I10_DX", 1:40),
#'   version = "cmr",
#'   poa_mode = "nis_neutral"
#' )
#' }
calculate_elixhauser <- function(data, dx_cols, icd_version = NULL, include_score = TRUE,
                                  elix_groups = NULL, icd_lookup = NULL,
                                  version = c("classic", "cmr"),
                                  poa_mode = c("assume_poa", "nis_neutral"),
                                  exclude_principal_dx = NULL) {

  version <- match.arg(version)
  poa_mode <- match.arg(poa_mode)

  # Input validation
  if (!is.data.frame(data)) {
    stop("data must be a data frame")
  }

  dx_cols <- intersect(dx_cols, names(data))
  if (length(dx_cols) == 0) {
    stop("No valid diagnosis columns found")
  }

  # Auto-detect or validate ICD version when needed
  if (!missing(icd_version) && !is.null(icd_version)) {
    icd_version <- match.arg(icd_version, c("icd10", "icd9"))
  } else if (is.null(icd_lookup)) {
    if (any(grepl("^I10_", dx_cols))) {
      icd_version <- "icd10"
      message("Auto-detected ICD-10 based on column names")
    } else if (any(grepl("^DX", dx_cols))) {
      icd_version <- "icd9"
      message("Auto-detected ICD-9 based on column names")
    } else if (version == "cmr") {
      icd_version <- "icd10"
    } else {
      stop("Could not auto-detect ICD version. Please specify icd_version parameter.")
    }
  }

  if (version == "cmr" && identical(icd_version, "icd9")) {
    stop("AHRQ CMR v2025.1 (version = 'cmr') is defined only for ICD-10-CM diagnoses. ",
         "Use version = 'classic' for ICD-9-CM data.", call. = FALSE)
  }

  # Handle principal diagnosis exclusion rule
  if (is.null(exclude_principal_dx)) {
    exclude_principal_dx <- (version == "cmr" &&
                             length(dx_cols) > 1 &&
                             grepl("^(I10_)?DX1$", dx_cols[1]))
  }
  if (isTRUE(exclude_principal_dx) && length(dx_cols) > 1 &&
      grepl("^(I10_)?DX1$", dx_cols[1])) {
    dx_cols <- dx_cols[-1]
  }

  if (!requireNamespace("data.table", quietly = TRUE)) {
    stop("Package 'data.table' is required for this function")
  }

  # Dispatch to CMR v2025.1 implementation if requested
  if (version == "cmr") {
    return(.calculate_elixhauser_cmr(
      data = data,
      dx_cols = dx_cols,
      include_score = include_score,
      poa_mode = poa_mode,
      icd_lookup = icd_lookup
    ))
  }

  # Classic 30-category implementation
  if (is.null(icd_lookup)) {
    if (exists("elix_lookup_memo", envir = .hcup_cache)) {
      icd_lookup <- get("elix_lookup_memo", envir = .hcup_cache)(icd_version)
    } else {
      icd_lookup <- .load_elix_lookup(icd_version)
    }
  }
  all_comorbs <- sort(unique(icd_lookup$comorbidity))

  dt <- data.table::copy(data.table::as.data.table(data))
  n_rows <- nrow(dt)

  message(sprintf("Processing %s records with %d %s diagnosis columns...",
                  format(n_rows, big.mark = ","), length(dx_cols), icd_version))

  # Initialize all comorbidity columns
  for (comorb in all_comorbs) {
    data.table::set(dt, j = comorb, value = 0L)
  }

  # Per-comorbidity code sets. A single ICD code can map to MORE THAN ONE
  # comorbidity (e.g., I110 -> CHF and HTNCX; I132 -> CHF, HTNCX, RENLFAIL),
  # so matching is done per comorbidity set, never via a one-code-one-comorbidity
  # dictionary (which silently drops all but one mapping per code).
  comorb_codes <- split(icd_lookup$icd_code, icd_lookup$comorbidity)

  pb <- utils::txtProgressBar(min = 0, max = length(dx_cols), style = 3)

  for (j in seq_along(dx_cols)) {
    col <- dx_cols[j]

    dx_vec <- dt[[col]]
    if (!is.character(dx_vec)) dx_vec <- as.character(dx_vec)
    dx_vec <- trimws(toupper(dx_vec))

    # Two normalizations for dotted input ("I11.0"):
    #   nodot: "I11.0" -> "I110" (the HCUP/lookup representation)
    #   stem:  "I11.0" -> "I11"  (legacy fallback for 3-char stems, "B20.0" -> "B20")
    dx_nodot <- gsub(".", "", dx_vec, fixed = TRUE)
    dx_stem  <- sub("\\..*", "", dx_vec)

    for (comorb in all_comorbs) {
      codes <- comorb_codes[[comorb]]
      hit <- which(dx_nodot %in% codes | dx_stem %in% codes)
      if (length(hit) > 0) {
        data.table::set(dt, i = hit, j = comorb, value = 1L)
      }
    }

    utils::setTxtProgressBar(pb, j)
  }
  close(pb)

  # AHRQ severity hierarchy, verbatim from the AHRQ Elixhauser Comorbidity
  # Software v3.7 analysis program (comoanaly2012-2015.txt, "Set up code to
  # only count the more severe comorbidity"):
  #   IF HTNCX = 1 THEN HTN = 0 ;
  #   IF METS  = 1 THEN TUMOR = 0 ;
  #   IF DMCX  = 1 THEN DM = 0 ;
  for (pair in list(c("elix_HTNCX", "elix_HTN"),
                    c("elix_METS",  "elix_TUMOR"),
                    c("elix_DMCX",  "elix_DM"))) {
    severe <- pair[1]
    milder <- pair[2]
    if (severe %in% names(dt) && milder %in% names(dt)) {
      hit <- which(dt[[severe]] == 1L & dt[[milder]] == 1L)
      if (length(hit) > 0) {
        data.table::set(dt, i = hit, j = milder, value = 0L)
      }
    }
  }

  # Calculate scores if requested
  if (include_score) {
    message("\nCalculating summary scores...")

    dt[, elix_total := rowSums(.SD), .SDcols = all_comorbs]
    dt[, elix_total_no_aids := rowSums(.SD),
       .SDcols = setdiff(all_comorbs, "elix_AIDS")]

    # Van Walraven weights from van Walraven et al. 2009,
    # Med Care 47(6):626-633 (PMID 19433995), Table 1 "Points" column.
    vw_weights <- c(
      elix_AIDS = 0, elix_ALCOHOL = 0, elix_ANEMDEF = -2,
      elix_ARTH = 0, elix_BLDLOSS = -2, elix_CHF = 7,
      elix_CHRNLUNG = 3, elix_COAG = 3, elix_DEPRESS = -3,
      elix_DM = 0, elix_DMCX = 0, elix_DRUG = -7,
      elix_HTN = 0, elix_HTNCX = 0, elix_HYPOTHY = 0,
      elix_LIVER = 11, elix_LYMPH = 9, elix_LYTES = 5,
      elix_METS = 12, elix_NEURO = 6, elix_OBESE = -4,
      elix_PARA = 7, elix_PSYCH = 0, elix_PULMCIRC = 4,
      elix_PVD = 2, elix_RENLFAIL = 5, elix_TUMOR = 4,
      elix_ULCER = 0, elix_VALVE = -1, elix_WGHTLOSS = 6
    )

    dt[, elix_vw_score := 0]
    for (col in names(vw_weights)) {
      if (col %in% names(dt)) {
        wt <- vw_weights[col]
        if (wt != 0) {
          dt[, elix_vw_score := elix_vw_score + get(col) * wt]
        }
      }
    }
  }

  # Calculate group flags if requested
  if (!is.null(elix_groups)) {
    group_defs <- get_elixhauser_groups()

    if (length(elix_groups) == 1 && elix_groups == "all") {
      elix_groups <- names(group_defs)
    }

    invalid_groups <- setdiff(elix_groups, names(group_defs))
    if (length(invalid_groups) > 0) {
      stop("Invalid elix_groups: ", paste(invalid_groups, collapse = ", "),
           "\nAvailable groups: ", paste(names(group_defs), collapse = ", "))
    }

    message("Adding group flags: ", paste(elix_groups, collapse = ", "))

    for (grp in elix_groups) {
      grp_cols <- group_defs[[grp]]
      grp_cols <- intersect(grp_cols, names(dt))
      grp_name <- paste0("elix_", grp)
      dt[, (grp_name) := as.integer(rowSums(.SD) > 0), .SDcols = grp_cols]
    }
  }

  message("Elixhauser calculation complete.")

  if ("data.table" %in% class(data)) {
    return(dt)
  } else {
    return(as.data.frame(dt))
  }
}

#' Internal: Calculate AHRQ Elixhauser Comorbidity Software Refined (CMR v2025.1)
#' @keywords internal
#' @noRd
.calculate_elixhauser_cmr <- function(data, dx_cols, include_score = TRUE,
                                      poa_mode = c("assume_poa", "nis_neutral"),
                                      icd_lookup = NULL) {
  poa_mode <- match.arg(poa_mode)

  if (is.null(icd_lookup)) {
    if (exists("cmr_lookup_memo", envir = .hcup_cache)) {
      icd_lookup <- get("cmr_lookup_memo", envir = .hcup_cache)()
    } else {
      icd_lookup <- .load_cmr_lookup()
    }
  }

  cmr_38 <- attr(icd_lookup, "cmr_38_measures")
  cmr_20 <- attr(icd_lookup, "cmr_20_nis_measures")
  rw_weights <- attr(icd_lookup, "readmission_weights")
  mw_weights <- attr(icd_lookup, "mortality_weights")

  if (poa_mode == "nis_neutral") {
    active_lookup <- icd_lookup[icd_lookup$poa_neutral, , drop = FALSE]
    scan_comorbs <- cmr_20
    final_comorbs <- cmr_20
  } else {
    active_lookup <- icd_lookup
    # Scan includes intermediate CBVD_POA and CBVD_SQLA before collapsing to CMR_CBVD
    scan_comorbs <- unique(c(setdiff(cmr_38, "CMR_CBVD"), "CMR_CBVD_POA", "CMR_CBVD_SQLA"))
    final_comorbs <- cmr_38
  }

  dt <- data.table::copy(data.table::as.data.table(data))
  n_rows <- nrow(dt)

  message(sprintf(
    "Processing %s records with %d ICD-10-CM diagnosis columns using AHRQ CMR v2025.1 (poa_mode = '%s')...",
    format(n_rows, big.mark = ","), length(dx_cols), poa_mode
  ))

  for (comorb in scan_comorbs) {
    data.table::set(dt, j = comorb, value = 0L)
  }

  comorb_codes <- split(active_lookup$icd_code, active_lookup$comorbidity)

  for (j in seq_along(dx_cols)) {
    col <- dx_cols[j]
    dx_vec <- dt[[col]]
    if (!is.character(dx_vec)) dx_vec <- as.character(dx_vec)
    dx_vec <- trimws(toupper(dx_vec))
    dx_nodot <- gsub(".", "", dx_vec, fixed = TRUE)

    for (comorb in names(comorb_codes)) {
      if (!comorb %in% scan_comorbs) next
      codes <- comorb_codes[[comorb]]
      hit <- which(dx_nodot %in% codes)
      if (length(hit) > 0) {
        data.table::set(dt, i = hit, j = comorb, value = 1L)
      }
    }
  }

  # Derive CMR_CBVD when poa_mode == "assume_poa" per CMR_Mapping_Program_v2025-1.sas line 343:
  # IF (CMR_CBVD_POA=1) OR (CMR_CBVD_POA=0 AND CMR_CBVD_NPOA=0 AND CMR_CBVD_SQLA=1) THEN CMR_CBVD = 1;
  if (poa_mode == "assume_poa") {
    dt[, CMR_CBVD := as.integer(CMR_CBVD_POA == 1L | CMR_CBVD_SQLA == 1L)]
    dt[, c("CMR_CBVD_POA", "CMR_CBVD_SQLA") := NULL]
    # Reorder columns so the 38 CMR measures appear in AHRQ's canonical order
    other_cols <- setdiff(names(dt), final_comorbs)
    data.table::setcolorder(dt, c(other_cols, final_comorbs))
  }

  # POA-neutral hierarchies (CMR_Mapping_Program_v2025-1.sas lines 328-334)
  hierarchy_pairs <- list(
    c("CMR_DIAB_CX",      "CMR_DIAB_UNCX"),
    c("CMR_HTN_CX",       "CMR_HTN_UNCX"),
    c("CMR_CANCER_METS",  "CMR_CANCER_SOLID"),
    c("CMR_CANCER_METS",  "CMR_CANCER_NSITU"),
    c("CMR_CANCER_SOLID", "CMR_CANCER_NSITU")
  )

  # POA-dependent hierarchies (CMR_Mapping_Program_v2025-1.sas lines 341-342)
  if (poa_mode == "assume_poa") {
    hierarchy_pairs <- c(hierarchy_pairs, list(
      c("CMR_LIVER_SEV",  "CMR_LIVER_MLD"),
      c("CMR_RENLFL_SEV", "CMR_RENLFL_MOD")
    ))
  }

  for (pair in hierarchy_pairs) {
    severe <- pair[1]
    milder <- pair[2]
    if (severe %in% names(dt) && milder %in% names(dt)) {
      hit <- which(dt[[severe]] == 1L & dt[[milder]] == 1L)
      if (length(hit) > 0) {
        data.table::set(dt, i = hit, j = milder, value = 0L)
      }
    }
  }

  if (include_score) {
    dt[, cmr_total := as.integer(rowSums(.SD)), .SDcols = final_comorbs]
    dt[, cmr_total_no_aids := as.integer(rowSums(.SD)),
       .SDcols = setdiff(final_comorbs, "CMR_AIDS")]

    if (poa_mode == "assume_poa" && !is.null(rw_weights) && !is.null(mw_weights)) {
      mat <- as.matrix(dt[, final_comorbs, with = FALSE])
      dt[, CMR_Index_Readmission := as.integer(drop(mat %*% rw_weights[final_comorbs]))]
      dt[, CMR_Index_Mortality := as.integer(drop(mat %*% mw_weights[final_comorbs]))]
    }
  }

  if ("data.table" %in% class(data)) {
    return(dt)
  } else {
    return(as.data.frame(dt))
  }
}

#' Get Elixhauser Comorbidity Names
#'
#' Returns the column names for the Elixhauser comorbidity indicators computed
#' by [calculate_elixhauser()].
#'
#' @param version Character, either `"classic"` (default, 30 `elix_*` measures)
#'   or `"cmr"` (AHRQ Elixhauser Comorbidity Software Refined v2025.1 `CMR_*`
#'   measures).
#' @param poa_mode Character, used when `version = "cmr"`. Either `"assume_poa"`
#'   (default, all 38 `CMR_*` measures) or `"nis_neutral"` (the 20 POA-neutral
#'   `CMR_*` measures included in NIS `DX_PR_GRPS` files).
#'
#' @return Character vector of comorbidity column names.
#' @export
#'
#' @examples
#' elix_names <- get_elixhauser_names()
#' length(elix_names)  # 30
#'
#' cmr_names <- get_elixhauser_names(version = "cmr")
#' length(cmr_names)   # 38
#'
#' cmr_nis <- get_elixhauser_names(version = "cmr", poa_mode = "nis_neutral")
#' length(cmr_nis)     # 20
get_elixhauser_names <- function(version = c("classic", "cmr"),
                                 poa_mode = c("assume_poa", "nis_neutral")) {
  version <- match.arg(version)
  poa_mode <- match.arg(poa_mode)

  if (version == "cmr") {
    if (poa_mode == "nis_neutral") {
      return(c(
        "CMR_AIDS", "CMR_ALCOHOL", "CMR_AUTOIMMUNE", "CMR_CANCER_LEUK",
        "CMR_CANCER_LYMPH", "CMR_CANCER_METS", "CMR_CANCER_NSITU",
        "CMR_CANCER_SOLID", "CMR_DEMENTIA", "CMR_DEPRESS", "CMR_DIAB_CX",
        "CMR_DIAB_UNCX", "CMR_DRUG_ABUSE", "CMR_HTN_CX", "CMR_HTN_UNCX",
        "CMR_LUNG_CHRONIC", "CMR_OBESE", "CMR_PERIVASC", "CMR_THYROID_HYPO",
        "CMR_THYROID_OTH"
      ))
    }
    return(c(
      "CMR_AIDS", "CMR_ALCOHOL", "CMR_ANEMDEF", "CMR_AUTOIMMUNE", "CMR_BLDLOSS",
      "CMR_CANCER_LEUK", "CMR_CANCER_LYMPH", "CMR_CANCER_METS", "CMR_CANCER_NSITU",
      "CMR_CANCER_SOLID", "CMR_CBVD", "CMR_HF", "CMR_COAG", "CMR_DEMENTIA",
      "CMR_DEPRESS", "CMR_DIAB_CX", "CMR_DIAB_UNCX", "CMR_DRUG_ABUSE",
      "CMR_HTN_CX", "CMR_HTN_UNCX", "CMR_LIVER_MLD", "CMR_LIVER_SEV",
      "CMR_LUNG_CHRONIC", "CMR_NEURO_MOVT", "CMR_NEURO_OTH", "CMR_NEURO_SEIZ",
      "CMR_OBESE", "CMR_PARALYSIS", "CMR_PERIVASC", "CMR_PSYCHOSES",
      "CMR_PULMCIRC", "CMR_RENLFL_MOD", "CMR_RENLFL_SEV", "CMR_THYROID_HYPO",
      "CMR_THYROID_OTH", "CMR_ULCER_PEPTIC", "CMR_VALVE", "CMR_WGHTLOSS"
    ))
  }

  c("elix_AIDS", "elix_ALCOHOL", "elix_ANEMDEF", "elix_ARTH",
    "elix_BLDLOSS", "elix_CHF", "elix_CHRNLUNG", "elix_COAG",
    "elix_DEPRESS", "elix_DM", "elix_DMCX", "elix_DRUG",
    "elix_HTN", "elix_HTNCX", "elix_HYPOTHY", "elix_LIVER",
    "elix_LYMPH", "elix_LYTES", "elix_METS", "elix_NEURO",
    "elix_OBESE", "elix_PARA", "elix_PSYCH", "elix_PULMCIRC",
    "elix_PVD", "elix_RENLFAIL", "elix_TUMOR", "elix_ULCER",
    "elix_VALVE", "elix_WGHTLOSS")
}

#' Get Elixhauser Group Definitions
#'
#' Returns the mapping from clinical group names to individual Elixhauser
#' comorbidity columns. Used by [calculate_elixhauser()] when
#' \code{elix_groups} is specified.
#'
#' @param version Character, either \code{"classic"} (default; \code{elix_*} names) or
#'   \code{"cmr"} (\code{CMR_*} names).
#'
#' @return Named list where names are group names (e.g., "substance",
#'   "cardiovascular") and values are character vectors of Elixhauser
#'   column names belonging to that group.
#' @export
#'
#' @examples
#' groups <- get_elixhauser_groups()
#' names(groups)
#' groups$cardiovascular
get_elixhauser_groups <- function(version = c("classic", "cmr")) {
  version <- match.arg(version)
  if (version == "cmr") {
    return(list(
      substance = c("CMR_ALCOHOL", "CMR_DRUG_ABUSE"),
      cardiovascular = c("CMR_HF", "CMR_HTN_UNCX", "CMR_HTN_CX", "CMR_VALVE", "CMR_PERIVASC", "CMR_CBVD"),
      pulmonary = c("CMR_LUNG_CHRONIC", "CMR_PULMCIRC"),
      metabolic = c("CMR_DIAB_UNCX", "CMR_DIAB_CX", "CMR_THYROID_HYPO", "CMR_THYROID_OTH", "CMR_OBESE", "CMR_WGHTLOSS"),
      hepatorenal = c("CMR_LIVER_MLD", "CMR_LIVER_SEV", "CMR_RENLFL_MOD", "CMR_RENLFL_SEV"),
      heme_onc = c("CMR_CANCER_LYMPH", "CMR_CANCER_LEUK", "CMR_CANCER_METS", "CMR_CANCER_SOLID", "CMR_CANCER_NSITU", "CMR_COAG", "CMR_ANEMDEF", "CMR_BLDLOSS"),
      neuropsych = c("CMR_DEMENTIA", "CMR_DEPRESS", "CMR_PSYCHOSES", "CMR_NEURO_MOVT", "CMR_NEURO_OTH", "CMR_NEURO_SEIZ", "CMR_PARALYSIS")
    ))
  }
  list(
    substance = c("elix_ALCOHOL", "elix_DRUG"),
    cardiovascular = c("elix_CHF", "elix_HTN", "elix_HTNCX", "elix_VALVE", "elix_PVD"),
    pulmonary = c("elix_CHRNLUNG", "elix_PULMCIRC"),
    metabolic = c("elix_DM", "elix_DMCX", "elix_HYPOTHY", "elix_OBESE", "elix_WGHTLOSS", "elix_LYTES"),
    hepatorenal = c("elix_LIVER", "elix_RENLFAIL"),
    heme_onc = c("elix_LYMPH", "elix_METS", "elix_TUMOR", "elix_COAG", "elix_ANEMDEF", "elix_BLDLOSS"),
    neuropsych = c("elix_NEURO", "elix_PARA", "elix_DEPRESS", "elix_PSYCH")
  )
}
