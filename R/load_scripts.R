# Generated NIS Loading Functions
# Auto-generated wrappers for loading NIS data files
# Each function corresponds to a validated Stata .Do file

#' Load NIS 2022 Core Data
#'
#' Loads the 2022 NIS Core file from ASCII format and converts to FST format.
#' This function is a wrapper around \code{load_nis_data()} that automatically
#' references the validated Stata .Do file for 2022 Core data structure.
#'
#' @param asc_path Character string. Path to the NIS_2022_Core.ASC file.
#' @param output_dir Character string. Directory path where the output FST file
#'   will be saved.
#' @param verbose Logical. If TRUE (default), prints progress messages during
#'   data loading.
#'
#' @return A list containing:
#'   \item{data_path}{Path to the generated FST file}
#'   \item{metadata}{List with data information (year, file_type, variables, etc.)}
#'
#' @details
#' This function loads the 2022 NIS Core data file, which contains 127 variables
#' including patient demographics, ICD-10-CM diagnoses (I10_DX1 through I10_DX40),
#' ICD-10-PCS procedures (I10_PR1 through I10_PR25), DRG codes, and survey weights.
#'
#' The function:
#' \itemize{
#'   \item Reads fixed-width ASCII data using validated positions from the .Do file
#'   \item Applies variable labels from YAML schema
#'   \item Converts missing value codes to NA
#'   \item Saves output as FST format for fast loading
#' }
#'
#' Missing value codes are automatically recoded to NA based on the official
#' HCUP specifications (e.g., -99, -88, -66 for integer variables).
#'
#' @note
#' This is an auto-generated function created from the validated AHRQ Stata
#' loading program: \code{StataLoad_NIS_2022_Core.Do}
#'
#' @export
#'
#' @examples
#' \dontrun{
#' # Load 2022 Core data
#' result <- load_nis_2022_core(
#'   asc_path = "path/to/NIS_2022_Core.ASC",
#'   output_dir = "path/to/output"
#' )
#'
#' # Read the generated FST file
#' library(fst)
#' data <- read_fst(result$data_path)
#'
#' # Read the FST output
#' data <- fst::read_fst(result$data_path)
#' }
#'
#' @seealso [read_year_data()] for reading processed parquet files,
#'   [process_year()] for the processing pipeline
load_nis_2022_core <- function(asc_path, output_dir, verbose = TRUE) {
  # Input validation
  if (!file.exists(asc_path)) {
    stop("ASC file not found: ", asc_path,
         "\nPlease provide the full path to NIS_2022_Core.ASC")
  }

  if (!dir.exists(output_dir)) {
    stop("Output directory does not exist: ", output_dir,
         "\nPlease create the directory or provide a valid path")
  }

  # Get path to validated .Do file from package installation
  do_path <- system.file(
    "extdata/load_programs_stata/StataLoad_NIS_2022_Core.Do",
    package = "HCUPkit"
  )

  if (!file.exists(do_path)) {
    stop("Stata .Do file not found in package installation.\n",
         "Expected location: extdata/load_programs_stata/StataLoad_NIS_2022_Core.Do\n",
         "This may indicate a corrupted package installation. Try reinstalling HCUPkit.")
  }

  # Load data using validated core function
  result <- load_nis_data(
    do_path = do_path,
    asc_path = asc_path,
    output_dir = output_dir,
    file_type = "core",
    verbose = verbose
  )

  return(result)
}

