# ==============================================================================
# Build ICD Code Library for HCUPkit Package
#
# This script creates the icd_code_library data object that contains pre-defined
# ICD-9-CM and ICD-10-CM codes for common conditions, along with their CCS and
# CCSR mappings.
# ==============================================================================

library(usethis)

# Source helper function
source("R/icd_code_helpers.R")

# ==============================================================================
# Load Reference Lookups (built by build_reference_lookups.R)
# ==============================================================================
ref_dir <- "inst/extdata/reference"
ccs_to_icd9_lookup <- readRDS(file.path(ref_dir, "ccs_to_icd9.rds"))
ccsr_to_icd10_lookup <- readRDS(file.path(ref_dir, "ccsr_to_icd10.rds"))

# ==============================================================================
# Define ICD Code Lists
# ==============================================================================
# Note: ICD-9 codes search DX# columns (ICD-9 years: 2011-2015Q1Q3)
#       ICD-10 codes search I10_DX# columns (ICD-10 years: 2015Q4-2022)

# ==============================================================================
# Opportunistic Infections (OIs)
# ==============================================================================

# Candida esophagitis
# Verified: ICD-9-CM 112.84 = candidal esophagitis; ICD-10-CM B37.81 = candidal esophagitis (icd9data.com, icd10data.com)
candida_eso_icd9 <- c("11284")
candida_eso_icd10 <- c("B3781")

# Candida pneumonia
# Verified: ICD-9-CM 112.4 = pulmonary candidiasis; ICD-10-CM B37.1 = pulmonary candidiasis (icd9data.com, icd10data.com)
candida_lung_icd9 <- c("1124")
candida_lung_icd10 <- c("B371")

# Coccidioidomycosis (all forms)
coccidioidomycosis_icd9 <- c("1141", "1142", "1143", "1149")
coccidioidomycosis_icd10 <- c("B383", "B384", "B387", "B3881", "B3889", "B389")

# Cryptococcosis (all forms)
cryptococcosis_icd9 <- c("1175", "3210")
cryptococcosis_icd10 <- c("B451", "B452", "B453", "B457", "B458", "B459")

# Cryptosporidiosis
cryptosporidiosis_icd9 <- c("0074")
cryptosporidiosis_icd10 <- c("A072")

# Cytomegalovirus (CMV)
cytomegalovirus_icd9 <- c("0785", "4841")
cytomegalovirus_icd10 <- c("B250", "B251", "B252", "B258", "B259")

# Histoplasmosis (all forms)
histoplasmosis_icd9 <- c("11500", "11501", "11502", "11503", "11504", "11509",
                         "11590", "11591", "11592", "11593", "11594", "11599")
histoplasmosis_icd10 <- c("B393", "B394", "B399")

# Isosporiasis
isosporiasis_icd9 <- c("0072")
isosporiasis_icd10 <- c("A073")

# Disseminated Mycobacterium avium complex (MAC)
dissem_MAC_icd9 <- c("0311", "0312", "0318", "0319")
dissem_MAC_icd10 <- c("A311", "A312", "A318", "A319")

# Pneumocystis jirovecii pneumonia (PJP)
PJP_icd9 <- c("1363")
PJP_icd10 <- c("B59")

# Toxoplasmosis
toxoplasmosis_icd9 <- c("1300")
toxoplasmosis_icd10 <- c("B582")

# Tuberculosis (all forms) — resolved from CCS 1 (ICD-9) and CCSR INF001 (ICD-10)
anyTB_icd9 <- ccs_to_icd9_lookup[["1"]]
anyTB_icd10 <- ccsr_to_icd10_lookup[["INF001"]]

# Exclude history and late-effect codes from anyTB ICD-9:
# V1201 = personal history of tuberculosis (resolved, not active OI)
# 137x  = late effects of tuberculosis (sequelae, not active infection)
# Verified in NIS: V1201 fires ~8,500/year, 137x ~500/year;
# ~80% of anyTB ICD-9 flags in 2012 were V1201/137x-only with no active TB code.
# Active TB codes are 010-018 range only. Excluded so flag reflects active tuberculosis only.
anyTB_icd9 <- setdiff(anyTB_icd9, c("V1201", "1370", "1371", "1372", "1373", "1374"))

