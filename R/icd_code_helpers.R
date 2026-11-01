#' ICD Code Helper Functions
#'
#' Helper functions for working with the ICD code library

#' Get Available Condition Names from Library
#'
#' Returns all condition names defined in the bundled [icd_code_library] dataset.
#' Each condition maps to ICD-9 and ICD-10 codes, CCS/CCSR categories, and
#' a description.
#'
#' @return Character vector of condition names
#' @export
#'
#' @examples
#' list_conditions()
list_conditions <- function() {
  names(icd_code_library)
}

#' Get Condition Details
#'
#' Retrieve full details for a specific condition from the [icd_code_library]
#' dataset, including ICD-9/ICD-10 codes, CCS/CCSR categories, and description.
#'
#' @param condition Character string naming the condition (see [list_conditions()])
#' @return List with components: \code{icd9}, \code{icd10}, \code{ccs},
#'   \code{ccsr}, and \code{description}
#' @export
#'
#' @examples
#' get_condition("HIV")
get_condition <- function(condition) {
  if (!condition %in% names(icd_code_library)) {
    stop("Condition '", condition, "' not found in library.\n",
         "Available conditions: ", paste(names(icd_code_library), collapse = ", "))
  }

  icd_code_library[[condition]]
}

#' Print Summary of ICD Code Library
#'
#' Displays a formatted summary table of all conditions in the
#' [icd_code_library] with ICD-9 and ICD-10 code counts and
#' CCS/CCSR category mappings.
#'
#' @return Invisible NULL (called for side effect of printing).
#' @export
#'
#' @examples
#' print_library_summary()
print_library_summary <- function() {
  cat("ICD Code Library Summary\n")
  cat(paste(rep("=", 80), collapse = ""), "\n\n")

  summary_data <- data.frame(
    Condition = character(),
    ICD9_Codes = integer(),
    ICD10_Codes = integer(),
    CCS = character(),
    CCSR = character(),
    stringsAsFactors = FALSE
  )

  for (name in names(icd_code_library)) {
    entry <- icd_code_library[[name]]
    summary_data <- rbind(summary_data, data.frame(
      Condition = name,
      ICD9_Codes = length(entry$icd9),
      ICD10_Codes = length(entry$icd10),
      CCS = if (is.null(entry$ccs)) "-" else paste(entry$ccs, collapse = ","),
      CCSR = if (is.null(entry$ccsr)) "-" else paste(entry$ccsr, collapse = ","),
      stringsAsFactors = FALSE
    ))
  }

  print(summary_data, row.names = FALSE)
  cat("\n", paste(rep("=", 80), collapse = ""), "\n")
  cat("Total conditions:", nrow(summary_data), "\n")
}
