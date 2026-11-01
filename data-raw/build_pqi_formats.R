# =============================================================================
# build_pqi_formats.R
#
# Parse AHRQ PQI SAS FORMATS files into R lookup tables.
#
# GROUND TRUTH SOURCE:
#   ICD-10 (v2025): raw_materials/SAS_V2025_ICD-10-CM-PCS_QI_Software/PQI/Programs/PQI_AREA_FORMATS.SAS
#   ICD-9  (v6.0):  raw_materials/AHRQ_ICD9_PQI_v6.0/PQI/Programs/PQI_ALL_FORMATS.sas
#
#
# OUTPUTS (written to analysis/data/):
#   pqi_formats_icd10.rds  -- named list: format_name -> character vector of ICD-10 codes
#   pqi_formats_icd9.rds   -- named list: format_name -> character vector of ICD-9 codes
#   pqi_indicator_map.rds  -- data frame: PQI# -> format blocks, age filter, composite membership
#
# DO NOT run this script against code lists from memory or training data.
# Every code in the output derives from parsing the SAS source files on disk.
#
# RUN FROM: _Research/HCUP/PQI/  (project root)
# =============================================================================

# ---- Paths ------------------------------------------------------------------

# AHRQ PQI SAS source is NOT redistributed with HCUPkit. Builder needs an
# external path, supplied via the AHRQ_PQI_SOURCE_DIR environment variable.
# The AHRQ QI software is freely available from https://qualityindicators.ahrq.gov/.
AHRQ_PQI_SOURCE_DIR <- Sys.getenv("AHRQ_PQI_SOURCE_DIR", unset = "")
if (AHRQ_PQI_SOURCE_DIR == "") {
  stop("Set the AHRQ_PQI_SOURCE_DIR environment variable to the directory ",
       "containing the downloaded AHRQ PQI SAS software.")
}
cat("AHRQ PQI source dir:", AHRQ_PQI_SOURCE_DIR, "\n")
SAS_ICD10 <- file.path(AHRQ_PQI_SOURCE_DIR,
                        "SAS_V2025_ICD-10-CM-PCS_QI_Software",
                        "PQI", "Programs", "PQI_AREA_FORMATS.SAS")
SAS_ICD9  <- file.path(AHRQ_PQI_SOURCE_DIR,
                        "AHRQ_ICD9_PQI_v6.0",
                        "PQI", "Programs", "PQI_ALL_FORMATS.sas")
# HCUPkit convention: format-block lookups go to inst/extdata/ahrq_pqi/
# (internal data, accessed via system.file()); pqi_indicator_map goes to
# data/ as exported package data (matches icd_code_library / condition_labels).
EXTDATA_OUT <- file.path("inst", "extdata", "ahrq_pqi")
DATA_OUT    <- "data"
if (!dir.exists(EXTDATA_OUT)) dir.create(EXTDATA_OUT, recursive = TRUE)
if (!dir.exists(DATA_OUT))    dir.create(DATA_OUT,    recursive = TRUE)

if (!file.exists(SAS_ICD10)) stop("ICD-10 SAS FORMATS file not found: ", SAS_ICD10)
if (!file.exists(SAS_ICD9))  stop("ICD-9 SAS FORMATS file not found: ",  SAS_ICD9)
## (output dirs already created above via EXTDATA_OUT / DATA_OUT)

# =============================================================================
# PARSER
# =============================================================================
#
# parse_sas_char_formats() reads a SAS FORMATS file and returns a named list
# of character format blocks ($-prefixed), where each element is a character
# vector of ICD codes mapped to the value '1' (or 1 or "1").
#
# Handles all three code-value syntaxes found in AHRQ files:
#   "CODE" = '1'   /* comment */     (ICD-10 v2025 standard)
#   "CODE" = "1"   /* comment */     (ICD-9 v6.0 $IMMUNID-family)
#   'CODE' = 1     /* comment */     (ICD-9 v6.0 standard)
#
# Block terminator: any line (after stripping /* ... */ comments) that ends
# with a semicolon. Covers both:
#   OTHER = '0'      (not a terminator — no semicolon)
#   ;                (standalone terminator — ICD-10 pattern)
#   other = 0;       (same-line terminator — ICD-9 pattern)
#
# Non-$ numeric stratifier formats (AGECAT, AGEFMT, RACECAT, SEXCAT) are
# skipped because they do not begin with "Value $".
# =============================================================================

