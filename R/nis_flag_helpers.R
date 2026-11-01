#' NIS Flagging Helper Functions
#'
#' Helper functions for flag_nis() including CCS/CCSR utilities and flag builders.
#' Uses internal reference lookup files instead of external package dependencies.
#'
#' @name nis_flag_helpers
#' @importFrom utils head

# =============================================================================
# Internal: Cached Lookup Loaders
# =============================================================================

.hcup_env <- new.env(parent = emptyenv())

.load_ccs_icd9_lookup <- function() {
  if (is.null(.hcup_env$ccs_to_icd9)) {
    path <- system.file("extdata/reference/ccs_to_icd9.rds", package = "HCUPkit")
    if (path == "") stop("CCS-to-ICD9 lookup not found. Reinstall HCUPkit or run data-raw/build_reference_lookups.R.")
    .hcup_env$ccs_to_icd9 <- readRDS(path)
  }
  .hcup_env$ccs_to_icd9
}

.load_ccsr_icd10_lookup <- function() {
  if (is.null(.hcup_env$ccsr_to_icd10)) {
    path <- system.file("extdata/reference/ccsr_to_icd10.rds", package = "HCUPkit")
    if (path == "") stop("CCSR-to-ICD10 lookup not found. Reinstall HCUPkit or run data-raw/build_reference_lookups.R.")
    .hcup_env$ccsr_to_icd10 <- readRDS(path)
  }
  .hcup_env$ccsr_to_icd10
}

.load_ccs_icd9_labels <- function() {
  if (is.null(.hcup_env$ccs_icd9_labels)) {
    path <- system.file("extdata/reference/ccs_icd9_labels.rds", package = "HCUPkit")
    if (path == "") stop("CCS ICD-9 labels not found. Reinstall HCUPkit or run data-raw/build_reference_lookups.R.")
    .hcup_env$ccs_icd9_labels <- readRDS(path)
  }
  .hcup_env$ccs_icd9_labels
}

.load_ccsr_icd10_labels <- function() {
  if (is.null(.hcup_env$ccsr_icd10_labels)) {
    path <- system.file("extdata/reference/ccsr_icd10_labels.rds", package = "HCUPkit")
    if (path == "") stop("CCSR ICD-10 labels not found. Reinstall HCUPkit or run data-raw/build_reference_lookups.R.")
    .hcup_env$ccsr_icd10_labels <- readRDS(path)
  }
  .hcup_env$ccsr_icd10_labels
}

# =============================================================================
# Internal: Cached ICD Description Loaders
# =============================================================================

.load_icd9_descriptions <- function() {
  if (is.null(.hcup_env$icd9_descriptions)) {
    path <- system.file("extdata/reference/icd9_descriptions.rds", package = "HCUPkit")
    if (path == "") stop("ICD-9 descriptions not found. Run data-raw/build_icd_descriptions.R.")
    .hcup_env$icd9_descriptions <- readRDS(path)
  }
  .hcup_env$icd9_descriptions
}

.load_icd10_descriptions <- function() {
  if (is.null(.hcup_env$icd10_descriptions)) {
    path <- system.file("extdata/reference/icd10_descriptions.rds", package = "HCUPkit")
    if (path == "") stop("ICD-10 descriptions not found. Run data-raw/build_icd_descriptions.R.")
    .hcup_env$icd10_descriptions <- readRDS(path)
  }
  .hcup_env$icd10_descriptions
}

