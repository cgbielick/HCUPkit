# =============================================================================
# AHRQ Prevention Quality Indicator (PQI) flagging for NIS discharges
# =============================================================================
# Implements the AHRQ PQI suite (v6.0 ICD-9-CM, v2025 ICD-10-CM) as a set of
# per-discharge flag columns. Era-aware: ICD-9 logic for 2012 through 2015Q3,
# ICD-10 logic for 2015Q4 onward. Detected via I10_DX1 column presence,
# matching the existing flag_nis() era-detection pattern in nis_proc_helpers.R.
#
# Ground-truth provenance:
#   - ICD-10 era: AHRQ PQI v2025 SAS source at PQI_AREA_FORMATS.SAS,
#     PQI_AREA_MEASURES.SAS, PQI_AREA_OBSERVED.SAS, PQI_AREA_RISKADJ.SAS,
#     and PQI_Dx_Pr_Macros_v2025.SAS.
#   - ICD-9 era: AHRQ PQI v6.0 SAS source at PQI_ALL_FORMATS.sas and
#     PQI_ALL_MEASURES.SAS.
#
# Era discontinuity to be aware of: AHRQ v2025 $ACDIAUD (PQI 14 Uncontrolled
# Diabetes numerator) contains 6 ICD-10 codes (DM types 1, 2, 13 with both
# hyperglycemia AND ketoacidosis); AHRQ v6.0 $ACDIAUD contains 2 ICD-9 codes
# (diabetic with hyperglycemia only). Empirical consequence in NIS 2012-2022:
# mean PQI 14 rate is 3.68x higher in the ICD-10 era. This is NOT smoothed
# away; it is a real codebook expansion that downstream analysis must address.
# =============================================================================

#' List available AHRQ Prevention Quality Indicators
#'
#' Returns the per-indicator metadata for the 10 individual AHRQ Prevention
#' Quality Indicators (PQIs) that are active in the v2025 (ICD-10-CM) and
#' v6.0 (ICD-9-CM) AHRQ QI software. PQI 02 (perforated appendix) and
#' PQI 09 (low birth weight) are excluded — both retired or out of scope.
#' PQI 10 (dehydration) is excluded — retired in v2025.
#'
#' @return A data frame with one row per active indicator. Columns:
#'   \describe{
#'     \item{pqi_num}{Indicator number (integer).}
#'     \item{pqi_name}{Human-readable indicator name.}
#'     \item{age_min, age_max}{Eligibility age window.}
#'     \item{dx_position}{"principal" or "any" — where the numerator dx must
#'       appear. PQI 16 is the only "any"-position indicator.}
#'     \item{in_composite}{Comma-separated list of composite PQIs this
#'       indicator contributes to (90, 91, 92, 93).}
#'     \item{numerator_blocks}{Comma-separated list of AHRQ format-block names
#'       that define the numerator (e.g., "ACDIASD" for PQI 01).}
#'     \item{exclusion_dx_blocks}{Comma-separated AHRQ format-block names
#'       whose any-position diagnosis match excludes the discharge.}
#'     \item{exclusion_pr_blocks}{Comma-separated AHRQ format-block names
#'       whose procedure-position match excludes the discharge.}
#'   }
#'
#' @details
#' The indicator metadata is derived directly from the official AHRQ v2025 SAS
#' source code (\code{PQI_AREA_FORMATS.SAS} and \code{PQI_AREA_MEASURES.SAS}).
#' The ICD-9-CM code lists for each format block are derived from the official
#' AHRQ v6.0 SAS source code (\code{PQI_ALL_FORMATS.sas} and
#' \code{PQI_ALL_MEASURES.SAS}). Format-block code lists
#' themselves are stored as internal package data in
#' \code{inst/extdata/ahrq_pqi/pqi_formats_icd10.rds} and
#' \code{pqi_formats_icd9.rds}.
#'
#' @examples
#' \dontrun{
#' # See all 10 indicators
#' list_pqi_indicators()
#'
#' # Indicators with no exclusion blocks (simplest to flag)
#' df <- list_pqi_indicators()
#' df[df$exclusion_dx_blocks == "" & df$exclusion_pr_blocks == "", ]
#' }
#'
#' @seealso \code{\link{flag_nis}} with \code{conditions = "PQI"} for the
#'   production entry point that applies PQI flagging during Stage 1 parquet
#'   creation.
#' @export
list_pqi_indicators <- function() {
  if (!exists("pqi_indicator_map", envir = asNamespace("HCUPkit"))) {
    # Development fallback when not installed
    p <- file.path("data", "pqi_indicator_map.rda")
    if (file.exists(p)) {
      e <- new.env()
      load(p, envir = e)
      return(e$pqi_indicator_map)
    }
    stop("pqi_indicator_map not found")
  }
  get("pqi_indicator_map", envir = asNamespace("HCUPkit"))
}