#' Load NIS 2022 Hospital Data
#'
#' Loads the 2022 NIS Hospital file from ASCII format and converts to FST format.
#' This function is a wrapper around \code{load_nis_data()} that automatically
#' references the validated Stata .Do file for 2022 Hospital data structure.
#'
#' @param asc_path Character string. Path to the NIS_2022_Hospital.ASC file.
#' @param output_dir Character string. Directory path where the output FST file
#'   will be saved.
#' @param verbose Logical. If TRUE (default), prints progress messages during
#'   data loading.
#'
#' @return A list containing:
#'   \item{data_path}{Path to the generated FST file}
#'   \item{metadata}{List with data information (year, file_type, variables, etc.)}
#'
#' @details
#' This function loads the 2022 NIS Hospital data file, which contains 14 variables
#' including hospital identifiers, region, teaching status, bed size, ownership,
#' and other hospital characteristics.
#'
#' The function:
#' \itemize{
#'   \item Reads fixed-width ASCII data using validated positions from the .Do file
#'   \item Applies variable labels from YAML schema
#'   \item Converts missing value codes to NA
#'   \item Saves output as FST format for fast loading
#' }
#'
#' Missing value codes are automatically recoded to NA based on the official
#' HCUP specifications (e.g., -99, -88, -66 for integer variables).
#'
#' @note
#' This is an auto-generated function created from the validated AHRQ Stata
#' loading program: \code{StataLoad_NIS_2022_Hospital.Do}
#'
#' @export
#'
#' @examples
#' \dontrun{
#' # Load 2022 Hospital data
#' result <- load_nis_2022_hospital(
#'   asc_path = "path/to/NIS_2022_Hospital.ASC",
#'   output_dir = "path/to/output"
#' )
#'
#' # Read the generated FST file
#' library(fst)
#' data <- read_fst(result$data_path)
#'
#' # Read the FST output
#' data <- fst::read_fst(result$data_path)
#' }
#'
#' @seealso [read_year_data()] for reading processed parquet files,
#'   [process_year()] for the processing pipeline
load_nis_2022_hospital <- function(asc_path, output_dir, verbose = TRUE) {
  # Input validation
  if (!file.exists(asc_path)) {
    stop("ASC file not found: ", asc_path,
         "\nPlease provide the full path to NIS_2022_Hospital.ASC")
  }

  if (!dir.exists(output_dir)) {
    stop("Output directory does not exist: ", output_dir,
         "\nPlease create the directory or provide a valid path")
  }

  # Get path to validated .Do file from package installation
  do_path <- system.file(
    "extdata/load_programs_stata/StataLoad_NIS_2022_Hospital.Do",
    package = "HCUPkit"
  )

  if (!file.exists(do_path)) {
    stop("Stata .Do file not found in package installation.\n",
         "Expected location: extdata/load_programs_stata/StataLoad_NIS_2022_Hospital.Do\n",
         "This may indicate a corrupted package installation. Try reinstalling HCUPkit.")
  }

  # Load data using validated core function
  result <- load_nis_data(
    do_path = do_path,
    asc_path = asc_path,
    output_dir = output_dir,
    file_type = "hospital",
    verbose = verbose
  )

  return(result)
}

#' Load NIS 2022 Severity Data
#'
#' Loads the 2022 NIS Severity file from ASCII format and converts to FST format.
#' This function is a wrapper around \code{load_nis_data()} that automatically
#' references the validated Stata .Do file for 2022 Severity data structure.
#'
#' @param asc_path Character string. Path to the NIS_2022_Severity.ASC file.
#' @param output_dir Character string. Directory path where the output FST file
#'   will be saved.
#' @param verbose Logical. If TRUE (default), prints progress messages during
#'   data loading.
#'
#' @return A list containing:
#'   \item{data_path}{Path to the generated FST file}
#'   \item{metadata}{List with data information (year, file_type, variables, etc.)}
#'
#' @details
#' This function loads the 2022 NIS Severity data file, which contains 5 variables
#' including APR-DRG severity and mortality risk indicators for patient risk adjustment.
#'
#' The function:
#' \itemize{
#'   \item Reads fixed-width ASCII data using validated positions from the .Do file
#'   \item Applies variable labels from YAML schema
#'   \item Converts missing value codes to NA
#'   \item Saves output as FST format for fast loading
#' }
#'
#' Missing value codes are automatically recoded to NA based on the official
#' HCUP specifications (e.g., -99, -88, -66 for integer variables).
#'
#' @note
#' This is an auto-generated function created from the validated AHRQ Stata
#' loading program: \code{StataLoad_NIS_2022_Severity.Do}
#'
#' @export
#'
#' @examples
#' \dontrun{
#' # Load 2022 Severity data
#' result <- load_nis_2022_severity(
#'   asc_path = "path/to/NIS_2022_Severity.ASC",
#'   output_dir = "path/to/output"
#' )
#'
#' # Read the generated FST file
#' library(fst)
#' data <- read_fst(result$data_path)
#'
#' # Read the FST output
#' data <- fst::read_fst(result$data_path)
#' }
#'
#' @seealso [read_year_data()] for reading processed parquet files,
#'   [process_year()] for the processing pipeline
load_nis_2022_severity <- function(asc_path, output_dir, verbose = TRUE) {
  # Input validation
  if (!file.exists(asc_path)) {
    stop("ASC file not found: ", asc_path,
         "\nPlease provide the full path to NIS_2022_Severity.ASC")
  }

  if (!dir.exists(output_dir)) {
    stop("Output directory does not exist: ", output_dir,
         "\nPlease create the directory or provide a valid path")
  }

  # Get path to validated .Do file from package installation
  do_path <- system.file(
    "extdata/load_programs_stata/StataLoad_NIS_2022_Severity.Do",
    package = "HCUPkit"
  )

  if (!file.exists(do_path)) {
    stop("Stata .Do file not found in package installation.\n",
         "Expected location: extdata/load_programs_stata/StataLoad_NIS_2022_Severity.Do\n",
         "This may indicate a corrupted package installation. Try reinstalling HCUPkit.")
  }

  # Load data using validated core function
  result <- load_nis_data(
    do_path = do_path,
    asc_path = asc_path,
    output_dir = output_dir,
    file_type = "severity",
    verbose = verbose
  )

  return(result)
}