#' Get ICD Code Descriptions
#'
#' Look up HCUP-sourced descriptions for ICD-9-CM or ICD-10-CM codes.
#'
#' @param codes Character vector of ICD codes (without decimals)
#' @param version "icd9" or "icd10"
#' @return Named character vector (code -> description). Codes not found return NA.
#' @export
#'
#' @examples
#' \donttest{
#' # Look up ICD-10 codes
#' get_icd_description(c("B20", "B59"), version = "icd10")
#'
#' # Look up ICD-9 codes
#' get_icd_description(c("042", "04293"), version = "icd9")
#' }
get_icd_description <- function(codes, version = c("icd9", "icd10")) {
  version <- match.arg(version)

  descriptions <- if (version == "icd9") {
    .load_icd9_descriptions()
  } else {
    .load_icd10_descriptions()
  }

  result <- descriptions[codes]
  names(result) <- codes

  missing <- is.na(result)
  if (any(missing)) {
    warning("No description found for ", sum(missing), " code(s): ",
            paste(utils::head(codes[missing], 5), collapse = ", "),
            if (sum(missing) > 5) "..." else "")
  }

  return(result)
}

# =============================================================================
# CCS/CCSR Code Lookups
# =============================================================================

#' Convert CCS Category to ICD-9 Codes
#'
#' Maps single-level CCS diagnosis category codes to their constituent ICD-9-CM
#' codes using the bundled AHRQ reference tables.
#'
#' @param ccs_codes Numeric or character vector of CCS category codes
#' @return Character vector of ICD-9-CM codes
#' @export
#'
#' @examples
#' \donttest{
#' # CCS 5 = HIV infection
#' hiv_icd9 <- ccs_to_icd9(5)
#' head(hiv_icd9)
#' }
ccs_to_icd9 <- function(ccs_codes) {
  lookup <- .load_ccs_icd9_lookup()
  ccs_str <- as.character(ccs_codes)
  codes <- unlist(lookup[ccs_str], use.names = FALSE)

  if (length(codes) == 0) {
    warning("No ICD-9 codes found for CCS categories: ", paste(ccs_codes, collapse = ", "))
  }
  return(codes)
}

#' Convert CCSR Category to ICD-10 Codes
#'
#' Maps CCSR (Clinical Classifications Software Refined) category codes to
#' their constituent ICD-10-CM codes using the bundled AHRQ reference tables.
#'
#' @param ccsr_codes Character vector of CCSR category codes (e.g., "INF006")
#' @return Character vector of ICD-10-CM codes
#' @export
#'
#' @examples
#' \donttest{
#' # CCSR INF006 = HIV disease
#' hiv_icd10 <- ccsr_to_icd10("INF006")
#' head(hiv_icd10)
#' }
ccsr_to_icd10 <- function(ccsr_codes) {
  lookup <- .load_ccsr_icd10_lookup()
  codes <- unlist(lookup[ccsr_codes], use.names = FALSE)

  if (length(codes) == 0) {
    warning("No ICD-10 codes found for CCSR categories: ", paste(ccsr_codes, collapse = ", "))
  }
  return(codes)
}

# =============================================================================
# CCS/CCSR Label Lookups and Browsing
# =============================================================================

#' Get CCS or CCSR Category Labels
#'
#' Retrieves the full set of CCS (ICD-9 era) or CCSR (ICD-10 era) category
#' labels as a named character vector.
#'
#' @param version "ccs" for CCS/ICD-9 era labels, "ccsr" for CCSR/ICD-10 era labels.
#'   Also accepts "icd9" (alias for "ccs") and "icd10" (alias for "ccsr") for
#'   backward compatibility.
#' @return Named character vector (names = codes, values = labels)
#' @export
#'
#' @examples
#' \donttest{
#' # Get all CCSR labels
#' ccsr_labels <- get_ccs_labels("ccsr")
#' head(ccsr_labels)
#'
#' # Get CCS (ICD-9 era) labels
#' ccs_labels <- get_ccs_labels("ccs")
#' length(ccs_labels)
#' }
get_ccs_labels <- function(version = c("ccs", "ccsr", "icd9", "icd10")) {
  version <- match.arg(version)

  if (version %in% c("ccs", "icd9")) {
    return(.load_ccs_icd9_labels())
  } else {
    return(.load_ccsr_icd10_labels())
  }
}