# Exclude J65 (Pneumoconiosis associated with tuberculosis) from ICD-10:
# CCSR INF001 includes J65, where the TB component may be historical rather than active infection.
# OB/perinatal codes (O98011-O9803, P370) are retained.
anyTB_icd10 <- setdiff(anyTB_icd10, "J65")

# HIV — resolved from CCS 5 (ICD-9) and CCSR INF006 (ICD-10)
HIV_icd9 <- ccs_to_icd9_lookup[["5"]]
HIV_icd10 <- ccsr_to_icd10_lookup[["INF006"]]
# OB/perinatal codes (O98711-O9873) retained from CCSR INF006;
# they do not fire in adult-subsetted survey objects.

# ==============================================================================
# Hematologic/Oncologic Conditions
# ==============================================================================

# Kaposi sarcoma
# ICD-9: 176.0-176.9 verified against AHRQ $dxref 2015.csv (CCS 41)
kaposi_icd9 <- c("1760", "1761", "1762", "1763", "1764", "1765", "1768", "1769")
# ICD-10: C46x verified against AHRQ DXCCSR v2026-1 (CCSR NEO024)
# C465 does NOT exist in ICD-10-CM — pulmonary Kaposi expanded to C4650/C4651/C4652
kaposi_icd10 <- c("C460", "C461", "C462", "C463", "C464", "C4650", "C4651", "C4652", "C467", "C469")

# Primary CNS lymphoma
PCNSL_icd9 <- c("20050", "20053", "20054", "20055")
PCNSL_icd10 <- c("C8339")

# Diffuse large B-cell lymphoma
DLBCL_icd9 <- c("20078")
DLBCL_icd10 <- c("C8338")

# Burkitt lymphoma
burkitt_icd9 <- c("20020", "20021", "20022", "20023", "20024", "20025",
                  "20026", "20027", "20028")
burkitt_icd10 <- c("C8370", "C8371", "C8372", "C8373", "C8374", "C8375",
                   "C8376", "C8377", "C8378", "C8379")

# Cervical cancer
cervical_icd9 <- c("1800", "1801", "1808", "1809")
cervical_icd10 <- c("C530", "C531", "C538", "C539")

# Anal cancer
# ICD-9: verified against AHRQ $dxref 2015.csv (CCS 15, Rctm/anus ca)
# 1541 = anal canal, 1542 = anus unspecified, 1543 = anus NOS
# 1544 does NOT exist in ICD-9-CM — removed
# 1548 (overlapping rectum/anus) is in CCS 15 but spans rectum — excluded per custom definition
analCA_icd9 <- c("1541", "1542", "1543")
# ICD-10: verified against AHRQ DXCCSR v2026-1 (CCSR NEO016, GI cancers - anus)
# C210 = anus unspecified, C211 = anal canal, C212 = cloacogenic zone, C218 = overlapping sites
# C219 does NOT exist in ICD-10-CM — removed
# C212 (cloacogenic zone, squamous cell variant of anal canal) added per AHRQ ground truth
analCA_icd10 <- c("C210", "C211", "C212", "C218")

# ==============================================================================
# Neurological Conditions
# ==============================================================================

# Transient ischemic attack
TIA_icd9 <- c("4350", "4351", "4352", "4353", "4358", "4359")
TIA_icd10 <- c("G450", "G451", "G452", "G453", "G454", "G458", "G459")

