# =============================================================================
# Build inst/extdata/cmr_v2025_lookup.rds from official AHRQ CMR v2025.1 SAS files
#
# Primary sources:
#   - CMR_Format_Program_v2025-1.sas ($COMFMT: 4,542 ICD-10-CM codes -> 48 values)
#   - CMR_Mapping_Program_v2025-1.sas (20 POA-neutral + 19 POA-dependent +
#     9 combination values + severity hierarchy + CBVD derivation)
#   - CMR_Index_Program_v2025-1.sas (38 comorbidity measures + Mortality and
#     Readmission index weights)
# =============================================================================

sas_dir <- Sys.getenv(
  "AHRQ_SOURCES_DIR",
  ""
)
fmt_path <- file.path(sas_dir, "CMR_Format_Program_v2025-1.sas")
map_path <- file.path(sas_dir, "CMR_Mapping_Program_v2025-1.sas")
idx_path <- file.path(sas_dir, "CMR_Index_Program_v2025-1.sas")

stopifnot(file.exists(fmt_path), file.exists(map_path), file.exists(idx_path))

fmt_lines <- readLines(fmt_path, warn = FALSE)
in_comfmt <- FALSE
codes_list <- list()
current_codes <- character(0)

for (line in fmt_lines) {
  if (grepl("Value \\$COMFMT", line, ignore.case = TRUE)) {
    in_comfmt <- TRUE
    next
  }
  if (!in_comfmt) next
  if (grepl("^\\s*;\\s*$", line) || grepl('" " = " "', line, fixed = TRUE)) {
    if (grepl("^\\s*;\\s*$", line)) break
    next
  }
  if (grepl("=", line, fixed = TRUE)) {
    parts <- strsplit(line, "=", fixed = TRUE)[[1]]
    lhs <- parts[1]
    rhs <- parts[2]
    m_lhs <- gregexpr('"([^"]+)"', lhs)
    lhs_vals <- gsub('"', '', regmatches(lhs, m_lhs)[[1]])
    current_codes <- c(current_codes, lhs_vals)
    m_rhs <- regexpr('"([^"]+)"', rhs)
    rhs_val <- gsub('"', '', regmatches(rhs, m_rhs))
    if (length(rhs_val) == 1 && nzchar(rhs_val) && rhs_val != " ") {
      codes_list[[length(codes_list) + 1]] <- data.frame(
        icd_code = current_codes,
        comfmt_value = rhs_val,
        stringsAsFactors = FALSE
      )
    }
    current_codes <- character(0)
  } else {
    m <- gregexpr('"([^"]+)"', line)
    vals <- gsub('"', '', regmatches(line, m)[[1]])
    if (length(vals) > 0) {
      current_codes <- c(current_codes, vals)
    }
  }
}

comfmt_df <- do.call(rbind, codes_list)

# Expand each COMFMT value into its target CMR_* measures and whether each assignment is POA-neutral or POA-dependent
valanypoa <- c(
  "AIDS", "ALCOHOL", "AUTOIMMUNE", "LUNG_CHRONIC", "DEMENTIA", "DEPRESS",
  "DIAB_UNCX", "DIAB_CX", "DRUG_ABUSE", "HTN_UNCX", "HTN_CX", "THYROID_HYPO",
  "THYROID_OTH", "CANCER_LYMPH", "CANCER_LEUK", "CANCER_METS", "OBESE",
  "PERIVASC", "CANCER_SOLID", "CANCER_NSITU"
)

valpoa <- c(
  "ANEMDEF", "BLDLOSS", "HF", "COAG", "LIVER_MLD", "LIVER_SEV",
  "NEURO_MOVT", "NEURO_SEIZ", "NEURO_OTH", "PARALYSIS", "PSYCHOSES",
  "PULMCIRC", "RENLFL_MOD", "RENLFL_SEV", "ULCER_PEPTIC", "WGHTLOSS",
  "CBVD_POA", "CBVD_SQLA", "VALVE"
)