#' Browse CCS/CCSR Labels
#'
#' Search or view CCS/CCSR diagnosis categories and their labels. Useful for
#' discovering which CCS/CCSR codes correspond to conditions of interest.
#'
#' @param search_term Character string to search (case-insensitive). NULL shows all.
#' @param version "ccs" or "ccsr" (also accepts "icd9"/"icd10" for backward compat)
#' @return data.frame of matching categories (invisibly)
#' @export
#'
#' @examples
#' \donttest{
#' # Search for HIV-related CCSR categories
#' browse_ccs_labels("HIV", version = "ccsr")
#'
#' # Search CCS categories for tuberculosis
#' browse_ccs_labels("tuberc", version = "ccs")
#' }
browse_ccs_labels <- function(search_term = NULL,
                               version = c("ccs", "ccsr", "icd9", "icd10")) {
  version <- match.arg(version)
  labels <- get_ccs_labels(version)
  if (length(labels) == 0) return(invisible(NULL))

  # Use appropriate column names
  code_col <- if (version %in% c("ccs", "icd9")) "CCS" else "CCSR"

  results <- data.frame(
    Code = names(labels),
    Label = unname(labels),
    stringsAsFactors = FALSE
  )
  names(results)[1] <- code_col

  if (!is.null(search_term)) {
    matches <- grepl(search_term, results$Label, ignore.case = TRUE)
    results <- results[matches, ]
    if (nrow(results) == 0) {
      message("No categories found matching '", search_term, "'")
      return(invisible(NULL))
    }
  }

  print(results, row.names = FALSE)
  label_type <- if (version %in% c("ccs", "icd9")) "CCS" else "CCSR"
  message("\nFound ", nrow(results), " categor", ifelse(nrow(results) == 1, "y", "ies"),
          " (", label_type, ")")
  return(invisible(results))
}

#' Convert CCS Label to CCS Category Number
#'
#' Finds CCS or CCSR category codes whose labels match the given search string.
#' Supports partial matching (default) for flexible discovery.
#'
#' @param label_string Character string to match against CCS labels
#' @param version "ccs" or "ccsr" (also accepts "icd9"/"icd10")
#' @param partial_match Logical, allow partial matching (default TRUE)
#' @return Character vector of CCS/CCSR category codes
#' @export
#'
#' @examples
#' \donttest{
#' # Find CCS code for HIV
#' label_to_ccs("HIV", version = "ccs")
#'
#' # Find CCSR codes matching "sepsis"
#' label_to_ccs("sepsis", version = "ccsr")
#' }
label_to_ccs <- function(label_string,
                         version = c("ccs", "ccsr", "icd9", "icd10"),
                         partial_match = TRUE) {
  version <- match.arg(version)
  labels <- get_ccs_labels(version)
  if (length(labels) == 0) return(character(0))

  matched_codes <- c()
  for (label in label_string) {
    if (partial_match) {
      match_idx <- grepl(label, labels, ignore.case = TRUE)
    } else {
      match_idx <- tolower(labels) == tolower(label)
    }

    if (!any(match_idx)) {
      warning("No category found matching label: '", label, "'")
      next
    }
    matched_codes <- c(matched_codes, names(labels)[match_idx])
  }
  return(unique(matched_codes))
}

# =============================================================================
# Condition Lookup by Name (HIV, TB, etc.)
# =============================================================================