#' Load NIS 2022 DX_PR_GRPS Data
#'
#' Loads the 2022 NIS DX_PR_GRPS file from ASCII format and converts to FST format.
#' This function is a wrapper around \code{load_nis_data()} that automatically
#' references the validated Stata .Do file for 2022 DX_PR_GRPS data structure.
#'
#' @param asc_path Character string. Path to the NIS_2022_DX_PR_GRPS.ASC file.
#' @param output_dir Character string. Directory path where the output FST file
#'   will be saved.
#' @param verbose Logical. If TRUE (default), prints progress messages during
#'   data loading.
#'
#' @return A list containing:
#'   \item{data_path}{Path to the generated FST file}
#'   \item{metadata}{List with data information (year, file_type, variables, etc.)}
#'
#' @details
#' This function loads the 2022 NIS DX_PR_GRPS data file, which contains 922 variables
#' including chronic condition indicators (CMR), procedure classes (PCLASS), Clinical
#' Classifications Software Refined categories (DXCCSR and PRCCSR), and other
#' diagnosis/procedure groupings.
#'
#' The function:
#' \itemize{
#'   \item Reads fixed-width ASCII data using validated positions from the .Do file
#'   \item Applies variable labels from YAML schema
#'   \item Converts missing value codes to NA
#'   \item Saves output as FST format for fast loading
#' }
#'
#' Missing value codes are automatically recoded to NA based on the official
#' HCUP specifications (e.g., -99, -88, -66 for integer variables).
#'
#' @note
#' This is an auto-generated function created from the validated AHRQ Stata
#' loading program: \code{StataLoad_NIS_2022_DX_PR_GRPS.Do}
#'
#' @export
#'
#' @examples
#' \dontrun{
#' # Load 2022 DX_PR_GRPS data
#' result <- load_nis_2022_dx_pr_grps(
#'   asc_path = "path/to/NIS_2022_DX_PR_GRPS.ASC",
#'   output_dir = "path/to/output"
#' )
#'
#' # Read the generated FST file
#' library(fst)
#' data <- read_fst(result$data_path)
#'
#' # Read the FST output
#' data <- fst::read_fst(result$data_path)
#' }
#'
#' @seealso [read_year_data()] for reading processed parquet files,
#'   [process_year()] for the processing pipeline
load_nis_2022_dx_pr_grps <- function(asc_path, output_dir, verbose = TRUE) {
  # Input validation
  if (!file.exists(asc_path)) {
    stop("ASC file not found: ", asc_path,
         "\nPlease provide the full path to NIS_2022_DX_PR_GRPS.ASC")
  }

  if (!dir.exists(output_dir)) {
    stop("Output directory does not exist: ", output_dir,
         "\nPlease create the directory or provide a valid path")
  }

  # Get path to validated .Do file from package installation
  do_path <- system.file(
    "extdata/load_programs_stata/StataLoad_NIS_2022_DX_PR_GRPS.Do",
    package = "HCUPkit"
  )

  if (!file.exists(do_path)) {
    stop("Stata .Do file not found in package installation.\n",
         "Expected location: extdata/load_programs_stata/StataLoad_NIS_2022_DX_PR_GRPS.Do\n",
         "This may indicate a corrupted package installation. Try reinstalling HCUPkit.")
  }

  # Load data using validated core function
  result <- load_nis_data(
    do_path = do_path,
    asc_path = asc_path,
    output_dir = output_dir,
    file_type = "dx_pr_grps",
    verbose = verbose
  )

  return(result)
}

