# create_condition_labels.R
# Creates the condition_labels dataset for the HCUPkit package
# Run with: source("data-raw/create_condition_labels.R")

#' Condition Labels Dataset
#'
#' A named character vector mapping internal condition codes to publication-ready
#' display names. Used for generating tables and figures.

condition_labels <- c(
  # Composite flags
  anyOI = "Any Opportunistic Infection",

  # Fungal infections
  candida_lung = "Pulmonary Candidiasis",
  candida_eso = "Esophageal Candidiasis",
  coccidioidomycosis = "Coccidioidomycosis",
  cryptococcosis = "Cryptococcosis",
  histoplasmosis = "Histoplasmosis",
  PJP = "Pneumocystis jirovecii Pneumonia",

  # Viral infections
  cytomegalovirus = "Cytomegalovirus Disease",

  # Bacterial infections
  dissem_MAC = "Disseminated MAC",
  anyTB = "Tuberculosis",

  # Parasitic infections
  cryptosporidiosis = "Cryptosporidiosis",
  isosporiasis = "Isosporiasis",
  toxoplasmosis = "Toxoplasmosis",

  # Legacy condition names (for backward compatibility)
  candLung = "Pulmonary Candidiasis",
  candEso = "Esophageal Candidiasis",
  cocci = "Coccidioidomycosis",
  crypto = "Cryptococcosis",
  histo = "Histoplasmosis",
  cmv = "Cytomegalovirus Disease",
  cryptospor = "Cryptosporidiosis",
  isospor = "Isosporiasis",
  toxo = "Toxoplasmosis",
  pulmTB = "Tuberculosis",

  # HIV-related
  HIV = "HIV/AIDS",

  # Malignancies
  kaposi_sarcoma = "Kaposi Sarcoma",
  non_hodgkin = "Non-Hodgkin Lymphoma",
  primary_CNS_lymphoma = "Primary CNS Lymphoma",

  # Neurological
  progressive_multifocal_leukoencephalopathy = "Progressive Multifocal Leukoencephalopathy",
  HIV_encephalopathy = "HIV Encephalopathy"
)

# Define condition groups for table organization
condition_groups <- list(
  oi_main = c(
    "anyOI", "PJP", "candida_eso", "cytomegalovirus",
    "dissem_MAC", "cryptococcosis", "anyTB", "histoplasmosis"
  ),
  oi_supplementary = c(
    "toxoplasmosis", "coccidioidomycosis", "cryptosporidiosis",
    "isosporiasis", "candida_lung"
  ),
  malignancies = c(
    "kaposi_sarcoma", "non_hodgkin", "primary_CNS_lymphoma"
  ),
  neurological = c(
    "HIV_encephalopathy", "progressive_multifocal_leukoencephalopathy"
  )
)

# Define region ordering
region_order <- c("Northeast", "Midwest", "South", "West")

# Save to package data
usethis::use_data(condition_labels, overwrite = TRUE)
usethis::use_data(condition_groups, overwrite = TRUE)
usethis::use_data(region_order, overwrite = TRUE)

message("Condition labels and groups saved to data/")
message("  - condition_labels: ", length(condition_labels), " labels")
message("  - condition_groups: ", length(condition_groups), " groups")
message("  - region_order: ", length(region_order), " regions")