# Internal: load the per-era AHRQ format-block lookup table.
# Each lookup is a named list: format-block name (e.g., "ACDIASD") -> character
# vector of ICD codes.
.load_pqi_formats <- function(era) {
  if (!era %in% c("ICD-9", "ICD-10")) {
    stop("era must be 'ICD-9' or 'ICD-10' (got: ", era, ")")
  }
  fn <- if (era == "ICD-10") "pqi_formats_icd10.rds" else "pqi_formats_icd9.rds"
  p <- system.file("extdata", "ahrq_pqi", fn, package = "HCUPkit")
  if (p == "" || !file.exists(p)) {
    # Development fallback
    p <- file.path("inst", "extdata", "ahrq_pqi", fn)
    if (!file.exists(p)) {
      p <- file.path("HCUPkit", "inst", "extdata", "ahrq_pqi", fn)
    }
  }
  if (!file.exists(p)) stop("PQI formats file not found: ", fn)
  readRDS(p)
}


# Internal: normalize a block-name input into a character vector. The
# pqi_indicator_map's numerator_blocks / exclusion_dx_blocks / exclusion_pr_blocks
# columns are list-columns where each cell is already a character vector
# (possibly empty), so this is largely identity-with-filtering.
.parse_blocks <- function(s) {
  if (is.null(s)) return(character(0))
  if (length(s) == 0) return(character(0))
  s <- as.character(s)
  s <- s[!is.na(s) & nzchar(s)]
  if (length(s) == 0) return(character(0))
  trimws(s)
}


# Internal: get dx column names for the given era from a data.table.
# Mirrors the existing flag_nis() era-detection pattern.
.get_dx_cols <- function(d, era) {
  if (era == "ICD-10") {
    grep("^I10_DX\\d+$", names(d), value = TRUE)
  } else {
    grep("^DX\\d+$", names(d), value = TRUE)
  }
}

# Internal: get procedure column names for the given era from a data.table.
.get_pr_cols <- function(d, era) {
  if (era == "ICD-10") {
    grep("^I10_PR\\d+$", names(d), value = TRUE)
  } else {
    grep("^PR\\d+$", names(d), value = TRUE)
  }
}

# Internal: get the principal-diagnosis column name for the given era.
.get_principal_dx_col <- function(era) {
  if (era == "ICD-10") "I10_DX1" else "DX1"
}


# Internal: in-place binary any-position match. Behaves like flag_codes() with
# flag_type = "binary" but uses data.table set() semantics so the caller's
# data.table is updated in place (avoiding the base-R [[<- copy-on-modify
# behavior that requires callers to reassign the return value).
#
# The matching logic is identical to flag_codes() at nis_proc_helpers.R:240
# (Reduce("|", lapply(cols, function(c) d[[c]] %in% codes))) — only the
# write-back idiom differs.
.pqi_flag_any_pos <- function(d, target_cols, code_vector, flag_name) {
  valid_cols <- intersect(target_cols, names(d))
  if (length(valid_cols) == 0L || length(code_vector) == 0L) {
    data.table::set(d, j = flag_name, value = 0L)
    return(invisible(d))
  }
  match_found <- Reduce("|", lapply(valid_cols, function(col) {
    d[[col]] %in% code_vector
  }))
  data.table::set(d, j = flag_name, value = as.integer(match_found))
  invisible(d)
}