# Build mapping table from comfmt_value to (comorbidity, poa_neutral)
expand_rules <- rbind(
  data.frame(
    comfmt_value = valanypoa,
    comorbidity = paste0("CMR_", valanypoa),
    poa_neutral = TRUE,
    stringsAsFactors = FALSE
  ),
  data.frame(
    comfmt_value = valpoa,
    comorbidity = paste0("CMR_", valpoa),
    poa_neutral = FALSE,
    stringsAsFactors = FALSE
  ),
  # Combination codes per CMR_Mapping_Program_v2025-1.sas lines 262-311
  data.frame(
    comfmt_value = c(
      "DRUG_ABUSEPSYCHOSES", "DRUG_ABUSEPSYCHOSES",
      "HFHTN_CX",            "HFHTN_CX",
      "HTN_CXRENLFL_SEV",    "HTN_CXRENLFL_SEV",
      "HFHTN_CXRENLFL_SEV",  "HFHTN_CXRENLFL_SEV", "HFHTN_CXRENLFL_SEV",
      "ALCOHOLLIVER_MLD",    "ALCOHOLLIVER_MLD",
      "VALVE_AUTOIMMUNE",    "VALVE_AUTOIMMUNE",
      "CBVD_SQLAPARALYSIS",  "CBVD_SQLAPARALYSIS",
      "LIVER_MLD_NEURO",     "LIVER_MLD_NEURO",
      "NEURO_OTH_SEIZ",      "NEURO_OTH_SEIZ"
    ),
    comorbidity = c(
      "CMR_DRUG_ABUSE", "CMR_PSYCHOSES",
      "CMR_HTN_CX",     "CMR_HF",
      "CMR_HTN_CX",     "CMR_RENLFL_SEV",
      "CMR_HTN_CX",     "CMR_HF",         "CMR_RENLFL_SEV",
      "CMR_ALCOHOL",    "CMR_LIVER_MLD",
      "CMR_AUTOIMMUNE", "CMR_VALVE",
      "CMR_PARALYSIS",  "CMR_CBVD_SQLA",
      "CMR_LIVER_MLD",  "CMR_NEURO_OTH",
      "CMR_NEURO_OTH",  "CMR_NEURO_SEIZ"
    ),
    poa_neutral = c(
      TRUE,  FALSE,
      TRUE,  FALSE,
      TRUE,  FALSE,
      TRUE,  FALSE, FALSE,
      TRUE,  FALSE,
      TRUE,  FALSE,
      FALSE, FALSE,
      FALSE, FALSE,
      FALSE, FALSE
    ),
    stringsAsFactors = FALSE
  )
)

expanded_df <- merge(comfmt_df, expand_rules, by = "comfmt_value", all.x = TRUE)
stopifnot(!anyNA(expanded_df$comorbidity))
expanded_df <- expanded_df[
  order(expanded_df$comorbidity, expanded_df$icd_code),
  c("icd_code", "comorbidity", "poa_neutral", "comfmt_value")
]
rownames(expanded_df) <- NULL

# Official 38 measures and weights from CMR_Index_Program_v2025-1.sas
cmr_38_measures <- c(
  "CMR_AIDS", "CMR_ALCOHOL", "CMR_ANEMDEF", "CMR_AUTOIMMUNE", "CMR_BLDLOSS",
  "CMR_CANCER_LEUK", "CMR_CANCER_LYMPH", "CMR_CANCER_METS", "CMR_CANCER_NSITU",
  "CMR_CANCER_SOLID", "CMR_CBVD", "CMR_HF", "CMR_COAG", "CMR_DEMENTIA",
  "CMR_DEPRESS", "CMR_DIAB_CX", "CMR_DIAB_UNCX", "CMR_DRUG_ABUSE",
  "CMR_HTN_CX", "CMR_HTN_UNCX", "CMR_LIVER_MLD", "CMR_LIVER_SEV",
  "CMR_LUNG_CHRONIC", "CMR_NEURO_MOVT", "CMR_NEURO_OTH", "CMR_NEURO_SEIZ",
  "CMR_OBESE", "CMR_PARALYSIS", "CMR_PERIVASC", "CMR_PSYCHOSES",
  "CMR_PULMCIRC", "CMR_RENLFL_MOD", "CMR_RENLFL_SEV", "CMR_THYROID_HYPO",
  "CMR_THYROID_OTH", "CMR_ULCER_PEPTIC", "CMR_VALVE", "CMR_WGHTLOSS"
)

cmr_20_nis_measures <- sort(paste0("CMR_", valanypoa))