#' Get ICD Codes for Named Condition via CCS/CCSR
#'
#' Retrieves ICD codes for conditions that have well-defined CCS/CCSR categories.
#' Searches CCS labels (ICD-9) and CCSR labels (ICD-10) for the condition name,
#' then resolves to the underlying ICD codes.
#'
#' @param condition Character, condition name (e.g., "HIV", "anyTB", "Septicemia")
#' @param version "icd9", "icd10", or "both"
#' @return Character vector of ICD codes, or list if version = "both"
#' @export
#'
#' @examples
#' \donttest{
#' # Get both ICD-9 and ICD-10 codes for HIV
#' hiv_codes <- get_condition_codes("HIV", version = "both")
#' length(hiv_codes$icd9)
#' length(hiv_codes$icd10)
#' }
get_condition_codes <- function(condition,
                                 version = c("both", "icd9", "icd10")) {
  version <- match.arg(version)

  # Find CCS/CCSR code(s) for this condition
  ccs_9 <- label_to_ccs(condition, version = "ccs")
  ccsr_10 <- label_to_ccs(condition, version = "ccsr")

  if (length(ccs_9) == 0 && length(ccsr_10) == 0) {
    stop("No CCS/CCSR category found for condition '", condition, "'.\n",
         "Use browse_ccs_labels('", condition, "') to search available categories.")
  }

  if (version == "both" && (length(ccs_9) == 0) != (length(ccsr_10) == 0)) {
    resolved_side <- if (length(ccs_9) > 0) "ICD-9 (CCS)" else "ICD-10 (CCSR)"
    missing_side <- if (length(ccs_9) == 0) "ICD-9 (CCS)" else "ICD-10 (CCSR)"
    warning("Condition '", condition, "' resolved codes for ", resolved_side,
            " but not ", missing_side, ". One version may have empty codes.",
            call. = FALSE)
  }

  icd9 <- if (length(ccs_9) > 0) ccs_to_icd9(ccs_9) else character(0)
  icd10 <- if (length(ccsr_10) > 0) ccsr_to_icd10(ccsr_10) else character(0)

  switch(version,
    "icd9" = icd9,
    "icd10" = icd10,
    "both" = list(icd9 = icd9, icd10 = icd10)
  )
}

# =============================================================================
# ICD Code Validation (regex-based, no external dependency)
# =============================================================================

#' Validate ICD-9 Codes
#'
#' Basic format validation: ICD-9-CM codes are 3-5 alphanumeric characters,
#' starting with a digit, E, or V.
#'
#' @param icd9_codes Character vector of ICD-9-CM codes
#' @return List with valid_codes, invalid_codes, n_valid, n_invalid
#' @export
#'
#' @examples
#' result <- validate_icd9_codes(c("042", "V08", "BAD", "07953"))
#' result$n_valid
#' result$invalid_codes
validate_icd9_codes <- function(icd9_codes) {
  cleaned <- trimws(as.character(icd9_codes))

  # ICD-9-CM: 3-5 chars, starts with digit/E/V, rest alphanumeric
  valid_idx <- grepl("^[0-9EV][0-9]{2,4}$", cleaned)

  results <- list(
    valid_codes = cleaned[valid_idx],
    invalid_codes = cleaned[!valid_idx],
    n_valid = sum(valid_idx),
    n_invalid = sum(!valid_idx)
  )

  if (results$n_invalid > 0) {
    warning("Found ", results$n_invalid, " invalid ICD-9 code(s): ",
            paste(head(results$invalid_codes, 5), collapse = ", "),
            if (results$n_invalid > 5) "..." else "")
  }
  return(results)
}

#' Validate ICD-10 Codes
#'
#' Basic format validation: ICD-10-CM codes start with a letter followed by
#' 2-6 alphanumeric characters.
#'
#' @param icd10_codes Character vector of ICD-10-CM codes
#' @return List with valid_codes, invalid_codes, n_valid, n_invalid
#' @export
#'
#' @examples
#' result <- validate_icd10_codes(c("B20", "Z21", "123", "B200"))
#' result$n_valid
#' result$invalid_codes
validate_icd10_codes <- function(icd10_codes) {
  cleaned <- trimws(as.character(icd10_codes))

  # ICD-10-CM: letter + 2-6 alphanumeric
  valid_idx <- grepl("^[A-Z][0-9A-Z]{2,6}$", cleaned)

  results <- list(
    valid_codes = cleaned[valid_idx],
    invalid_codes = cleaned[!valid_idx],
    n_valid = sum(valid_idx),
    n_invalid = sum(!valid_idx)
  )

  if (results$n_invalid > 0) {
    warning("Found ", results$n_invalid, " invalid ICD-10 code(s): ",
            paste(head(results$invalid_codes, 5), collapse = ", "),
            if (results$n_invalid > 5) "..." else "")
  }
  return(results)
}