#' Apply AHRQ PQI universal exclusions
#'
#' Adds per-discharge universal exclusion flags to a NIS data.table per the
#' AHRQ PQI specification. Universal exclusions are applied era-awarely:
#'
#' \itemize{
#'   \item ICD-10 era (v2025): transfer, missing demog/dx/dqtr/year,
#'     \code{DRG == 999}, age < 18 (except obstetric per AHRQ), and a
#'     universal obstetric exclusion against \code{$MDC14PRINDX} (principal
#'     dx in the AHRQ obstetric format block).
#'   \item ICD-9 era (v6.0): transfer, missing demog, \code{DRG == 999},
#'     age < 18. No universal obstetric exclusion is applied in v6.0, which
#'     applies obstetric exclusion only at PQI 16 (and the retired PQI 02) via
#'     a direct \code{MDC == 14} check on the NIS administrative variable rather
#'     than a code-list match (\code{PQI_ALL_MEASURES.SAS}).
#' }
#'
#' @param d A data.table with NIS discharge data including AGE, FEMALE, DRG,
#'   YEAR, DQTR, the principal diagnosis column for the era (I10_DX1 or DX1),
#'   and TRAN_IN.
#' @param era Either "ICD-10" or "ICD-9".
#' @param lookup The era-appropriate format-block lookup (output of
#'   \code{.load_pqi_formats()}). Only \code{$MDC14PRINDX} is read for ICD-10.
#'
#' @return The same data.table, modified in place, with new logical columns:
#'   \code{excl_transfer}, \code{excl_missing_demog}, \code{excl_drg_invalid},
#'   \code{excl_age_under_18}, \code{excl_obstetric}, \code{excl_universal_any}.
#'   \code{excl_obstetric} is FALSE for all rows in the ICD-9 era; see above.
#'
#' @keywords internal
apply_pqi_universal_exclusions <- function(d, era, lookup) {
  if (!inherits(d, "data.table")) stop("d must be a data.table")
  principal_dx <- .get_principal_dx_col(era)
  if (!principal_dx %in% names(d)) {
    stop("principal dx column '", principal_dx, "' not found in d")
  }

  # 1. Transfer exclusion (NIS uses TRAN_IN; AHRQ's ASOURCE/POINTOFORIGINUB04
  #    are SID-only). TRAN_IN %in% c(1, 2) = transfer from acute or non-acute.
  d[, excl_transfer := !is.na(get("TRAN_IN")) & get("TRAN_IN") %in% c(1L, 2L)]

  # 2. Missing/invalid demog or dx/dqtr/year (NA-safe).
  d[, excl_missing_demog := is.na(get("FEMALE")) |
       is.na(get("AGE")) | get("AGE") < 0 |
       is.na(get(principal_dx)) |
       is.na(get("DQTR")) | is.na(get("YEAR"))]

  # 3. DRG invalid.
  d[, excl_drg_invalid := !is.na(get("DRG")) & get("DRG") == 999L]

  # 4. Age < 18 (except obstetric — see below).
  d[, excl_age_under_18 := !is.na(get("AGE")) & get("AGE") < 18L]

  # 5. Obstetric exclusion. Era-branched per AHRQ design:
  #    - ICD-10 v2025 applies $MDC14PRINDX universally against principal dx.
  #    - ICD-9 v6.0 has no universal obstetric exclusion; this returns FALSE.
  if (era == "ICD-10" && "MDC14PRINDX" %in% names(lookup)) {
    mdc14_codes <- lookup[["MDC14PRINDX"]]
    d[, excl_obstetric := !is.na(get(principal_dx)) &
         !is.na(get("AGE")) & get("AGE") >= 18L &
         get(principal_dx) %in% mdc14_codes]
  } else {
    # ICD-9 era: no universal obstetric exclusion (applied at PQI 16 only).
    d[, excl_obstetric := FALSE]
  }

  # Aggregate: any universal exclusion fires.
  d[, excl_universal_any :=
       excl_transfer | excl_missing_demog | excl_drg_invalid |
       excl_age_under_18 | excl_obstetric]

  invisible(d)
}