#' Load NIS 2021 Core Data
#'
#' Loads the 2021 NIS Core file from ASCII format and converts to FST format.
#' This function is a wrapper around \code{load_nis_data()} that automatically
#' references the validated Stata .Do file for 2021 Core data structure.
#'
#' @param asc_path Character string. Path to the NIS_2021_Core.ASC file.
#' @param output_dir Character string. Directory path where the output FST file
#'   will be saved.
#' @param verbose Logical. If TRUE (default), prints progress messages during
#'   data loading.
#'
#' @return A list containing:
#'   \item{data_path}{Path to the generated FST file}
#'   \item{metadata}{List with data information (year, file_type, variables, etc.)}
#'
#' @details
#' This function loads the 2021 NIS Core data file, which contains 127 variables
#' including patient demographics, ICD-10-CM diagnoses (I10_DX1 through I10_DX40),
#' ICD-10-PCS procedures (I10_PR1 through I10_PR25), DRG codes, and survey weights.
#'
#' The function:
#' \itemize{
#'   \item Reads fixed-width ASCII data using validated positions from the .Do file
#'   \item Applies variable labels from YAML schema
#'   \item Converts missing value codes to NA
#'   \item Saves output as FST format for fast loading
#' }
#'
#' Missing value codes are automatically recoded to NA based on the official
#' HCUP specifications (e.g., -99, -88, -66 for integer variables).
#'
#' @note
#' This is an auto-generated function created from the validated AHRQ Stata
#' loading program: \code{StataLoad_NIS_2021_Core.Do}
#'
#' @export
#'
#' @examples
#' \dontrun{
#' # Load 2021 Core data
#' result <- load_nis_2021_core(
#'   asc_path = "path/to/NIS_2021_Core.ASC",
#'   output_dir = "path/to/output"
#' )
#'
#' # Read the generated FST file
#' library(fst)
#' data <- read_fst(result$data_path)
#'
#' # Read the FST output
#' data <- fst::read_fst(result$data_path)
#' }
#'
#' @seealso [read_year_data()] for reading processed parquet files,
#'   [process_year()] for the processing pipeline
load_nis_2021_core <- function(asc_path, output_dir, verbose = TRUE) {
  # Input validation
  if (!file.exists(asc_path)) {
    stop("ASC file not found: ", asc_path,
         "\nPlease provide the full path to NIS_2021_Core.ASC")
  }

  if (!dir.exists(output_dir)) {
    stop("Output directory does not exist: ", output_dir,
         "\nPlease create the directory or provide a valid path")
  }

  # Get path to validated .Do file from package installation
  do_path <- system.file(
    "extdata/load_programs_stata/StataLoad_NIS_2021_Core.Do",
    package = "HCUPkit"
  )

  if (!file.exists(do_path)) {
    stop("Stata .Do file not found in package installation.\n",
         "Expected location: extdata/load_programs_stata/StataLoad_NIS_2021_Core.Do\n",
         "This may indicate a corrupted package installation. Try reinstalling HCUPkit.")
  }

  # Load data using validated core function
  result <- load_nis_data(
    do_path = do_path,
    asc_path = asc_path,
    output_dir = output_dir,
    file_type = "core",
    verbose = verbose
  )

  return(result)
}

#' Load NIS 2021 Hospital Data
#'
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2021_hospital <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path, "\nPlease provide the full path to NIS_2021_Hospital.ASC")
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir, "\nPlease create the directory or provide a valid path")
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2021_Hospital.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.\nExpected location: extdata/load_programs_stata/StataLoad_NIS_2021_Hospital.Do\nThis may indicate a corrupted package installation. Try reinstalling HCUPkit.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "hospital", verbose = verbose)
  return(result)
}

#' Load NIS 2021 Severity Data
#'
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2021_severity <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path, "\nPlease provide the full path to NIS_2021_Severity.ASC")
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir, "\nPlease create the directory or provide a valid path")
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2021_Severity.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.\nExpected location: extdata/load_programs_stata/StataLoad_NIS_2021_Severity.Do\nThis may indicate a corrupted package installation. Try reinstalling HCUPkit.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "severity", verbose = verbose)
  return(result)
}