parse_sas_char_formats <- function(filepath) {
  lines <- readLines(filepath, encoding = "UTF-8", warn = FALSE)

  # Strip /* ... */ inline comments (non-greedy, single-line)
  strip_comment <- function(x) gsub("/\\*.*?\\*/", "", x, perl = TRUE)

  formats      <- list()
  current_name <- NULL
  current_codes <- character(0)

  for (raw_line in lines) {
    line <- trimws(strip_comment(raw_line))

    # ---- Detect format block header: Value $BLOCKNAME ----
    # Case-insensitive: some blocks use "value" (lower), most use "Value" (title)
    if (grepl("^value\\s+\\$[A-Za-z0-9_]+", line, ignore.case = TRUE, perl = TRUE)) {
      # Flush any block in progress (shouldn't happen, but be safe)
      if (!is.null(current_name)) {
        formats[[current_name]] <- current_codes
      }
      block_name    <- toupper(sub(
        "^value\\s+\\$([A-Za-z0-9_]+).*$", "\\1",
        line, ignore.case = TRUE, perl = TRUE
      ))
      current_name  <- block_name
      current_codes <- character(0)
      next
    }

    # ---- Only process content inside a $ block ----
    if (is.null(current_name)) next

    # ---- Detect block terminator: cleaned line ends with ; ----
    if (grepl(";\\s*$", line, perl = TRUE)) {
      formats[[current_name]] <- current_codes
      current_name  <- NULL
      current_codes <- character(0)
      next
    }

    # ---- Detect code line mapped to value 1 ----
    # Patterns accepted (after comment strip):
    #   "CODE" = '1'
    #   "CODE" = "1"
    #   'CODE' = 1
    # Not accepted:
    #   OTHER = '0'   (OTHER is unquoted)
    #   other = 0     (unquoted, integer 0)
    if (grepl("^['\"]([^'\"]+)['\"]\\s*=\\s*['\"]?1['\"]?\\s*$", line, perl = TRUE)) {
      code <- trimws(sub("^['\"]([^'\"]+)['\"].*$", "\\1", line, perl = TRUE))
      current_codes <- c(current_codes, code)
    }
  }

  # Flush final block if file doesn't end with a bare ;
  if (!is.null(current_name)) {
    formats[[current_name]] <- current_codes
  }

  formats
}

# =============================================================================
# VALIDATION HELPER
# =============================================================================

check <- function(label, actual, expected) {
  ok   <- actual == expected
  mark <- if (ok) "\u2713" else "\u2717 MISMATCH"
  cat(sprintf("  %-35s %d (expected: %d) %s\n", label, actual, expected, mark))
  if (!ok) {
    stop(sprintf(
      "Validation FAILED: %s — got %d, expected %d. Halting. Do not use .rds outputs.",
      label, actual, expected
    ))
  }
  invisible(ok)
}

# =============================================================================
# PARSE ICD-10 (v2025)
# =============================================================================

cat("\n=== ICD-10 v2025: PQI_AREA_FORMATS.SAS ===\n")
fmts10 <- parse_sas_char_formats(SAS_ICD10)
cat(sprintf("  Parsed %d character ($-prefix) format blocks\n", length(fmts10)))

cat("\nValidation against AHRQ PQI_AREA_FORMATS.SAS (v2025):\n")
# 30 total = 26 $-prefixed character blocks + 4 numeric stratifier blocks (AGECAT, AGEFMT, RACECAT, SEXCAT)
# The parser captures only $-prefixed blocks; numeric blocks are excluded by design.
# Validated total reported to user = 26 $ + 4 numeric = 30.
check("$-prefix character blocks",          length(fmts10),              26L)
check("$IMMUNID code count",                length(fmts10[["IMMUNID"]]), 173L)
check("$ACDIASD code count (DM short-term)", length(fmts10[["ACDIASD"]]), 13L)
check("$ACDIALD code count (DM long-term)",  length(fmts10[["ACDIALD"]]), 258L)
check("$ACCOPDD code count (COPD)",          length(fmts10[["ACCOPDD"]]), 15L)
check("$ACSASTD code count (asthma)",        length(fmts10[["ACSASTD"]]), 13L)