# =============================================================================
# Flag Building Functions
# =============================================================================

# Reject ambiguous specifications before iterating by name. R's [[name]]
# otherwise selects only the first duplicate, and names(list(value)) is NULL.
.validate_flag_spec_names <- function(spec, argument, allow_empty = TRUE) {
  if (!is.list(spec) || (length(spec) == 0L && !allow_empty) ||
      (length(spec) > 0L && is.null(names(spec)))) {
    stop(argument, " must be a named list", call. = FALSE)
  }
  if (length(spec) == 0L) return(invisible(NULL))
  flags <- names(spec)
  if (anyNA(flags) || any(!nzchar(trimws(flags))) || anyDuplicated(flags)) {
    stop(argument, " names must be unique, non-missing and nonblank", call. = FALSE)
  }
  invisible(NULL)
}

#' Build Flags from CCS Specifications
#'
#' Converts CCS codes, labels, or direct ICD codes into flag specifications
#' suitable for passing to [flag_nis()]. Accepts flexible input: numeric CCS
#' category codes, label strings (partial match), or direct ICD code vectors.
#'
#' @param ccs_spec Named list where:
#'   - Names are unique, non-missing, nonblank flag column names
#'   - Values can be: numeric (CCS code), character length 1 (CCS label),
#'     or character vector length > 1 (direct ICD codes)
#' @param version "icd9" or "icd10"
#' @param validate Logical, validate ICD codes (default TRUE)
#' @return Named list of character vectors suitable for flag_nis()
#' @export
#'
#' @examples
#' \donttest{
#' # Build ICD-9 flags from CCS category codes
#' flags_9 <- build_ccs_flags(
#'   list(HIV = 5, TB = 1),
#'   version = "icd9"
#' )
#'
#' # Build ICD-10 flags from CCSR labels
#' flags_10 <- build_ccs_flags(
#'   list(HIV = "HIV disease"),
#'   version = "icd10"
#' )
#' }
build_ccs_flags <- function(ccs_spec,
                             version = c("icd9", "icd10"),
                             validate = TRUE) {
  version <- match.arg(version)

  .validate_flag_spec_names(ccs_spec, "ccs_spec", allow_empty = FALSE)

  ccs_to_icd <- if (version == "icd9") ccs_to_icd9 else ccsr_to_icd10
  validate_fn <- if (version == "icd9") validate_icd9_codes else validate_icd10_codes

  flag_list <- list()

  for (flag_name in names(ccs_spec)) {
    spec_value <- ccs_spec[[flag_name]]

    if (is.numeric(spec_value)) {
      # CCS category code(s) -- convert to string for lookup
      icd_codes <- ccs_to_icd(spec_value)
    } else if (is.character(spec_value) && length(spec_value) == 1) {
      # CCS/CCSR label string
      lookup_version <- if (version == "icd9") "ccs" else "ccsr"
      ccs_codes <- label_to_ccs(spec_value, version = lookup_version)
      if (length(ccs_codes) == 0) {
        warning("Skipping flag '", flag_name, "': no category found")
        next
      }
      icd_codes <- ccs_to_icd(ccs_codes)
    } else if (is.character(spec_value)) {
      # Direct ICD codes
      icd_codes <- spec_value
    } else {
      stop("Invalid type for flag '", flag_name, "'")
    }

    if (validate && length(icd_codes) > 0) {
      validation <- validate_fn(icd_codes)
      icd_codes <- validation$valid_codes
    }

    if (length(icd_codes) > 0) {
      flag_list[[flag_name]] <- icd_codes
    }
  }

  message("Created ", length(flag_list), " flag(s) for ", version)
  return(flag_list)
}