# Ischemic stroke
# ICD-9: CCS category 109 (Acute CVD). Added 4-char parent codes 4340/4341/4349
#   which CCS maps alongside their 5-char children.
# ICD-10: 92 I63 codes + 4 G43.6xx codes from CCSR CIR020 (96 total).
#   G43.6xx = persistent migraine aura WITH cerebral infarction (clinical infarction).
#   Excluded from CIR020: R29700-R29742 (NIHSS scores — test results, not diagnoses; 43 codes),
#   I64 (unspecified stroke type), I69 (sequelae, not acute),
#   G46 (vascular syndromes, manifestation code), G9511 (spinal cord infarction),
#   I978 (iatrogenic cerebrovascular infarction).
CVA_ischemic_icd9 <- c("43301", "43311", "43321", "43331", "43381", "43391",
                       "4340", "43400", "43401", "4341", "43410", "43411",
                       "4349", "43490", "43491",
                       "436")
CVA_ischemic_icd10 <- c(
  # I63.0 Cerebral infarction due to thrombosis of precerebral arteries
  "I6300", "I63011", "I63012", "I63013", "I63019", "I6302",
  "I63031", "I63032", "I63033", "I63039", "I6309",
  # I63.1 Cerebral infarction due to embolism of precerebral arteries
  "I6310", "I63111", "I63112", "I63113", "I63119", "I6312",
  "I63131", "I63132", "I63133", "I63139", "I6319",
  # I63.2 Cerebral infarction due to unspecified occlusion/stenosis of precerebral arteries
  "I6320", "I63211", "I63212", "I63213", "I63219", "I6322",
  "I63231", "I63232", "I63233", "I63239", "I6329",
  # I63.3 Cerebral infarction due to thrombosis of cerebral arteries
  "I6330", "I63311", "I63312", "I63313", "I63319",
  "I63321", "I63322", "I63323", "I63329",
  "I63331", "I63332", "I63333", "I63339",
  "I63341", "I63342", "I63343", "I63349", "I6339",
  # I63.4 Cerebral infarction due to embolism of cerebral arteries
  "I6340", "I63411", "I63412", "I63413", "I63419",
  "I63421", "I63422", "I63423", "I63429",
  "I63431", "I63432", "I63433", "I63439",
  "I63441", "I63442", "I63443", "I63449", "I6349",
  # I63.5 Cerebral infarction due to unspecified occlusion/stenosis of cerebral arteries
  "I6350", "I63511", "I63512", "I63513", "I63519",
  "I63521", "I63522", "I63523", "I63529",
  "I63531", "I63532", "I63533", "I63539",
  "I63541", "I63542", "I63543", "I63549", "I6359",
  # I63.6 Cerebral infarction due to cerebral venous thrombosis, nonpyogenic
  "I636",
  # I63.8-I63.9 Other/unspecified cerebral infarction
  "I638", "I6381", "I6389", "I639",
  # G43.6 Persistent migraine aura with cerebral infarction (clinical infarction)
  "G43601", "G43609", "G43611", "G43619"
)

# Hemorrhagic stroke
# ICD-9: CCS categories 107-108. No changes needed.
# ICD-10: Removed phantom I617 (does not exist in ICD-10-CM).
#   Added I6020/I6021/I6022 (anterior communicating artery hemorrhage).
CVA_hem_icd9 <- c("430", "431", "4320", "4321", "4329")
CVA_hem_icd10 <- c(
  # I60 Nontraumatic subarachnoid hemorrhage (with full specificity)
  "I6000", "I6001", "I6002",  # carotid siphon and bifurcation
  "I6010", "I6011", "I6012",  # middle cerebral artery
  "I6020", "I6021", "I6022",  # anterior communicating artery
  "I6030", "I6031", "I6032",  # posterior communicating artery
  "I604",                      # basilar artery
  "I6050", "I6051", "I6052",  # vertebral artery
  "I606", "I607", "I608", "I609",  # other/multiple/unspecified intracranial
  # I61 Nontraumatic intracerebral hemorrhage (I617 does not exist; excluded)
  "I610", "I611", "I612", "I613", "I614", "I615", "I616", "I618", "I619",
  # I62 Other nontraumatic intracranial hemorrhage (with full specificity)
  "I6200", "I6201", "I6202", "I6203",  # subdural hemorrhage
  "I621", "I629"  # extradural, unspecified
)