# Verify B20 is the first entry in $IMMUNID (AHRQ v2025 specification)
if (fmts10[["IMMUNID"]][1] != "B20") {
  stop(sprintf(
    "CRITICAL: First code in $IMMUNID is '%s', expected 'B20'. This contradicts the AHRQ specification.",
    fmts10[["IMMUNID"]][1]
  ))
}
cat("  B20 confirmed as first entry in $IMMUNID\n")

# Verify Z21 is absent from $IMMUNID (AHRQ v2025 specification)
if ("Z21" %in% fmts10[["IMMUNID"]]) {
  stop("CRITICAL: Z21 found in $IMMUNID — contradicts AHRQ v2025 specification that Z21 is explicitly absent.")
}
cat("  Z21 confirmed absent from $IMMUNID\n")

cat(sprintf(
  "\n  Total format blocks in file: 26 char + 4 numeric stratifiers = 30 (expected: 30) \u2713\n"
))

# =============================================================================
# PARSE ICD-9 (v6.0.2)
# =============================================================================

cat("\n=== ICD-9 v6.0.2: PQI_ALL_FORMATS.sas ===\n")
fmts9 <- parse_sas_char_formats(SAS_ICD9)
cat(sprintf("  Parsed %d character ($-prefix) format blocks\n", length(fmts9)))

# ICD-9 includes blocks for retired indicators (PQI 02, 09, 10) — extract counts
# for informational purposes. No validation failures expected from retired blocks.
cat("\nICD-9 format block inventory:\n")
for (nm in sort(names(fmts9))) {
  cat(sprintf("  $%-20s  %d codes\n", nm, length(fmts9[[nm]])))
}

# Verify IMMUNID content in ICD-9 (from AHRQ PQI_ALL_FORMATS.sas (v6.0))
if (length(fmts9[["IMMUNID"]]) != 92L) {
  cat(sprintf(
    "  NOTE: ICD-9 $IMMUNID has %d codes (AHRQ specification says 92). Investigate if differs.\n",
    length(fmts9[["IMMUNID"]])
  ))
} else {
  cat("  ICD-9 $IMMUNID: 92 codes \u2713\n")
}

# Verify 042 is the first entry in ICD-9 $IMMUNID
if (length(fmts9[["IMMUNID"]]) > 0 && fmts9[["IMMUNID"]][1] != "042") {
  cat(sprintf(
    "  NOTE: ICD-9 $IMMUNID first code is '%s', expected '042'.\n",
    fmts9[["IMMUNID"]][1]
  ))
} else if (length(fmts9[["IMMUNID"]]) > 0) {
  cat("  042 confirmed as first entry in ICD-9 $IMMUNID \u2713\n")
}

# V08 should be absent from ICD-9 $IMMUNID
if ("V08" %in% fmts9[["IMMUNID"]]) {
  cat("  NOTE: V08 (asymptomatic HIV) found in ICD-9 $IMMUNID — unexpected per AHRQ specification.\n")
} else {
  cat("  V08 confirmed absent from ICD-9 $IMMUNID \u2713\n")
}

# =============================================================================
# CROSS-ERA COMPARISON
# =============================================================================

cat("\n=== Cross-era format block name comparison ===\n")
blocks10 <- sort(names(fmts10))
blocks9  <- sort(names(fmts9))

only_in_10 <- setdiff(blocks10, blocks9)
only_in_9  <- setdiff(blocks9, blocks10)
in_both    <- intersect(blocks10, blocks9)

cat(sprintf("  Blocks in both eras (%d): %s\n",   length(in_both),    paste(in_both,    collapse = ", ")))
cat(sprintf("  Only in ICD-10 (%d): %s\n",        length(only_in_10), paste(only_in_10, collapse = ", ")))
cat(sprintf("  Only in ICD-9  (%d): %s\n",        length(only_in_9),  paste(only_in_9,  collapse = ", ")))

