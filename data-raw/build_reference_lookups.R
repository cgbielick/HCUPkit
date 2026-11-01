# ==============================================================================
# Build Reference Lookup RDS Files
#
# Creates clean inverse-lookup objects from existing rda reference data:
#   1. ccs_to_icd9.rds    — named list: CCS code -> ICD-9 codes
#   2. ccsr_to_icd10.rds  — named list: CCSR code -> ICD-10 codes
#   3. ccs_icd9_labels.rds  — named character vector: CCS code -> description
#   4. ccsr_icd10_labels.rds — named character vector: CCSR code -> description
#
# Source data (already in inst/extdata/reference/):
#   - ccs_icd9_dx_map.rda   (15,073 rows) — verified against AHRQ $dxref 2015.csv
#   - ccsr_icd10cm_map.rda  (87,706 rows) — rebuilt from AHRQ XLSX v2026-1
#
# Run this AFTER Section 0 (ccsr rebuild) if rebuilding from XLSX.
# Run from package root: source("data-raw/build_reference_lookups.R")
# ==============================================================================

library(data.table)

ref_dir <- "inst/extdata/reference"

# ==============================================================================
# 0. Rebuild ccsr_icd10cm_map.rda from AHRQ XLSX v2026-1
# ==============================================================================
# Run this section when the XLSX source file has been updated.
# XLSX source: DXCCSR-Reference-File-v2026-1.xlsx (package root)
# Output: inst/extdata/reference/ccsr_icd10cm_map.rda

message("Rebuilding ccsr_icd10cm_map.rda from AHRQ XLSX v2026-1...")
library(readxl)

xlsx_path <- "DXCCSR-Reference-File-v2026-1.xlsx"
if (!file.exists(xlsx_path)) {
  stop("XLSX not found: ", xlsx_path,
       "\nDownload from: https://hcup-us.ahrq.gov/toolssoftware/ccsr/ccs_refined.jsp")
}

mapping <- read_xlsx(xlsx_path, sheet = "DX_to_CCSR_Mapping", skip = 1, col_types = "text")
setDT(mapping)

# Rename columns to match existing rda structure (select only the 4 core columns)
setnames(mapping,
  c("ICD-10-CM Code", "ICD-10-CM Code Description", "CCSR Category", "CCSR Category Description"),
  c("icd_10_cm_code", "icd_10_cm_code_description", "ccsr_category", "ccsr_category_description")
)
# Select only the 4 core columns and drop any footer/header artifact rows
# (XLSX has an "End of Content" footer row that parses as NA ccsr_category)
ccsr_icd10cm_map <- mapping[
  !is.na(icd_10_cm_code) & !is.na(ccsr_category) & icd_10_cm_code != "End of Content",
  .(icd_10_cm_code, icd_10_cm_code_description, ccsr_category, ccsr_category_description)
]

cat("  CCSR rows:", nrow(ccsr_icd10cm_map), "\n")
cat("  Unique ICD-10 codes:", length(unique(ccsr_icd10cm_map$icd_10_cm_code)), "\n")
cat("  Unique CCSR categories:", length(unique(ccsr_icd10cm_map$ccsr_category)), "\n")

save(ccsr_icd10cm_map, file = file.path(ref_dir, "ccsr_icd10cm_map.rda"))
message("  Saved: ccsr_icd10cm_map.rda")

rm(mapping)

# ==============================================================================
# 1. CCS -> ICD-9 lookup
# ==============================================================================

message("Building CCS -> ICD-9 lookup...")
load(file.path(ref_dir, "ccs_icd9_dx_map.rda"))

# Clean ccs_category: remove embedded quotes and whitespace (e.g., "'5    '" -> "5")
ccs_icd9_dx_map[, ccs_clean := trimws(gsub("'", "", ccs_category))]

# Build named list: CCS code string -> unique ICD-9 code vector
ccs_codes <- sort(unique(ccs_icd9_dx_map$ccs_clean))
ccs_to_icd9 <- setNames(
  lapply(ccs_codes, function(cc) {
    sort(unique(ccs_icd9_dx_map[ccs_clean == cc, icd_9_cm_code]))
  }),
  ccs_codes
)

message("  ", length(ccs_to_icd9), " CCS categories, ",
        sum(lengths(ccs_to_icd9)), " total ICD-9 codes")

saveRDS(ccs_to_icd9, file.path(ref_dir, "ccs_to_icd9.rds"))
message("  Saved: ccs_to_icd9.rds")

# ==============================================================================
# 2. CCSR -> ICD-10 lookup
# ==============================================================================

message("Building CCSR -> ICD-10 lookup...")
load(file.path(ref_dir, "ccsr_icd10cm_map.rda"))

# ccsr_category is already clean (e.g., "INF006")
ccsr_codes <- sort(unique(ccsr_icd10cm_map$ccsr_category))
ccsr_to_icd10 <- setNames(
  lapply(ccsr_codes, function(cc) {
    sort(unique(ccsr_icd10cm_map[ccsr_category == cc, icd_10_cm_code]))
  }),
  ccsr_codes
)

message("  ", length(ccsr_to_icd10), " CCSR categories, ",
        sum(lengths(ccsr_to_icd10)), " total ICD-10 codes")

saveRDS(ccsr_to_icd10, file.path(ref_dir, "ccsr_to_icd10.rds"))
message("  Saved: ccsr_to_icd10.rds")

# ==============================================================================
# 3. CCS ICD-9 labels
# ==============================================================================

message("Building CCS ICD-9 labels...")

# Clean description too
ccs_icd9_dx_map[, desc_clean := trimws(gsub("'", "", ccs_category_description))]

label_dt <- unique(ccs_icd9_dx_map[, .(ccs_clean, desc_clean)])
ccs_icd9_labels <- setNames(label_dt$desc_clean, label_dt$ccs_clean)
ccs_icd9_labels <- ccs_icd9_labels[order(as.numeric(names(ccs_icd9_labels)))]

message("  ", length(ccs_icd9_labels), " labels")

saveRDS(ccs_icd9_labels, file.path(ref_dir, "ccs_icd9_labels.rds"))
message("  Saved: ccs_icd9_labels.rds")

# ==============================================================================
# 4. CCSR ICD-10 labels
# ==============================================================================

message("Building CCSR ICD-10 labels...")

label_dt10 <- unique(ccsr_icd10cm_map[, .(ccsr_category, ccsr_category_description)])
ccsr_icd10_labels <- setNames(label_dt10$ccsr_category_description, label_dt10$ccsr_category)
ccsr_icd10_labels <- ccsr_icd10_labels[order(names(ccsr_icd10_labels))]

message("  ", length(ccsr_icd10_labels), " labels")

saveRDS(ccsr_icd10_labels, file.path(ref_dir, "ccsr_icd10_labels.rds"))
message("  Saved: ccsr_icd10_labels.rds")

# ==============================================================================
# Verification
# ==============================================================================

message("\nVerification:")
message("  CCS 5 (HIV) -> ", length(ccs_to_icd9[["5"]]), " ICD-9 codes")
message("  CCS 1 (TB)  -> ", length(ccs_to_icd9[["1"]]), " ICD-9 codes")
message("  CCSR INF006 (HIV) -> ", length(ccsr_to_icd10[["INF006"]]), " ICD-10 codes")
message("  CCSR INF001 (TB)  -> ", length(ccsr_to_icd10[["INF001"]]), " ICD-10 codes")

message("\nAll reference lookups built successfully!")
