#' Retrieve HCUPkit External and Internal Validation Benchmarks
#'
#' Returns the machine-readable catalog of primary-source-grounded benchmarks
#' evaluating \pkg{HCUPkit} against official AHRQ reference publications, SAS
#' software specifications, pre-computed NIS grouper columns, and direct
#' \pkg{survey} package estimators.
#'
#' @param domain Optional character vector filtering by benchmark domain.
#'   Available domains include:
#'   \itemize{
#'     \item \code{"structural_and_survey_totals"}: Multi-year file record counts,
#'       hospital/stratum universe totals, and survey-weighted national discharge
#'       totals (2019--2022).
#'     \item \code{"nis_2021_continuous_elements"}: All 61 continuous/numeric
#'       data elements (\code{N}, \code{Min}, \code{Max}, \code{Mean},
#'       \code{Median}, \code{Sum}) across 6,666,752 discharges vs AHRQ
#'       \code{MaskedStats_NIS_2021_Core.PDF} (pages 1--4).
#'     \item \code{"nis_2021_univariate_moments"}: High-precision moments,
#'       SAS Definition 5 quantiles, and missing value counts for \code{AGE},
#'       \code{LOS}, \code{TOTCHG}, and \code{DISCWT} vs AHRQ
#'       \code{MaskedStats_NIS_2021_Core.PDF} (pages 68--75).
#'     \item \code{"nis_2021_categorical_distributions"}: All 1,036 category and
#'       missingness frequency cells across 28 categorical variables (including
#'       all 760+ \code{DRG_NoPOA} MS-DRGs and 26 \code{MDC_NoPOA} categories)
#'       vs AHRQ \code{MaskedStats_NIS_2021_Core.PDF} (pages 5--67).
#'     \item \code{"ascii_loader_and_stata_schemas"}: All 56 official AHRQ Stata
#'       \code{.Do} load programs (2011--2022) and cell-by-cell fixed-width ASCII
#'       ingestion benchmarks across 2019--2022 \code{Core}, \code{Hospital}, and
#'       \code{Severity} files.
#'     \item \code{"static_ahrq_crosswalks"}: Row-by-row and block-by-block
#'       verification of bundled CCS, DXCCSR v2026.1, Elixhauser Classic v3.7,
#'       van Walraven (2009), AHRQ CMR v2025.1, and AHRQ PQI v2025/v6.0 lookups.
#'     \item \code{"discharge_cmr_validation"}: Discharge-by-discharge agreement
#'       for all 20 POA-neutral \code{CMR_*} comorbidities across 2019--2022
#'       \code{DX_PR_GRPS} files.
#'     \item \code{"discharge_dxccsr_validation"}: Discharge-by-discharge
#'       agreement across all 543 \code{DXCCSR_*} categories in NIS 2022
#'       \code{DX_PR_GRPS}.
#'     \item \code{"discharge_ccs_icd9_validation"}: Slot-by-slot \code{DXCCS1..30}
#'       agreement across 2011--2015Q3 and per-category agreement across all 283
#'       ICD-9-CM CCS categories.
#'     \item \code{"pqi_and_survey_benchmarks"}: Full-sample 2022 NIS AHRQ PQI
#'       v2025 benchmarks, logical invariants, and differential \pkg{survey}
#'       estimator benchmarks.
#'   }
#' @param year Optional integer or character vector filtering by data/reference year.
#' @param status Optional character vector filtering by benchmark verdict
#'   (e.g., \code{"PASS"}, \code{"VERSION_DIFF"}).
#'
#' @return A \code{data.frame} containing individual benchmark comparisons with
#'   columns \code{domain}, \code{subdomain}, \code{year}, \code{metric_id},
#'   \code{metric_label}, \code{hcupkit_value}, \code{ahrq_reference_value},
#'   \code{abs_diff}, \code{agreement_pct}, \code{status}, \code{ahrq_source},
#'   and \code{notes}.
#' @export
#'
#' @examples
#' # Retrieve the full internal benchmark catalog
#' all_bm <- get_hcupkit_benchmarks()
#' nrow(all_bm)
#'
#' # Filter to NIS 2021 continuous element summary benchmarks
#' cont_bm <- get_hcupkit_benchmarks(domain = "nis_2021_continuous_elements")
#' head(cont_bm)
get_hcupkit_benchmarks <- function(domain = NULL, year = NULL, status = NULL) {
  catalog_path <- system.file(
    "extdata", "benchmarks", "hcupkit_benchmark_catalog.csv",
    package = "HCUPkit"
  )
  if (!file.exists(catalog_path) || catalog_path == "") {
    catalog_path <- file.path("inst", "extdata", "benchmarks", "hcupkit_benchmark_catalog.csv")
  }
  if (!file.exists(catalog_path)) {
    root_env <- Sys.getenv("HCUPKIT_ROOT", unset = "")
    if (nzchar(root_env)) {
      catalog_path <- file.path(root_env, "inst", "extdata", "benchmarks", "hcupkit_benchmark_catalog.csv")
    }
  }
  if (!file.exists(catalog_path)) {
    stop("HCUPkit benchmark catalog not found.")
  }

  df <- utils::read.csv(catalog_path, stringsAsFactors = FALSE)

  if (!is.null(domain)) {
    invalid_dom <- setdiff(domain, unique(df$domain))
    if (length(invalid_dom) > 0) {
      stop("Unknown benchmark domain(s): ", paste(invalid_dom, collapse = ", "),
           "\nAvailable domains: ", paste(unique(df$domain), collapse = ", "))
    }
    df <- df[df$domain %in% domain, , drop = FALSE]
  }

  if (!is.null(year)) {
    df <- df[as.character(df$year) %in% as.character(year), , drop = FALSE]
  }

  if (!is.null(status)) {
    df <- df[df$status %in% status, , drop = FALSE]
  }

  rownames(df) <- NULL
  df
}