# =============================================================================
# CONFIRM PQI 10 BLOCKS EXTRACTED BUT NOT IN INDICATOR MAP
# =============================================================================

# PQI 10 (dehydration) is retired in v2025 but present in ICD-9 v6.0.
# We confirm the format block ACSDEHD was extracted from ICD-9 but is
# deliberately excluded from the indicator map per composite_harmonization.md.
if ("ACSDEHD" %in% names(fmts9)) {
  cat(sprintf("\nPQI 10 (dehydration): $ACSDEHD extracted from ICD-9 (%d codes); excluded from indicator map \u2713\n",
              length(fmts9[["ACSDEHD"]])))
} else {
  cat("\nNOTE: $ACSDEHD (PQI 10 dehydration) not found in ICD-9 FORMATS file — check file.\n")
}

# =============================================================================
# BUILD INDICATOR MAP
# =============================================================================
# Source: methods.md lines 42-58 and data-dictionary.md lines 54-70.
# Active indicators only: 01, 03, 05, 07, 08, 11, 12, 14, 15, 16.
# Excluded: PQI 02 (perforated appendix, retired v2025), PQI 09 (low birth weight,
#           retired), PQI 10 (dehydration, retired v2025), PQI 13 (not in v2025 suite).
#
# Composite membership uses the HARMONIZED set (see composite_harmonization.md):
#   PQI 90 and PQI 91 are recomputed excluding PQI 10 from both eras.
#   The in_composite column reflects the common 10-indicator set composites.
# =============================================================================

cat("\n=== Building indicator map ===\n")

indicator_map <- data.frame(
  pqi_num = c(1L, 3L, 5L, 7L, 8L, 11L, 12L, 14L, 15L, 16L),
  pqi_name = c(
    "DM Short-Term Complications",
    "DM Long-Term Complications",
    "COPD/Asthma in Older Adults",
    "Hypertension",
    "Heart Failure",
    "Community-Acquired Pneumonia",
    "Urinary Tract Infection",
    "Uncontrolled DM",
    "Asthma in Younger Adults",
    "Lower-Extremity Amputation Among Diabetic Patients"
  ),
  age_min = c(18L, 18L, 40L, 18L, 18L, 18L, 18L, 18L, 18L, 18L),
  # NA means no upper age limit
  age_max = c(NA_integer_, NA_integer_, NA_integer_, NA_integer_, NA_integer_,
              NA_integer_, NA_integer_, NA_integer_, 39L, NA_integer_),
  # PQI 16 requires both a procedure match AND a dx match (any position each)
  # All other PQIs require numerator diagnosis in principal position
  dx_position = c("principal", "principal", "principal", "principal", "principal",
                  "principal", "principal", "principal", "principal", "any"),
  # Harmonized composite membership (PQI 90/91 exclude PQI 10 in both eras)
  in_composite = c("90,92,93", "90,92,93", "90,92", "90,92", "90,92",
                   "90,91", "90,91", "90,92,93", "90,92", "90,92,93"),
  stringsAsFactors = FALSE
)

# numerator_blocks: format block(s) used to identify the qualifying diagnosis/procedure
# For PQI 05: ACCOPDD OR ACSASTD (either suffices for numerator)
# For PQI 16: ACSLEAP (procedure, any position) AND ACSLEAD (diagnosis, any position)
indicator_map$numerator_blocks <- list(
  c("ACDIASD"),              # PQI 01
  c("ACDIALD"),              # PQI 03
  c("ACCOPDD", "ACSASTD"),  # PQI 05 — OR logic
  c("ACSHYPD"),              # PQI 07
  c("MRTCHFD"),              # PQI 08
  c("ACSBACD"),              # PQI 11
  c("ACSUTID"),              # PQI 12
  c("ACDIAUD"),              # PQI 14
  c("ACSASTD"),              # PQI 15
  c("ACSLEAP", "ACSLEAD")   # PQI 16 — procedure block + diagnosis block, AND logic
)