#' Compute AHRQ PQI flags for a NIS data.table
#'
#' Internal orchestration function. For each requested AHRQ Prevention
#' Quality Indicator, computes:
#' \itemize{
#'   \item per-indicator eligibility (\code{tapqNN_eligible}) — TRUE if the
#'     discharge survives universal exclusions, falls in the indicator's age
#'     window, and is not caught by any PQI-specific exclusion block.
#'   \item per-indicator numerator (\code{tapqNN}) — TRUE if eligible AND
#'     the numerator-defining diagnosis (or, for PQI 16, procedure) appears
#'     in the specified position.
#'   \item per-block exclusion flags (\code{excl_<BLOCK>}) — TRUE if any
#'     diagnosis in the appropriate position matches the block. Suppressible
#'     via \code{pqi_exclusion_overrides}.
#'   \item per-block detection flags (\code{excl_<BLOCK>_detected}, audit
#'     trail) — always TRUE if a match was found, regardless of override.
#'     Only written when \code{include_intermediate_flags = TRUE}.
#' }
#'
#' The function is era-aware (column-presence detection of I10_DX1) and
#' calls the internal \code{flag_codes()} primitive for all code-list
#' matching, mirroring the existing flag_nis() chunk-processing pattern.
#'
#' @param d A data.table with NIS discharge data. Must include the universal-
#'   exclusion input columns (AGE, FEMALE, DRG, DQTR, YEAR, TRAN_IN), all
#'   diagnosis columns for the era (DX1..DXn or I10_DX1..I10_DXn), and all
#'   procedure columns for the era (PR1..PRn or I10_PR1..I10_PRn). For PQI 16
#'   procedure-position matching, procedure columns are required.
#' @param indicators Integer vector of PQI numbers to flag. Defaults to all
#'   active indicators (1, 3, 5, 7, 8, 11, 12, 14, 15, 16).
#' @param pqi_exclusion_overrides Character vector of AHRQ format-block names
#'   whose exclusion flag is forced to FALSE (the detection flag is still
#'   computed). Use \code{c("IMMUNID")} to suppress the immunocompromised
#'   exclusion for PQI 11 and PQI 12 — the canonical use case for studies
#'   in HIV populations.
#' @param include_intermediate_flags If TRUE, retains the \code{*_detected}
#'   audit columns and other intermediate columns in the output. Default FALSE.
#'
#' @return The same data.table, modified in place, with new columns added.
#'
#' @keywords internal
compute_pqi_flags <- function(d,
                              indicators = NULL,
                              pqi_exclusion_overrides = character(0),
                              include_intermediate_flags = FALSE) {
  # Coerce to data.table if needed (in-place class change). This makes the
  # function callable from flag_nis(), which produces a tibble/data.frame
  # via dplyr::bind_rows() and is then expected to behave as a data.table
  # for downstream lean-file extraction.
  if (!inherits(d, "data.table")) {
    if (!is.data.frame(d)) stop("d must be a data.frame or data.table")
    data.table::setDT(d)
  }

  # Era detection: mirrors existing flag_nis pattern (column presence).
  era <- if ("I10_DX1" %in% names(d)) "ICD-10" else "ICD-9"

  # Load era-appropriate format-block lookup.
  lookup <- .load_pqi_formats(era)

  # Load indicator map (exported package data).
  imap <- list_pqi_indicators()

  if (is.null(indicators)) {
    indicators <- imap$pqi_num
  }
  invalid <- setdiff(indicators, imap$pqi_num)
  if (length(invalid)) {
    stop("Unknown PQI indicator(s): ", paste(invalid, collapse = ", "))
  }

  # Apply universal exclusions (era-branched).
  apply_pqi_universal_exclusions(d, era, lookup)

  dx_cols  <- .get_dx_cols(d, era)
  pr_cols  <- .get_pr_cols(d, era)
  pdx_col  <- .get_principal_dx_col(era)

  # Identify all distinct exclusion blocks referenced across requested indicators.
  excl_dx_blocks <- unique(unlist(lapply(
    imap$exclusion_dx_blocks[imap$pqi_num %in% indicators],
    .parse_blocks)))
  excl_pr_blocks <- unique(unlist(lapply(
    imap$exclusion_pr_blocks[imap$pqi_num %in% indicators],
    .parse_blocks)))

  # Compute per-block any-position-dx exclusion flags.
  # We call flag_codes() once per block. The block name is the flag column
  # name (which we then prefix with "excl_" below for clarity).
  for (blk in excl_dx_blocks) {
    if (!blk %in% names(lookup)) {
      warning("Exclusion dx block '", blk, "' not in ", era, " lookup; skipping")
      next
    }
    codes <- lookup[[blk]]
    tmp_col <- paste0("_excl_dx_", blk)
    if (length(dx_cols) == 0) {
      d[, (tmp_col) := FALSE]
      next
    }
    .pqi_flag_any_pos(d, dx_cols, codes, tmp_col)
    # Promote to named flag
    detected_col <- paste0("excl_", blk, "_detected")
    final_col    <- paste0("excl_", blk)
    d[, (detected_col) := as.logical(get(tmp_col))]
    if (blk %in% pqi_exclusion_overrides) {
      d[, (final_col) := FALSE]
    } else {
      d[, (final_col) := get(detected_col)]
    }
    d[, (tmp_col) := NULL]
  }

  # Compute per-block procedure-position exclusion flags.
  for (blk in excl_pr_blocks) {
    if (!blk %in% names(lookup)) {
      warning("Exclusion pr block '", blk, "' not in ", era, " lookup; skipping")
      next
    }
    codes <- lookup[[blk]]
    tmp_col <- paste0("_excl_pr_", blk)
    if (length(pr_cols) == 0) {
      d[, (tmp_col) := FALSE]
      next
    }
    .pqi_flag_any_pos(d, pr_cols, codes, tmp_col)
    detected_col <- paste0("excl_", blk, "_detected")
    final_col    <- paste0("excl_", blk)
    # If the same block name appears as both dx and pr (rare), prefer the
    # dx detection that was already computed; otherwise create new columns.
    if (!detected_col %in% names(d)) {
      d[, (detected_col) := as.logical(get(tmp_col))]
    } else {
      d[, (detected_col) := get(detected_col) | as.logical(get(tmp_col))]
    }
    if (blk %in% pqi_exclusion_overrides) {
      d[, (final_col) := FALSE]
    } else {
      d[, (final_col) := get(detected_col)]
    }
    d[, (tmp_col) := NULL]
  }

  # Flag each requested PQI.
  for (pqi_num in indicators) {
    imap_row <- imap[imap$pqi_num == pqi_num, ]
    if (nrow(imap_row) != 1L) stop("indicator map row missing for PQI ", pqi_num)

    pqi_col   <- sprintf("tapq%02d", pqi_num)
    elig_col  <- sprintf("%s_eligible", pqi_col)
    age_min   <- imap_row$age_min
    age_max   <- imap_row$age_max
    age_ok    <- !is.na(d$AGE) & d$AGE >= age_min &
                  (is.na(age_max) | d$AGE <= age_max)

    # Per-indicator exclusion flags. List-columns: extract via [[1]].
    dx_excl_for_indicator <- .parse_blocks(imap_row$exclusion_dx_blocks[[1]])
    pr_excl_for_indicator <- .parse_blocks(imap_row$exclusion_pr_blocks[[1]])

    excl_indicator <- rep(FALSE, nrow(d))
    for (b in dx_excl_for_indicator) {
      col <- paste0("excl_", b)
      if (col %in% names(d)) excl_indicator <- excl_indicator | d[[col]]
    }
    for (b in pr_excl_for_indicator) {
      col <- paste0("excl_", b)
      if (col %in% names(d)) excl_indicator <- excl_indicator | d[[col]]
    }

    # PQI 16 ICD-9 era: additional obstetric exclusion via NIS MDC == 14
    # (v6.0 applies this only at PQI 16). MDC14PRINDX is not a v6.0 format
    # block; the check is on the administrative MDC column.
    if (pqi_num == 16L && era == "ICD-9" && "MDC" %in% names(d)) {
      excl_indicator <- excl_indicator | (!is.na(d$MDC) & d$MDC == 14L)
    }

    # Per-indicator eligibility.
    d[, (elig_col) := !excl_universal_any & age_ok & !excl_indicator]

    # Numerator match. Position rule per imap_row$dx_position:
    #   "principal" -> match against principal dx only (DX1 / I10_DX1)
    #   "any"       -> PQI 16: procedure-position match for ACSLEAP AND
    #                  any-position dx match for ACSLEAD (both required).
    num_blocks_dx <- .parse_blocks(imap_row$numerator_blocks[[1]])
    if (imap_row$dx_position == "principal") {
      # Union of all numerator dx blocks (e.g., PQI 05 = ACCOPDD OR ACSASTD).
      num_codes <- unlist(lookup[num_blocks_dx], use.names = FALSE)
      in_num <- !is.na(d[[pdx_col]]) & d[[pdx_col]] %in% num_codes
    } else if (imap_row$dx_position == "any") {
      # PQI 16: numerator_blocks contains both a procedure block (ACSLEAP)
      # and a dx block (ACSLEAD). Procedure match is on any pr position;
      # dx match is on any dx position. Both must fire.
      proc_blk <- intersect(num_blocks_dx, names(lookup))
      proc_blk <- proc_blk[sapply(proc_blk, function(b) {
        codes <- lookup[[b]]
        # Heuristic: ICD-10-PCS codes are 7-char; ACSLEAP entries look like
        # procedure codes. We instead use the block-name convention: blocks
        # named *EAP/*RIP are procedure blocks.
        grepl("EAP$|RIP$", b)
      })]
      dx_blk <- setdiff(num_blocks_dx, proc_blk)

      proc_codes <- unlist(lookup[proc_blk], use.names = FALSE)
      dx_codes   <- unlist(lookup[dx_blk],   use.names = FALSE)

      if (length(pr_cols) == 0 || length(proc_codes) == 0) {
        in_num <- rep(FALSE, nrow(d))
      } else {
        # Any-position procedure match.
        tmp_proc <- "_pqi16_proc_match"
        .pqi_flag_any_pos(d, pr_cols, proc_codes, tmp_proc)
        # Any-position dx match.
        tmp_dx <- "_pqi16_dx_match"
        if (length(dx_cols) == 0 || length(dx_codes) == 0) {
          d[, (tmp_dx) := 0L]
        } else {
          .pqi_flag_any_pos(d, dx_cols, dx_codes, tmp_dx)
        }
        in_num <- as.logical(d[[tmp_proc]]) & as.logical(d[[tmp_dx]])
        d[, (tmp_proc) := NULL]
        d[, (tmp_dx)   := NULL]
      }
    } else {
      stop("unknown dx_position '", imap_row$dx_position, "' for PQI ", pqi_num)
    }

    d[, (pqi_col) := get(elig_col) & in_num]
  }

  # Drop intermediate columns unless caller asks for them.
  if (!include_intermediate_flags) {
    detected_cols <- grep("_detected$", names(d), value = TRUE)
    if (length(detected_cols)) d[, (detected_cols) := NULL]
  }

  invisible(d)
}
