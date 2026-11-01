# =============================================================================
# Package Initialization and Memoization Cache
#
# Sets up session-scoped memoization for pure lookup functions to eliminate
# redundant disk I/O. Cache is automatically cleared on package reload or
# R session restart.
# =============================================================================

# Package-level cache environment for memoized functions
.hcup_cache <- new.env(parent = emptyenv())

.onLoad <- function(libname, pkgname) {
  # Create memoise cache (session-scoped, auto-cleared on restart)
  cache <- memoise::cache_memory()
  assign("cache", cache, envir = .hcup_cache)

  # Memoize CCS/CCSR lookup functions
  assign("ccs_to_icd9_memo",
         memoise::memoise(.load_ccs_icd9_lookup, cache = cache),
         envir = .hcup_cache)
  assign("ccsr_to_icd10_memo",
         memoise::memoise(.load_ccsr_icd10_lookup, cache = cache),
         envir = .hcup_cache)
  assign("ccs_icd9_labels_memo",
         memoise::memoise(.load_ccs_icd9_labels, cache = cache),
         envir = .hcup_cache)
  assign("ccsr_icd10_labels_memo",
         memoise::memoise(.load_ccsr_icd10_labels, cache = cache),
         envir = .hcup_cache)

  # Memoize ICD description loaders
  assign("icd9_descriptions_memo",
         memoise::memoise(.load_icd9_descriptions, cache = cache),
         envir = .hcup_cache)
  assign("icd10_descriptions_memo",
         memoise::memoise(.load_icd10_descriptions, cache = cache),
         envir = .hcup_cache)

  # Memoize Elixhauser lookup loading
  assign("elix_lookup_memo",
         memoise::memoise(.load_elix_lookup, cache = cache),
         envir = .hcup_cache)
  assign("cmr_lookup_memo",
         memoise::memoise(.load_cmr_lookup, cache = cache),
         envir = .hcup_cache)

  invisible()
}

#' Internal: Load Elixhauser Lookup (for memoization)
#'
#' @param icd_version "icd9" or "icd10"
#' @return data.frame with icd_code and comorbidity columns
#' @keywords internal
.load_elix_lookup <- function(icd_version) {
  lookup_filename <- paste0("elixhauser_", icd_version, "_lookup.rds")
  lookup_path <- system.file("extdata", lookup_filename, package = "HCUPkit")

  if (!file.exists(lookup_path) || lookup_path == "") {
    lookup_path <- file.path("inst/extdata", lookup_filename)
    if (!file.exists(lookup_path)) {
      lookup_path <- file.path("HCUPkit/inst/extdata", lookup_filename)
      if (!file.exists(lookup_path)) {
        stop(paste("Elixhauser", icd_version, "mappings not found."))
      }
    }
  }

  readRDS(lookup_path)
}

#' Internal: Load AHRQ CMR v2025.1 Lookup (for memoization)
#'
#' @return data.frame with icd_code, comorbidity, poa_neutral, and comfmt_value
#'   columns plus AHRQ v2025.1 metadata attributes
#' @keywords internal
#' @noRd
.load_cmr_lookup <- function() {
  lookup_filename <- "cmr_v2025_lookup.rds"
  lookup_path <- system.file("extdata", lookup_filename, package = "HCUPkit")

  if (!file.exists(lookup_path) || lookup_path == "") {
    lookup_path <- file.path("inst/extdata", lookup_filename)
    if (!file.exists(lookup_path)) {
      lookup_path <- file.path("HCUPkit/inst/extdata", lookup_filename)
      if (!file.exists(lookup_path)) {
        stop("AHRQ CMR v2025.1 mappings (cmr_v2025_lookup.rds) not found.")
      }
    }
  }

  readRDS(lookup_path)
}

.onAttach <- function(libname, pkgname) {
  packageStartupMessage(
    "HCUPkit: NIS records represent hospital discharges, not unique patients.\n",
    "A patient hospitalized multiple times appears as multiple records.\n",
    "Use survey procedures (create_survey_object) for valid national estimates."
  )
}

#' Clear HCUPkit Memoization Cache
#'
#' Clears all cached lookup data (CCS mappings, Elixhauser lookups, ICD
#' descriptions). Call this if reference data files have been updated
#' during the session.
#'
#' @return Invisible NULL
#' @export
#'
#' @examples
#' \dontrun{
#' # Clear all cached lookups
#' clear_hcup_cache()
#' }
clear_hcup_cache <- function() {
  # Clear memoise caches
  memo_names <- c("ccs_to_icd9_memo", "ccsr_to_icd10_memo",
                   "ccs_icd9_labels_memo", "ccsr_icd10_labels_memo",
                   "icd9_descriptions_memo", "icd10_descriptions_memo",
                   "elix_lookup_memo", "cmr_lookup_memo")

  for (nm in memo_names) {
    if (exists(nm, envir = .hcup_cache)) {
      memoise::forget(get(nm, envir = .hcup_cache))
    }
  }

  # Also clear the legacy environment cache in nis_flag_helpers.R
  if (exists(".hcup_env", envir = asNamespace("HCUPkit"))) {
    env <- get(".hcup_env", envir = asNamespace("HCUPkit"))
    rm(list = ls(env), envir = env)
  }

  message("HCUPkit cache cleared.")
  invisible(NULL)
}