readmission_weights <- c(
  CMR_AIDS = 5L, CMR_ALCOHOL = 3L, CMR_ANEMDEF = 5L, CMR_AUTOIMMUNE = 2L,
  CMR_BLDLOSS = 2L, CMR_CANCER_LEUK = 10L, CMR_CANCER_LYMPH = 7L,
  CMR_CANCER_METS = 11L, CMR_CANCER_NSITU = 0L, CMR_CANCER_SOLID = 7L,
  CMR_CBVD = 0L, CMR_HF = 7L, CMR_COAG = 3L, CMR_DEMENTIA = 1L,
  CMR_DEPRESS = 2L, CMR_DIAB_CX = 4L, CMR_DIAB_UNCX = 0L,
  CMR_DRUG_ABUSE = 6L, CMR_HTN_CX = 0L, CMR_HTN_UNCX = 0L,
  CMR_LIVER_MLD = 3L, CMR_LIVER_SEV = 10L, CMR_LUNG_CHRONIC = 4L,
  CMR_NEURO_MOVT = 1L, CMR_NEURO_OTH = 2L, CMR_NEURO_SEIZ = 5L,
  CMR_OBESE = -2L, CMR_PARALYSIS = 3L, CMR_PERIVASC = 1L,
  CMR_PSYCHOSES = 6L, CMR_PULMCIRC = 3L, CMR_RENLFL_MOD = 4L,
  CMR_RENLFL_SEV = 8L, CMR_THYROID_HYPO = 0L, CMR_THYROID_OTH = 0L,
  CMR_ULCER_PEPTIC = 2L, CMR_VALVE = 0L, CMR_WGHTLOSS = 6L
)

mortality_weights <- c(
  CMR_AIDS = -4L, CMR_ALCOHOL = -1L, CMR_ANEMDEF = -3L, CMR_AUTOIMMUNE = 0L,
  CMR_BLDLOSS = -4L, CMR_CANCER_LEUK = 9L, CMR_CANCER_LYMPH = 5L,
  CMR_CANCER_METS = 22L, CMR_CANCER_NSITU = 0L, CMR_CANCER_SOLID = 10L,
  CMR_CBVD = 5L, CMR_HF = 14L, CMR_COAG = 14L, CMR_DEMENTIA = 5L,
  CMR_DEPRESS = -8L, CMR_DIAB_CX = -2L, CMR_DIAB_UNCX = 0L,
  CMR_DRUG_ABUSE = -7L, CMR_HTN_CX = 1L, CMR_HTN_UNCX = 0L,
  CMR_LIVER_MLD = 2L, CMR_LIVER_SEV = 16L, CMR_LUNG_CHRONIC = 2L,
  CMR_NEURO_MOVT = -1L, CMR_NEURO_OTH = 22L, CMR_NEURO_SEIZ = 2L,
  CMR_OBESE = -7L, CMR_PARALYSIS = 4L, CMR_PERIVASC = 3L,
  CMR_PSYCHOSES = -9L, CMR_PULMCIRC = 4L, CMR_RENLFL_MOD = 3L,
  CMR_RENLFL_SEV = 7L, CMR_THYROID_HYPO = -3L, CMR_THYROID_OTH = -8L,
  CMR_ULCER_PEPTIC = 0L, CMR_VALVE = 0L, CMR_WGHTLOSS = 13L
)

attr(expanded_df, "version") <- "v2025.1"
attr(expanded_df, "source_files") <- c(
  format = "CMR_Format_Program_v2025-1.sas",
  mapping = "CMR_Mapping_Program_v2025-1.sas",
  index = "CMR_Index_Program_v2025-1.sas"
)
attr(expanded_df, "cmr_38_measures") <- cmr_38_measures
attr(expanded_df, "cmr_20_nis_measures") <- cmr_20_nis_measures
attr(expanded_df, "readmission_weights") <- readmission_weights
attr(expanded_df, "mortality_weights") <- mortality_weights

pkg_root <- Sys.getenv(
  "HCUPKIT_ROOT",
  "."
)
out_rds <- file.path(pkg_root, "inst/extdata/cmr_v2025_lookup.rds")
saveRDS(expanded_df, out_rds, compress = "xz")

cat("Saved", out_rds, "with", nrow(expanded_df), "expanded code-measure rows (",
    length(unique(comfmt_df$icd_code)), "unique ICD-10-CM codes across",
    length(unique(comfmt_df$comfmt_value)), "COMFMT values).\n")