# HIV-associated neurocognitive disorder (HAND)
# ICD-9: CCS 653 (dementia/cognitive disorders). Added parent code 2941.
# ICD-10: All F02 (25) + F03 (25) + G3184 from CCSR NVS011 (51 codes total).
#   Removed: B220/B22 (WHO codes, not US ICD-10-CM), F024 (nonexistent),
#   F01 (vascular dementia, wrong pathophysiology).
#   Analysis filters to HIV==1, so F02/F03 + HIV filter captures HAND.
HAND_icd9 <- c("2941", "29410", "29411", "33183")
HAND_icd10 <- c(
  # F02 Dementia in other diseases classified elsewhere (25 codes)
  "F0280", "F0281", "F02811", "F02818", "F0282", "F0283", "F0284",
  "F02A0", "F02A11", "F02A18", "F02A2", "F02A3", "F02A4",
  "F02B0", "F02B11", "F02B18", "F02B2", "F02B3", "F02B4",
  "F02C0", "F02C11", "F02C18", "F02C2", "F02C3", "F02C4",
  # F03 Unspecified dementia (25 codes)
  "F0390", "F0391", "F03911", "F03918", "F0392", "F0393", "F0394",
  "F03A0", "F03A11", "F03A18", "F03A2", "F03A3", "F03A4",
  "F03B0", "F03B11", "F03B18", "F03B2", "F03B3", "F03B4",
  "F03C0", "F03C11", "F03C18", "F03C2", "F03C3", "F03C4",
  # G31.84 Mild cognitive impairment
  "G3184"
)

# Neurosyphilis
# ICD-9: Replaced truncated 0948 with all 5-digit subcodes (09481-09489).
#   CCS has no standalone 0948; NIS stores 5-char codes only.
# ICD-10: All neurosyphilis codes from CCSR NVS003 + A5141 (secondary meningitis)
#   + A5213-A5216 (in INF010 + various NVS categories).
neurosyphilis_icd9 <- c("0940", "0941", "0942", "0943",
                        "09481", "09482", "09483", "09484",
                        "09485", "09486", "09487", "09489",
                        "0949")
neurosyphilis_icd10 <- c("A5141",
                         "A5210", "A5211", "A5212", "A5213", "A5214",
                         "A5215", "A5216", "A5217", "A5219",
                         "A522", "A523")

# ==============================================================================
# Provenance Metadata for Neurological Conditions
# ==============================================================================
# Structured metadata documenting code sources, inclusion/exclusion rationale,
# and verification status. Conditions without provenance will have NULL.

