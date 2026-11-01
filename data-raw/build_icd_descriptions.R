#!/usr/bin/env Rscript
# =============================================================================
# Build ICD Code Description Lookup Files
#
# Creates named character vectors (code -> description) for both ICD-9 and
# ICD-10 codes from HCUP-provided sources:
#   - ICD-9: X.dxref.2015.csv (CCS single-level mapping file)
#   - ICD-10: ccsr_icd10cm_map.rda (CCSR mapping file)
#
# Output:
#   inst/extdata/reference/icd9_descriptions.rds
#   inst/extdata/reference/icd10_descriptions.rds
# =============================================================================

cat("Building ICD code description lookups...\n")

# Paths (run from HCUPkit package root)
project_root <- here::here()
if (!file.exists(file.path(project_root, "DESCRIPTION"))) {
  # Try parent if running from project root
  project_root <- file.path(project_root, "HCUPkit")
}

ref_dir <- file.path(project_root, "inst", "extdata", "reference")
if (!dir.exists(ref_dir)) {
  dir.create(ref_dir, recursive = TRUE)
}

# =============================================================================
# ICD-9 Descriptions from X.dxref.2015.csv
# =============================================================================

cat("\n--- ICD-9 Descriptions ---\n")

# The source file is in the icd/ directory at the project level
icd9_source <- file.path(dirname(project_root), "icd", "data-raw", "X.dxref.2015.csv")

if (!file.exists(icd9_source)) {
  # Try alternate location
  icd9_source <- file.path(project_root, "..", "icd", "data-raw", "X.dxref.2015.csv")
}

if (!file.exists(icd9_source)) {
  stop("Cannot find X.dxref.2015.csv. Expected at: ", icd9_source)
}

cat("Reading:", icd9_source, "\n")

# File uses mixed quoting: single quotes for most columns, double quotes for
# description (col 4). Read as lines and parse manually.
lines <- readLines(icd9_source)

# Skip line 1 (NOTE) and line 2 (header)
data_lines <- lines[-(1:2)]

# Parse each line: extract code (col 1) and description (col 4)
parsed <- lapply(data_lines, function(line) {
  # Split on comma boundaries between quoted fields
  # Pattern: single-quoted fields separated by commas, col 4 is double-quoted
  parts <- strsplit(line, ",")[[1]]

  # Reconstruct: first field is single-quoted code

  code <- gsub("'", "", parts[1])
  code <- trimws(code)

  # Description is in double quotes - find it
  # The line format is: 'CODE','CCS','DESC',"ICD_DESC",'OPT','OPT'
  # Find the double-quoted portion
  desc_match <- regmatches(line, regexpr('"[^"]*"', line))
  desc <- if (length(desc_match) > 0) gsub('"', '', desc_match[1]) else NA_character_

  data.frame(icd9_code = code, icd9_description = desc, stringsAsFactors = FALSE)
})

raw <- do.call(rbind, parsed)

# Remove blank codes, header row artifact, and "No DX" placeholder
raw <- raw[nchar(raw$icd9_code) > 0 & !is.na(raw$icd9_code), ]
raw <- raw[!grepl("^ICD-9", raw$icd9_code), ]

# Create named vector: code -> description
icd9_descriptions <- setNames(raw$icd9_description, raw$icd9_code)

# Remove duplicates (keep first occurrence)
icd9_descriptions <- icd9_descriptions[!duplicated(names(icd9_descriptions))]

cat("  Total unique ICD-9 codes with descriptions:", length(icd9_descriptions), "\n")
cat("  Sample:\n")
print(head(icd9_descriptions, 5))

# Save
out_path_9 <- file.path(ref_dir, "icd9_descriptions.rds")
saveRDS(icd9_descriptions, out_path_9)
cat("  Saved to:", out_path_9, "\n")

# =============================================================================
# ICD-10 Descriptions from ccsr_icd10cm_map.rda
# =============================================================================

cat("\n--- ICD-10 Descriptions ---\n")

icd10_source <- file.path(ref_dir, "ccsr_icd10cm_map.rda")

if (!file.exists(icd10_source)) {
  stop("Cannot find ccsr_icd10cm_map.rda at: ", icd10_source)
}

cat("Reading:", icd10_source, "\n")

# Load the rda file
load_env <- new.env()
load(icd10_source, envir = load_env)
ccsr_map <- get(ls(load_env)[1], envir = load_env)

# Extract unique code -> description pairs
icd10_df <- unique(ccsr_map[, c("icd_10_cm_code", "icd_10_cm_code_description")])

# Create named vector
icd10_descriptions <- setNames(icd10_df$icd_10_cm_code_description,
                                icd10_df$icd_10_cm_code)

# Remove duplicates (keep first)
icd10_descriptions <- icd10_descriptions[!duplicated(names(icd10_descriptions))]

cat("  Total unique ICD-10 codes with descriptions:", length(icd10_descriptions), "\n")
cat("  Sample:\n")
print(head(icd10_descriptions, 5))

# Save
out_path_10 <- file.path(ref_dir, "icd10_descriptions.rds")
saveRDS(icd10_descriptions, out_path_10)
cat("  Saved to:", out_path_10, "\n")

cat("\nDone! Both description files created.\n")