#' Merge Multiple Flag Specifications
#'
#' Combines multiple named lists of ICD code vectors into a single flag
#' specification. When the same flag name appears in multiple inputs,
#' code vectors are unioned by default.
#'
#' @param ... Named lists of flag specifications to merge. Names within each
#'   list must be unique, non-missing and nonblank. Overlap between lists is
#'   controlled by \code{allow_overlap}.
#' @param allow_overlap Logical, allow same flag name in multiple inputs
#'   (default TRUE; codes are unioned). If FALSE, duplicate names cause an error.
#' @return Combined named list of ICD code vectors
#' @export
#'
#' @examples
#' flags_a <- list(HIV = c("042", "V08"), TB = c("01190"))
#' flags_b <- list(HIV = c("07953"), Sepsis = c("0380"))
#' merged <- merge_flag_specs(flags_a, flags_b)
#' names(merged)
#' length(merged$HIV)  # union of both HIV code sets
merge_flag_specs <- function(..., allow_overlap = TRUE) {
  spec_list <- list(...)
  if (length(spec_list) == 0) return(list())
  for (i in seq_along(spec_list)) {
    .validate_flag_spec_names(spec_list[[i]], paste0("Specification ", i))
  }

  merged <- list()
  for (spec in spec_list) {
    for (flag_name in names(spec)) {
      if (flag_name %in% names(merged)) {
        if (!allow_overlap) stop("Duplicate flag: ", flag_name)
        merged[[flag_name]] <- unique(c(merged[[flag_name]], spec[[flag_name]]))
      } else {
        merged[[flag_name]] <- spec[[flag_name]]
      }
    }
  }
  return(merged)
}

# =============================================================================
# CCS/CCSR -> ICD Resolution
# =============================================================================