provenance_data <- list(

  CVA_ischemic = list(
    icd9_source  = "CCS v2024.1, category 109 (Acute cerebrovascular disease)",
    icd10_source = "CCSR v2026-1, category CIR020 (Cerebral infarction)",
    last_verified = "2026-02-06",
    verified_against = list(
      ccs  = "ccs_icd9_dx_map.rda (15,073 entries, 284 CCS categories)",
      ccsr = "ccsr_icd10cm_map.rda (87,705 entries, 553 CCSR categories, v2026-1)"
    ),
    included = c(
      "All 92 I63 codes from CCSR CIR020 (cerebral infarction due to thrombosis, embolism, or unspecified occlusion of precerebral and cerebral arteries)",
      "4 G43.6xx codes from CIR020 (persistent migraine aura with cerebral infarction — clinical infarction occurred)",
      "ICD-9: All CCS 109 codes for occlusion of cerebral/precerebral arteries (433.x1, 434.xx) including 4-char parent codes (4340, 4341, 4349) plus 436 (acute but ill-defined CVD)"
    ),
    excluded = c(
      "R29700-R29742: NIHSS stroke scale scores — test results, not clinical diagnoses (43 codes in CIR020)",
      "I64: Stroke not specified as hemorrhage or infarction — not ischemic-specific",
      "I69: Sequelae of cerebrovascular disease — not acute stroke",
      "G46: Vascular syndromes of brain in cerebrovascular diseases — manifestation code, not primary diagnosis",
      "G9511: Acute infarction of spinal cord (embolic) — not cerebral",
      "I978: Intraoperative/postprocedural cerebrovascular infarction — iatrogenic, excluded per clinical decision"
    ),
    notes = "ICD-9 includes both 4-char parent codes (4340/4341/4349) and 5-char children, as CCS maps both and NIS data may contain either length. flag_nis() uses exact %in% matching so all specificity levels must be listed explicitly."
  ),

  CVA_hem = list(
    icd9_source  = "CCS v2024.1, categories 107 (Subarachnoid hemorrhage) and 108 (Intracerebral hemorrhage)",
    icd10_source = "CCSR v2026-1, categories CIR015 (Subarachnoid hemorrhage), CIR016 (Intracerebral hemorrhage), CIR017 (Other/unspecified intracranial hemorrhage)",
    last_verified = "2026-02-06",
    verified_against = list(
      ccs  = "ccs_icd9_dx_map.rda",
      ccsr = "ccsr_icd10cm_map.rda"
    ),
    included = c(
      "All I60 subarachnoid hemorrhage codes with full specificity (I6000-I609, including I6020/I6021/I6022 anterior communicating artery)",
      "All valid I61 intracerebral hemorrhage codes (I610-I616, I618, I619)",
      "All I62 other intracranial hemorrhage codes (I6200-I6203, I621, I629)",
      "ICD-9: 430 (subarachnoid), 431 (intracerebral), 432.0/1/9 (other/unspecified intracranial)"
    ),
    excluded = c(
      "I617: Does not exist as a valid ICD-10-CM code (confirmed absent from CCSR mapping)"
    ),
    notes = "I60 codes expanded to full 5-char specificity (e.g., I6000/I6001/I6002) because NIS data stores fully-specified codes and flag_nis() uses exact matching."
  ),

  HAND = list(
    icd9_source  = "CCS v2024.1, category 653 (Delirium, dementia, and amnestic and other cognitive disorders)",
    icd10_source = "CCSR v2026-1, category NVS011 (Neurocognitive disorders)",
    last_verified = "2026-02-06",
    verified_against = list(
      ccs  = "ccs_icd9_dx_map.rda",
      ccsr = "ccsr_icd10cm_map.rda"
    ),
    included = c(
      "All 25 F02 codes from NVS011 (dementia in other diseases classified elsewhere, across severity levels)",
      "All 25 F03 codes from NVS011 (unspecified dementia, across severity levels including FY2023+ A/B/C series)",
      "G3184 (mild cognitive impairment of uncertain or unknown etiology) from NVS011",
      "ICD-9: 2941 (parent) + 29410/29411 (dementia in other diseases) + 33183 (mild cognitive impairment)"
    ),
    excluded = c(
      "B220/B22: WHO ICD-10 codes for HIV with encephalopathy — do not exist in US ICD-10-CM. Zero NIS matches.",
      "F024: Does not exist as a valid ICD-10-CM code",
      "F01: Vascular dementia — wrong pathophysiology (cerebrovascular, not HIV-associated)",
      "F028/F03 as truncated parent codes: Replaced with all fully-specified subcodes for exact matching"
    ),
    notes = "HAND is captured by the combination of dementia codes (F02/F03/G3184) AND the HIV==1 filter applied in analysis scripts. There is no HAND-specific ICD code; the clinical definition requires both a cognitive diagnosis and HIV positivity."
  ),

  neurosyphilis = list(
    icd9_source  = "CCS v2024.1, category 9 (Sexually transmitted infections, not including HIV)",
    icd10_source = "CCSR v2026-1, category NVS003 (Other specified CNS infection and poliomyelitis) + INF010 (Sexually transmitted infections, not including HIV)",
    last_verified = "2026-02-06",
    verified_against = list(
      ccs  = "ccs_icd9_dx_map.rda",
      ccsr = "ccsr_icd10cm_map.rda"
    ),
    included = c(
      "ICD-10: A5210-A5219, A522, A523 (all neurosyphilis codes in NVS003)",
      "ICD-10: A5217 (general paresis) — classic neurosyphilis presentation",
      "ICD-10: A5141 (secondary syphilitic meningitis) — from INF010, relevant to CNS involvement",
      "ICD-10: A5213-A5216 (late syphilitic meningitis, encephalitis, neuropathy, Charcot's arthropathy)",
      "ICD-9: 0940-0943 (tabes dorsalis, meningitis, other forms, unspecified)",
      "ICD-9: 09481-09489 (other specified neurosyphilis — fully expanded from truncated 0948)",
      "ICD-9: 0949 (neurosyphilis, unspecified)"
    ),
    excluded = c(
      "ICD-9 0948 as truncated parent: CCS has no standalone 0948; NIS stores 5-char codes (09481-09489) only. Replaced with all 8 valid subcodes.",
      "09488: Does not exist in CCS mapping (gap between 09487 and 09489)"
    ),
    notes = "A5216 (Charcot's arthropathy) retained because it is a consequence of neurosyphilis, not a separate condition. Neurosyphilis codes span two CCSR categories (NVS003 for CNS infections, INF010 for STIs) reflecting the dual classification of the disease."
  )
)

