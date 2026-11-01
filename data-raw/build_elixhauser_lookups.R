# ==============================================================================
# Build Elixhauser Lookup Tables for HCUPkit
#
# Rebuilds elixhauser_icd9_lookup.rds and elixhauser_icd10_lookup.rds from
# the validated icd package AHRQ comorbidity maps (icd9_map_ahrq, icd10_map_ahrq).
#
# Source data: icd/data/icd9_map_ahrq.rda, icd/data/icd10_map_ahrq.rda
# These were parsed from official AHRQ SAS format files:
#   - icd/data-raw/comformat2012-2013.txt (ICD-9, v3.7)
#   - icd/data-raw/ver2016_ahrq-comformat_icd10cm_2016.txt (ICD-10, v1.0)
#
# Output: HCUPkit/inst/extdata/elixhauser_{icd9,icd10}_lookup.{csv,rds}
# ==============================================================================

message("Building Elixhauser lookup tables from icd package AHRQ maps...")

# --- Name mapping: icd package names -> HCUPkit elix_ names ---
# Both ICD-9 and ICD-10 AHRQ maps use the same 30 comorbidity names.
name_map <- c(
  CHF          = "elix_CHF",
  Valvular     = "elix_VALVE",
  PHTN         = "elix_PULMCIRC",
  PVD          = "elix_PVD",
  HTN          = "elix_HTN",
  HTNcx        = "elix_HTNCX",
  Paralysis    = "elix_PARA",
  NeuroOther   = "elix_NEURO",
  Pulmonary    = "elix_CHRNLUNG",
  DM           = "elix_DM",
  DMcx         = "elix_DMCX",
  Hypothyroid  = "elix_HYPOTHY",
  Renal        = "elix_RENLFAIL",
  Liver        = "elix_LIVER",
  PUD          = "elix_ULCER",
  HIV          = "elix_AIDS",
  Lymphoma     = "elix_LYMPH",
  Mets         = "elix_METS",
  Tumor        = "elix_TUMOR",
  Rheumatic    = "elix_ARTH",
  Coagulopathy = "elix_COAG",
  Obesity      = "elix_OBESE",
  WeightLoss   = "elix_WGHTLOSS",
  FluidsLytes  = "elix_LYTES",
  BloodLoss    = "elix_BLDLOSS",
  Anemia       = "elix_ANEMDEF",
  Alcohol      = "elix_ALCOHOL",
  Drugs        = "elix_DRUG",
  Psychoses    = "elix_PSYCH",
  Depression   = "elix_DEPRESS"
)

# --- Helper: convert icd map (named list of code vectors) to lookup data.frame ---
map_to_lookup <- function(icd_map, name_map) {
  rows <- list()
  for (comorb_name in names(icd_map)) {
    elix_name <- name_map[comorb_name]
    if (is.na(elix_name)) {
      warning("No elix_ name mapping for: ", comorb_name, " — skipping")
      next
    }
    codes <- as.character(icd_map[[comorb_name]])
    rows[[comorb_name]] <- data.frame(
      icd_code = codes,
      comorbidity = elix_name,
      stringsAsFactors = FALSE
    )
  }
  do.call(rbind, rows)
}

# --- Load icd package maps ---
load("icd/data/icd9_map_ahrq.rda")
load("icd/data/icd10_map_ahrq.rda")

# Verify both maps have the same 30 comorbidity names
stopifnot(setequal(names(icd9_map_ahrq), names(icd10_map_ahrq)))
stopifnot(setequal(names(icd9_map_ahrq), names(name_map)))
message("Both maps have ", length(names(icd9_map_ahrq)), " comorbidities — names match.")

# --- Build ICD-9 lookup ---
icd9_lookup <- map_to_lookup(icd9_map_ahrq, name_map)
rownames(icd9_lookup) <- NULL
message("ICD-9 lookup: ", nrow(icd9_lookup), " rows, ",
        length(unique(icd9_lookup$comorbidity)), " comorbidities")

# --- Build ICD-10 lookup ---
icd10_lookup <- map_to_lookup(icd10_map_ahrq, name_map)
rownames(icd10_lookup) <- NULL
message("ICD-10 lookup: ", nrow(icd10_lookup), " rows, ",
        length(unique(icd10_lookup$comorbidity)), " comorbidities")

# --- Verify: spot-check a few comorbidities ---
# ICD-10 Liver should start with B18/I85/K70 (not J-codes)
liver10 <- icd10_lookup$icd_code[icd10_lookup$comorbidity == "elix_LIVER"]
stopifnot(any(grepl("^K7", liver10)))
stopifnot(!any(grepl("^J4", liver10)))  # No asthma/COPD codes in Liver
message("  Spot check: elix_LIVER ICD-10 codes start with K7x — CORRECT")

# ICD-10 Pulmonary should start with J-codes (not liver/kidney codes)
lung10 <- icd10_lookup$icd_code[icd10_lookup$comorbidity == "elix_CHRNLUNG"]
stopifnot(any(grepl("^J4", lung10)))
message("  Spot check: elix_CHRNLUNG ICD-10 codes start with J4x — CORRECT")

# ICD-9 Liver should have 571xx codes (not 531xx ulcer codes)
liver9 <- icd9_lookup$icd_code[icd9_lookup$comorbidity == "elix_LIVER"]
stopifnot(any(grepl("^571", liver9)))
stopifnot(!any(grepl("^531", liver9)))  # No peptic ulcer codes in Liver
message("  Spot check: elix_LIVER ICD-9 codes include 571xx — CORRECT")

# ICD-9 CHF should have 428xx codes
chf9 <- icd9_lookup$icd_code[icd9_lookup$comorbidity == "elix_CHF"]
stopifnot(any(grepl("^398|^428|^402", chf9)))
message("  Spot check: elix_CHF ICD-9 codes include 428xx — CORRECT")

# Both should have 30 comorbidities
stopifnot(length(unique(icd9_lookup$comorbidity)) == 30)
stopifnot(length(unique(icd10_lookup$comorbidity)) == 30)
# Both should have elix_LYTES (fluid/electrolyte disorders)
stopifnot("elix_LYTES" %in% icd9_lookup$comorbidity)
stopifnot("elix_LYTES" %in% icd10_lookup$comorbidity)
message("  Both lookups have 30 comorbidities including elix_LYTES — CORRECT")

# --- Save outputs ---
out_dir <- "HCUPkit/inst/extdata"

write.csv(icd9_lookup, file.path(out_dir, "elixhauser_icd9_lookup.csv"),
          row.names = FALSE)
saveRDS(icd9_lookup, file.path(out_dir, "elixhauser_icd9_lookup.rds"))
message("Saved ICD-9 lookup: ", file.path(out_dir, "elixhauser_icd9_lookup.{csv,rds}"))

write.csv(icd10_lookup, file.path(out_dir, "elixhauser_icd10_lookup.csv"),
          row.names = FALSE)
saveRDS(icd10_lookup, file.path(out_dir, "elixhauser_icd10_lookup.rds"))
message("Saved ICD-10 lookup: ", file.path(out_dir, "elixhauser_icd10_lookup.{csv,rds}"))

message("\nDone. Both lookups rebuilt from icd package AHRQ maps.")
message("IMPORTANT: The master parquets must be re-flagged to fix Elixhauser columns.")