#' Resolve CCS/CCSR Codes to ICD Codes
#'
#' Unified interface for converting CCS category codes to ICD-9-CM codes and
#' CCSR category codes to ICD-10-CM codes.
#'
#' @param ccs_codes Named list where names are flag names and values are
#'   numeric CCS category codes. Resolved to ICD-9 codes via \code{ccs_to_icd9()}.
#'   Names must be unique, non-missing and nonblank.
#' @param ccsr_codes Named list where names are flag names and values are
#'   character CCSR category codes. Resolved to ICD-10 codes via \code{ccsr_to_icd10()}.
#'   Names must be unique, non-missing and nonblank.
#' @param exclude_icd9 Named list where names are flag names and values are
#'   ICD-9 codes to exclude after resolution. Optional. Names must be unique,
#'   non-missing and nonblank.
#' @param exclude_icd10 Named list where names are flag names and values are
#'   ICD-10 codes to exclude after resolution. Optional. Names must be unique,
#'   non-missing and nonblank.
#' @return List with \code{$dx_codes_9} and \code{$dx_codes_10} (named lists
#'   of ICD code vectors).
#' @export
#'
#' @examples
#' \donttest{
#' # Resolve CCS and CCSR codes simultaneously
#' codes <- resolve_ccs_codes(
#'   ccs_codes = list(HIV = 5),
#'   ccsr_codes = list(HIV = "INF006")
#' )
#' length(codes$dx_codes_9$HIV)
#' length(codes$dx_codes_10$HIV)
#' }
resolve_ccs_codes <- function(ccs_codes = NULL, ccsr_codes = NULL,
                               exclude_icd9 = NULL, exclude_icd10 = NULL) {
  specifications <- list(ccs_codes = ccs_codes, ccsr_codes = ccsr_codes,
                         exclude_icd9 = exclude_icd9, exclude_icd10 = exclude_icd10)
  for (argument in names(specifications)) {
    if (!is.null(specifications[[argument]])) {
      .validate_flag_spec_names(specifications[[argument]], argument)
    }
  }
  dx_codes_9 <- list()
  dx_codes_10 <- list()

  # Resolve CCS -> ICD-9
  if (!is.null(ccs_codes)) {
    for (flag_name in names(ccs_codes)) {
      icd9 <- ccs_to_icd9(ccs_codes[[flag_name]])

      # Apply exclusions
      if (!is.null(exclude_icd9) && flag_name %in% names(exclude_icd9)) {
        n_before <- length(icd9)
        icd9 <- setdiff(icd9, exclude_icd9[[flag_name]])
        n_excluded <- n_before - length(icd9)
        if (n_excluded > 0) {
          message("  Excluded ", n_excluded, " ICD-9 code(s) from '", flag_name, "'")
        }
      }

      if (length(icd9) > 0) {
        dx_codes_9[[flag_name]] <- icd9
        message("  CCS ", paste(ccs_codes[[flag_name]], collapse = ","),
                " -> ", length(icd9), " ICD-9 codes for '", flag_name, "'")
      } else {
        stop("CCS/CCSR codes for '", flag_name, "' resolved to zero ICD codes. ",
             "Check that the CCS/CCSR code numbers are correct.",
             call. = FALSE)
      }
    }
  }

  # Resolve CCSR -> ICD-10
  if (!is.null(ccsr_codes)) {
    for (flag_name in names(ccsr_codes)) {
      icd10 <- ccsr_to_icd10(ccsr_codes[[flag_name]])

      # Apply exclusions
      if (!is.null(exclude_icd10) && flag_name %in% names(exclude_icd10)) {
        n_before <- length(icd10)
        icd10 <- setdiff(icd10, exclude_icd10[[flag_name]])
        n_excluded <- n_before - length(icd10)
        if (n_excluded > 0) {
          message("  Excluded ", n_excluded, " ICD-10 code(s) from '", flag_name, "'")
        }
      }

      if (length(icd10) > 0) {
        dx_codes_10[[flag_name]] <- icd10
        message("  CCSR ", paste(ccsr_codes[[flag_name]], collapse = ","),
                " -> ", length(icd10), " ICD-10 codes for '", flag_name, "'")
      } else {
        stop("CCS/CCSR codes for '", flag_name, "' resolved to zero ICD codes. ",
             "Check that the CCS/CCSR code numbers are correct.",
             call. = FALSE)
      }
    }
  }

  list(dx_codes_9 = dx_codes_9, dx_codes_10 = dx_codes_10)
}


# =============================================================================
# ICD Code Validation with Reference Checking
# =============================================================================