# Chronic inflammatory demyelinating polyneuropathy
CIDP_icd9 <- c("35781")
CIDP_icd10 <- c("G6181")

# Mononeuropathy multiplex
mono_plex_icd9 <- c("3545")
mono_plex_icd10 <- c("G587")

# Vacuolar myelopathy
vacuolar_icd9 <- c("3363")
vacuolar_icd10 <- c("G992")

# ==============================================================================
# Transgender Codes
# ==============================================================================

# Gender identity disorder / Transsexualism
trans_icd9 <- c("30250", "30251", "30252", "30253", "3026", "30285")
trans_icd10 <- c("F640", "F642", "F648", "F649", "Z87890")

# ==============================================================================
# Define CCS/CCSR Mappings (provenance metadata)
# ==============================================================================
# ICD codes are now resolved at build time from the reference lookups.
# CCS codes are still used for direct DXCCS column searching in ICD-9 years.

ccs_mappings <- list(
  HIV = 5,    # CCS category 5 = HIV disease
  anyTB = 1   # CCS category 1 = Tuberculosis (all forms)
)

ccsr_mappings <- list(
  HIV = "INF006",   # CCSR INF006 = HIV disease
  anyTB = "INF001"  # CCSR INF001 = Tuberculosis
)

descriptions <- list(
  HIV = "Human immunodeficiency virus (HIV) disease",
  anyTB = "Tuberculosis (all forms)",
  candida_eso = "Candida esophagitis",
  candida_lung = "Candida pneumonia",
  coccidioidomycosis = "Coccidioidomycosis (all forms)",
  cryptococcosis = "Cryptococcosis (all forms)",
  cryptosporidiosis = "Cryptosporidiosis",
  cytomegalovirus = "Cytomegalovirus (CMV) infection",
  histoplasmosis = "Histoplasmosis (all forms)",
  isosporiasis = "Isosporiasis",
  dissem_MAC = "Disseminated Mycobacterium avium complex (MAC)",
  PJP = "Pneumocystis jirovecii pneumonia (PJP)",
  toxoplasmosis = "Toxoplasmosis",
  kaposi = "Kaposi sarcoma",
  PCNSL = "Primary central nervous system lymphoma",
  DLBCL = "Diffuse large B-cell lymphoma",
  burkitt = "Burkitt lymphoma",
  cervical = "Cervical cancer",
  analCA = "Anal cancer",
  TIA = "Transient ischemic attack",
  CVA_ischemic = "Ischemic stroke",
  CVA_hem = "Hemorrhagic stroke",
  HAND = "HIV-associated neurocognitive disorder",
  neurosyphilis = "Neurosyphilis",
  CIDP = "Chronic inflammatory demyelinating polyneuropathy",
  mono_plex = "Mononeuropathy multiplex",
  vacuolar = "Vacuolar myelopathy",
  trans = "Gender identity disorder / Transsexualism"
)