#' Load NIS 2021 DX_PR_GRPS Data
#'
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2021_dx_pr_grps <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path, "\nPlease provide the full path to NIS_2021_DX_PR_GRPS.ASC")
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir, "\nPlease create the directory or provide a valid path")
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2021_DX_PR_GRPS.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.\nExpected location: extdata/load_programs_stata/StataLoad_NIS_2021_DX_PR_GRPS.Do\nThis may indicate a corrupted package installation. Try reinstalling HCUPkit.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "dx_pr_grps", verbose = verbose)
  return(result)
}

#' Load NIS 2020 V2 Core Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2020_v2_core <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2020_Core_V2.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "core", verbose = verbose)
  return(result)
}

#' Load NIS 2020 V2 Hospital Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2020_v2_hospital <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2020_Hospital_V2.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "hospital", verbose = verbose)
  return(result)
}

#' Load NIS 2020 V2 Severity Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2020_v2_severity <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2020_Severity_V2.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "severity", verbose = verbose)
  return(result)
}

#' Load NIS 2020 V2 DX_PR_GRPS Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2020_v2_dx_pr_grps <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2020_DX_PR_GRPS_V2.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "dx_pr_grps", verbose = verbose)
  return(result)
}

#' Load NIS 2020 V1 Core Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2020_v1_core <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2020_Core_V1.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "core", verbose = verbose)
  return(result)
}

#' Load NIS 2020 V1 Hospital Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2020_v1_hospital <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2020_Hospital_V1.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "hospital", verbose = verbose)
  return(result)
}

#' Load NIS 2020 V1 Severity Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2020_v1_severity <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2020_Severity_V1.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "severity", verbose = verbose)
  return(result)
}

#' Load NIS 2020 V1 DX_PR_GRPS Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2020_v1_dx_pr_grps <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2020_DX_PR_GRPS_V1.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "dx_pr_grps", verbose = verbose)
  return(result)
}

#' Load NIS 2019 V2 Core Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2019_v2_core <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2019_Core_V2.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "core", verbose = verbose)
  return(result)
}

#' Load NIS 2019 V2 Hospital Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2019_v2_hospital <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2019_Hospital_V2.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "hospital", verbose = verbose)
  return(result)
}

#' Load NIS 2019 V2 Severity Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2019_v2_severity <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2019_Severity_V2.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "severity", verbose = verbose)
  return(result)
}

#' Load NIS 2019 V2 DX_PR_GRPS Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2019_v2_dx_pr_grps <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2019_DX_PR_GRPS_V2.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "dx_pr_grps", verbose = verbose)
  return(result)
}

#' Load NIS 2019 V1 Core Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2019_v1_core <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2019_Core_V1.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "core", verbose = verbose)
  return(result)
}

#' Load NIS 2019 V1 Hospital Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2019_v1_hospital <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2019_Hospital_V1.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "hospital", verbose = verbose)
  return(result)
}

#' Load NIS 2019 V1 Severity Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2019_v1_severity <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2019_Severity_V1.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "severity", verbose = verbose)
  return(result)
}

#' Load NIS 2019 V1 DX_PR_GRPS Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2019_v1_dx_pr_grps <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2019_DX_PR_GRPS_V1.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "dx_pr_grps", verbose = verbose)
  return(result)
}

#' Load NIS 2018 Core Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2018_core <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2018_Core.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "core", verbose = verbose)
  return(result)
}

#' Load NIS 2018 Hospital Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2018_hospital <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2018_Hospital.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "hospital", verbose = verbose)
  return(result)
}

#' Load NIS 2018 Severity Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2018_severity <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2018_Severity.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "severity", verbose = verbose)
  return(result)
}

#' Load NIS 2018 DX_PR_GRPS Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2018_dx_pr_grps <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2018_DX_PR_GRPS.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "dx_pr_grps", verbose = verbose)
  return(result)
}

#' Load NIS 2017 Core Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2017_core <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2017_Core.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "core", verbose = verbose)
  return(result)
}

#' Load NIS 2017 Hospital Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2017_hospital <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2017_Hospital.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "hospital", verbose = verbose)
  return(result)
}

#' Load NIS 2017 Severity Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2017_severity <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2017_Severity.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "severity", verbose = verbose)
  return(result)
}

#' Load NIS 2016 Core Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2016_core <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2016_Core.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "core", verbose = verbose)
  return(result)
}