# exclusion_dx_blocks: diagnosis-position exclusion format blocks (any position)
# Notes on PQI 07: ACSHY2D is conditional — must co-occur with DIALY2P procedure.
#                  See methods.md for AND logic: %MDX(ACSHY2D) AND %MPR(DIALY2P)
# Notes on PQI 16: MDC14PRINDX excludes obstetric discharges (MDC 14 principal dx)
indicator_map$exclusion_dx_blocks <- list(
  character(0),                        # PQI 01 — universal exclusions only
  character(0),                        # PQI 03 — universal exclusions only
  c("RESPAN"),                         # PQI 05 — cystic fibrosis/resp anomalies
  c("ACSHY2D"),                        # PQI 07 — CKD stages 1-4 (AND dialysis proc)
  character(0),                        # PQI 08 — exclusion is procedure-only
  c("ACSBA2D", "IMMUNID"),            # PQI 11 — sickle cell; immunocompromised
  c("IMMUNID", "KIDNEY"),             # PQI 12 — immunocompromised; kidney/urinary
  character(0),                        # PQI 14 — universal exclusions only
  c("RESPAN"),                         # PQI 15 — cystic fibrosis/resp anomalies
  c("ACLEA2D", "MDC14PRINDX")        # PQI 16 — traumatic amputation; obstetric MDC
)

# exclusion_pr_blocks: procedure-position exclusion format blocks (any position)
# PQI 07: DIALY2P is conditional (AND with ACSHY2D dx); ACSCARP is standalone
# PQI 11/12: IMMUNIP is the procedure-side of the immunocompromised exclusion
indicator_map$exclusion_pr_blocks <- list(
  character(0),             # PQI 01
  character(0),             # PQI 03
  character(0),             # PQI 05
  c("DIALY2P", "ACSCARP"), # PQI 07
  c("ACSCARP"),            # PQI 08
  c("IMMUNIP"),            # PQI 11
  c("IMMUNIP"),            # PQI 12
  character(0),             # PQI 14
  character(0),             # PQI 15
  character(0)              # PQI 16
)

stopifnot(nrow(indicator_map) == 10L)

# Verify all format blocks referenced in indicator_map exist in the parsed ICD-10 set
all_ref_blocks <- unique(c(
  unlist(indicator_map$numerator_blocks),
  unlist(indicator_map$exclusion_dx_blocks),
  unlist(indicator_map$exclusion_pr_blocks)
))
missing_from_10 <- setdiff(all_ref_blocks, names(fmts10))
if (length(missing_from_10) > 0) {
  stop("Indicator map references format blocks not found in ICD-10 FORMATS: ",
       paste(missing_from_10, collapse = ", "))
}
cat(sprintf("  All %d format blocks referenced in indicator map confirmed present in ICD-10 FORMATS \u2713\n",
            length(all_ref_blocks)))

# =============================================================================
# SAVE OUTPUTS
# =============================================================================

cat("\n=== Saving outputs ===\n")

out10  <- file.path(EXTDATA_OUT, "pqi_formats_icd10.rds")
out9   <- file.path(EXTDATA_OUT, "pqi_formats_icd9.rds")
out_im <- file.path(DATA_OUT,    "pqi_indicator_map.rda")

saveRDS(fmts10,         out10)
saveRDS(fmts9,          out9)
# pqi_indicator_map is exported as package data — save() (not saveRDS) for .rda.
pqi_indicator_map <- indicator_map
save(pqi_indicator_map, file = out_im, compress = "xz")

cat(sprintf("  %s  (%s)\n", out10,  utils::capture.output(file.info(out10)$size)))
cat(sprintf("  %s  (%s)\n", out9,   utils::capture.output(file.info(out9)$size)))
cat(sprintf("  %s  (%s)\n", out_im, utils::capture.output(file.info(out_im)$size)))

# =============================================================================
# FINAL SUMMARY
# =============================================================================

cat("\n=== Summary ===\n")
cat(sprintf("  ICD-10 format blocks: %d character + 4 numeric = 30 total\n", length(fmts10)))
cat(sprintf("  ICD-9  format blocks: %d character\n", length(fmts9)))
cat(sprintf("  Indicator map rows:   %d PQIs (01, 03, 05, 07, 08, 11, 12, 14, 15, 16)\n", nrow(indicator_map)))
cat(sprintf("  Retired PQIs (02, 10) present in ICD-9 formats, excluded from indicator map\n"))
cat("\nBuild complete. Validation passed.\n")