# ==============================================================================
# Build Library Structure
# ==============================================================================

message("Building ICD code library...")

# Individual conditions
library_names <- c(
  # HIV
 "HIV",
  # Opportunistic infections
  "anyTB", "candida_eso", "candida_lung", "coccidioidomycosis",
  "cryptococcosis", "cryptosporidiosis", "cytomegalovirus",
  "histoplasmosis", "isosporiasis", "dissem_MAC", "PJP", "toxoplasmosis",
  # Hematologic/Oncologic conditions
  "kaposi", "PCNSL", "DLBCL", "burkitt", "cervical", "analCA",
  # Neurological conditions
  "TIA", "CVA_ischemic", "CVA_hem", "HAND", "neurosyphilis", "CIDP", "mono_plex", "vacuolar",
  # Transgender
  "trans"
)

icd_code_library <- lapply(library_names, function(name) {
  # Get ICD-9 and ICD-10 vectors directly (they search different columns)
  icd9_var <- paste0(name, "_icd9")
  icd10_var <- paste0(name, "_icd10")

  # Try to get the vectors (will be NULL if not defined)
  icd9_codes <- if (exists(icd9_var)) get(icd9_var) else character(0)
  icd10_codes <- if (exists(icd10_var)) get(icd10_var) else character(0)

  message("  - ", name, ": ",
          length(icd9_codes), " ICD-9 codes, ",
          length(icd10_codes), " ICD-10 codes",
          if (!is.null(ccs_mappings[[name]])) paste0(" + CCS(", ccs_mappings[[name]], ")") else "",
          if (!is.null(ccsr_mappings[[name]])) paste0(" + CCSR(", ccsr_mappings[[name]], ")") else "")

  # Build entry
  entry <- list(
    icd9 = icd9_codes,
    icd10 = icd10_codes,
    ccs = ccs_mappings[[name]],
    ccsr = ccsr_mappings[[name]],
    description = descriptions[[name]]
  )

  # Attach provenance metadata if defined for this condition
  if (exists("provenance_data") && !is.null(provenance_data[[name]])) {
    entry$provenance <- provenance_data[[name]]
    message("    + provenance metadata attached")
  }

  entry
})
names(icd_code_library) <- library_names

# ==============================================================================
# Condition Groups
# ==============================================================================

# Define condition groups (aliases that expand to multiple conditions)
condition_groups <- list(
  opp_infections = c("anyTB", "candida_eso", "candida_lung", "coccidioidomycosis",
                     "cryptococcosis", "cryptosporidiosis", "cytomegalovirus",
                     "histoplasmosis", "isosporiasis", "dissem_MAC", "PJP", "toxoplasmosis"),
  opp_heme = c("kaposi", "PCNSL", "DLBCL", "burkitt", "cervical", "analCA"),
  opp_neuro = c("TIA", "CVA_ischemic", "CVA_hem", "HAND", "neurosyphilis", "CIDP", "mono_plex", "vacuolar")
)

# Add groups to library with special marker
for (group_name in names(condition_groups)) {
  icd_code_library[[group_name]] <- list(
    group = condition_groups[[group_name]],
    description = paste0("Group: ", paste(condition_groups[[group_name]], collapse = ", "))
  )
}

# ==============================================================================
# Save as Package Data
# ==============================================================================

message("\nSaving icd_code_library.rda...")
usethis::use_data(icd_code_library, overwrite = TRUE)

message("\nLibrary built successfully!")
message("Available conditions: ", paste(names(icd_code_library), collapse = ", "))