#' Summarize HCUPkit Validation Benchmarks by Domain
#'
#' Aggregates the internal \pkg{HCUPkit} benchmark catalog either across all
#' 10 detailed internal validation domains (\code{view = "all"}) or into a
#' compact publication summary table (\code{view = "joss_summary"}).
#'
#' @param view Character. Either \code{"all"} (default, returning all 10
#'   detailed internal benchmark domains) or \code{"joss_summary"} (returning
#'   a compact rollup across major validation pillars).
#'
#' @return A \code{data.frame} summarizing benchmark counts, exact-match/pass
#'   counts, agreement rates, and authoritative AHRQ reference sources.
#' @export
#'
#' @examples
#' # Detailed internal summary across all 10 benchmark domains
#' summarize_hcupkit_benchmarks(view = "all")
#'
#' # Compact summary table for manuscript reporting
#' summarize_hcupkit_benchmarks(view = "joss_summary")
summarize_hcupkit_benchmarks <- function(view = c("all", "joss_summary")) {
  view <- match.arg(view)

  summary_path <- system.file(
    "extdata", "benchmarks", "hcupkit_benchmark_summary.csv",
    package = "HCUPkit"
  )
  if (!file.exists(summary_path) || summary_path == "") {
    summary_path <- file.path("inst", "extdata", "benchmarks", "hcupkit_benchmark_summary.csv")
  }
  if (!file.exists(summary_path)) {
    root_env <- Sys.getenv("HCUPKIT_ROOT", unset = "")
    if (nzchar(root_env)) {
      summary_path <- file.path(root_env, "inst", "extdata", "benchmarks", "hcupkit_benchmark_summary.csv")
    }
  }
  if (!file.exists(summary_path)) {
    stop("HCUPkit benchmark summary table not found.")
  }

  df <- utils::read.csv(summary_path, stringsAsFactors = FALSE)
  if (view == "all") {
    return(df)
  }

  # Compact JOSS rollup grouping the 10 detailed domains into 6 pillars
  pillar_map <- c(
    structural_and_survey_totals = "1. Multi-Year NIS Structure & Survey Totals (2019-2022)",
    nis_2021_continuous_elements = "2. NIS 2021 Core Continuous & Moment Summaries (N = 6.67M)",
    nis_2021_univariate_moments = "2. NIS 2021 Core Continuous & Moment Summaries (N = 6.67M)",
    nis_2021_categorical_distributions = "3. NIS 2021 Core Categorical & MS-DRG Distributions (N = 6.67M)",
    ascii_loader_and_stata_schemas = "4. Stata .Do Schemas (2011-2022) & Fixed-Width ASCII Ingestion",
    static_ahrq_crosswalks = "5. AHRQ Clinical Crosswalks & Discharge-Level Groupers (CCS, DXCCSR, CMR)",
    discharge_cmr_validation = "5. AHRQ Clinical Crosswalks & Discharge-Level Groupers (CCS, DXCCSR, CMR)",
    discharge_dxccsr_validation = "5. AHRQ Clinical Crosswalks & Discharge-Level Groupers (CCS, DXCCSR, CMR)",
    discharge_ccs_icd9_validation = "5. AHRQ Clinical Crosswalks & Discharge-Level Groupers (CCS, DXCCSR, CMR)",
    pqi_and_survey_benchmarks = "6. AHRQ PQI v2025 Benchmarks & Differential Survey Estimators"
  )

  df$pillar <- unname(pillar_map[df$domain])
  agg <- stats::aggregate(
    cbind(n_benchmarks, n_pass, n_version_diff, n_fail) ~ pillar,
    data = df,
    FUN = sum
  )
  agg$exact_pass_pct <- round(100 * agg$n_pass / agg$n_benchmarks, 2)
  agg$pass_or_vintage_explained_pct <- round(
    100 * (agg$n_pass + agg$n_version_diff) / agg$n_benchmarks, 2
  )
  agg <- agg[order(agg$pillar), , drop = FALSE]
  rownames(agg) <- NULL
  agg
}