#' Validate ICD Codes Against Reference Mappings
#'
#' Checks user-submitted ICD codes against the package's reference mappings
#' (CCS/CCSR lookups and ICD description files). For codes that don't match,
#' computes string distance to suggest closest valid codes and identifies
#' common errors (decimals, wrong ICD version, truncation).
#'
#' @param codes Character vector of ICD codes to validate
#' @param version Character. "icd9" or "icd10"
#'
#' @return A data.frame with columns:
#'   \describe{
#'     \item{submitted_code}{The original code as submitted}
#'     \item{valid}{Logical. TRUE if code was found in reference mappings}
#'     \item{closest_match}{Character. Nearest valid code by string distance (NA if valid)}
#'     \item{distance}{Integer. Levenshtein distance to closest match (NA if valid)}
#'     \item{suggestion}{Character. Human-readable suggestion for fixing the code}
#'   }
#'
#' @examples
#' \dontrun{
#' # Check ICD-10 codes
#' report <- validate_icd_codes(c("B20", "B200", "Z99"), version = "icd10")
#' print(report)
#'
#' # Check ICD-9 codes
#' report <- validate_icd_codes(c("042", "999"), version = "icd9")
#' }
#'
#' @export
validate_icd_codes <- function(codes, version = c("icd9", "icd10")) {
  version <- match.arg(version)

  if (length(codes) == 0) {
    return(data.frame(
      submitted_code = character(0), valid = logical(0),
      closest_match = character(0), distance = integer(0),
      suggestion = character(0), stringsAsFactors = FALSE
    ))
  }

  codes <- trimws(as.character(codes))

  # Load reference codes from the package lookups
  if (version == "icd9") {
    lookup <- .load_ccs_icd9_lookup()
    ref_codes <- unique(unlist(lookup, use.names = FALSE))
    # Also try ICD-9 descriptions
    tryCatch({
      desc <- .load_icd9_descriptions()
      ref_codes <- unique(c(ref_codes, names(desc)))
    }, error = function(e) NULL)
    other_version_name <- "ICD-10"
    other_lookup <- tryCatch(.load_ccsr_icd10_lookup(), error = function(e) NULL)
    other_ref <- if (!is.null(other_lookup)) unique(unlist(other_lookup, use.names = FALSE)) else character(0)
  } else {
    lookup <- .load_ccsr_icd10_lookup()
    ref_codes <- unique(unlist(lookup, use.names = FALSE))
    tryCatch({
      desc <- .load_icd10_descriptions()
      ref_codes <- unique(c(ref_codes, names(desc)))
    }, error = function(e) NULL)
    other_version_name <- "ICD-9"
    other_lookup <- tryCatch(.load_ccs_icd9_lookup(), error = function(e) NULL)
    other_ref <- if (!is.null(other_lookup)) unique(unlist(other_lookup, use.names = FALSE)) else character(0)
  }

  results <- lapply(codes, function(code) {
    # Check exact match
    if (code %in% ref_codes) {
      return(data.frame(
        submitted_code = code, valid = TRUE,
        closest_match = NA_character_, distance = NA_integer_,
        suggestion = NA_character_, stringsAsFactors = FALSE
      ))
    }

    # Check without decimal
    no_decimal <- gsub("\\.", "", code)
    if (no_decimal != code && no_decimal %in% ref_codes) {
      return(data.frame(
        submitted_code = code, valid = FALSE,
        closest_match = no_decimal, distance = 1L,
        suggestion = paste0("Remove decimal: '", no_decimal, "'"),
        stringsAsFactors = FALSE
      ))
    }

    # Check if it's in the wrong ICD version
    if (code %in% other_ref || no_decimal %in% other_ref) {
      return(data.frame(
        submitted_code = code, valid = FALSE,
        closest_match = NA_character_, distance = NA_integer_,
        suggestion = paste0("This appears to be an ", other_version_name,
                           " code, not ", toupper(version)),
        stringsAsFactors = FALSE
      ))
    }

    # Find closest match by Levenshtein distance
    # Sample ref codes for performance if there are many
    search_codes <- if (length(ref_codes) > 5000) {
      # Narrow by first character
      prefix_match <- ref_codes[substr(ref_codes, 1, 1) == substr(code, 1, 1)]
      if (length(prefix_match) > 0) prefix_match else head(ref_codes, 5000)
    } else {
      ref_codes
    }

    if (length(search_codes) > 0) {
      distances <- utils::adist(code, search_codes)[1, ]
      min_idx <- which.min(distances)
      closest <- search_codes[min_idx]
      dist_val <- distances[min_idx]

      suggestion <- if (dist_val <= 2) {
        paste0("Did you mean '", closest, "'?")
      } else if (nchar(code) < 3) {
        "Code appears truncated"
      } else {
        paste0("Closest match: '", closest, "' (distance: ", dist_val, ")")
      }
    } else {
      closest <- NA_character_
      dist_val <- NA_integer_
      suggestion <- "No reference codes available for comparison"
    }

    data.frame(
      submitted_code = code, valid = FALSE,
      closest_match = closest, distance = as.integer(dist_val),
      suggestion = suggestion, stringsAsFactors = FALSE
    )
  })

  do.call(rbind, results)
}