#' Load NIS 2016 Hospital Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2016_hospital <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2016_Hospital.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "hospital", verbose = verbose)
  return(result)
}

#' Load NIS 2016 Severity Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2016_severity <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2016_Severity.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "severity", verbose = verbose)
  return(result)
}

#' Load NIS 2015 Core Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2015_core <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2015_Core.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "core", verbose = verbose)
  return(result)
}

#' Load NIS 2015 Hospital Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2015_hospital <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2015_Hospital.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "hospital", verbose = verbose)
  return(result)
}

#' Load NIS 2015 Q1Q3 Severity Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2015_q1q3_severity <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2015Q1Q3_Severity.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "severity", verbose = verbose)
  return(result)
}

#' Load NIS 2015 Q1Q3 DX_PR_GRPS Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2015_q1q3_dx_pr_grps <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2015Q1Q3_DX_PR_GRPS.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "dx_pr_grps", verbose = verbose)
  return(result)
}

#' Load NIS 2015 Q4 Severity Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2015_q4_severity <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2015Q4_Severity.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "severity", verbose = verbose)
  return(result)
}

#' Load NIS 2015 Q4 DX_PR_GRPS Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2015_q4_dx_pr_grps <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2015Q4_DX_PR_GRPS.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "dx_pr_grps", verbose = verbose)
  return(result)
}

#' Load NIS 2014 Severity Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2014_severity <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2014_Severity.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "severity", verbose = verbose)
  return(result)
}

#' Load NIS 2014 Hospital Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2014_hospital <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2014_Hospital.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "hospital", verbose = verbose)
  return(result)
}

#' Load NIS 2014 Core Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2014_core <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2014_Core.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "core", verbose = verbose)
  return(result)
}

#' Load NIS 2014 DX_PR_GRPS Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2014_dx_pr_grps <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2014_DX_PR_GRPS.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "dx_pr_grps", verbose = verbose)
  return(result)
}

#' Load NIS 2013 Core Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2013_core <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2013_Core.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "core", verbose = verbose)
  return(result)
}

#' Load NIS 2013 Hospital Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2013_hospital <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2013_Hospital.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "hospital", verbose = verbose)
  return(result)
}

#' Load NIS 2013 Severity Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2013_severity <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2013_Severity.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "severity", verbose = verbose)
  return(result)
}

#' Load NIS 2013 DX_PR_GRPS Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2013_dx_pr_grps <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2013_DX_PR_GRPS.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "dx_pr_grps", verbose = verbose)
  return(result)
}

#' Load NIS 2012 Core Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2012_core <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2012_Core.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "core", verbose = verbose)
  return(result)
}

#' Load NIS 2012 Hospital Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2012_hospital <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2012_Hospital.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "hospital", verbose = verbose)
  return(result)
}

#' Load NIS 2012 Severity Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2012_severity <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2012_Severity.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "severity", verbose = verbose)
  return(result)
}

#' Load NIS 2012 DX_PR_GRPS Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2012_dx_pr_grps <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2012_DX_PR_GRPS.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "dx_pr_grps", verbose = verbose)
  return(result)
}

#' Load NIS 2011 Core Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2011_core <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2011_Core.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "core", verbose = verbose)
  return(result)
}

#' Load NIS 2011 Hospital Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2011_hospital <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2011_Hospital.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "hospital", verbose = verbose)
  return(result)
}

#' Load NIS 2011 Severity Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2011_severity <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2011_Severity.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "severity", verbose = verbose)
  return(result)
}

#' Load NIS 2011 DX_PR_GRPS Data
#' @inheritParams load_nis_2021_core
#' @export
load_nis_2011_dx_pr_grps <- function(asc_path, output_dir, verbose = TRUE) {
  if (!file.exists(asc_path)) stop("ASC file not found: ", asc_path)
  if (!dir.exists(output_dir)) stop("Output directory does not exist: ", output_dir)
  do_path <- system.file("extdata/load_programs_stata/StataLoad_NIS_2011_DX_PR_GRPS.Do", package = "HCUPkit")
  if (!file.exists(do_path)) stop("Stata .Do file not found in package installation.")
  result <- load_nis_data(do_path = do_path, asc_path = asc_path, output_dir = output_dir, file_type = "dx_pr_grps", verbose = verbose)
  return(result)
}

# Additional loading functions will be added below as conversions are completed
