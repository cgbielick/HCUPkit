# Load packages
library(readr)
library(labelled)
library(arrow)

# Read data
data <- read_fwf(
  "./Data/ASC/NIS_2015Q1Q3_Severity.ASC",
  col_positions = fwf_positions(
    start = c(1, 5, 7, 9, 11, 13, 15, 17, 19, 21, 23, 25, 27, 29, 31, 33, 35, 37, 39, 41, 43, 45, 47, 49, 51, 53, 55, 57, 59, 61, 63, 65, 67, 72),
    end = c(4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 26, 28, 30, 32, 34, 36, 38, 40, 42, 44, 46, 48, 50, 52, 54, 56, 58, 60, 62, 64, 66, 71, 81),
    col_names = c("APRDRG", "APRDRG_Risk_Mortality", "APRDRG_Severity", "CM_AIDS", "CM_ALCOHOL", "CM_ANEMDEF", "CM_ARTH", "CM_BLDLOSS", "CM_CHF", "CM_CHRNLUNG", "CM_COAG", "CM_DEPRESS", "CM_DM", "CM_DMCX", "CM_DRUG", "CM_HTN_C", "CM_HYPOTHY", "CM_LIVER", "CM_LYMPH", "CM_LYTES", "CM_METS", "CM_NEURO", "CM_OBESE", "CM_PARA", "CM_PERIVASC", "CM_PSYCH", "CM_PULMCIRC", "CM_RENLFAIL", "CM_TUMOR", "CM_ULCER", "CM_VALVE", "CM_WGHTLOSS", "HOSP_NIS", "KEY_NIS")
  ),
  col_types = cols(
    APRDRG = col_integer(),
    APRDRG_Risk_Mortality = col_integer(),
    APRDRG_Severity = col_integer(),
    CM_AIDS = col_integer(),
    CM_ALCOHOL = col_integer(),
    CM_ANEMDEF = col_integer(),
    CM_ARTH = col_integer(),
    CM_BLDLOSS = col_integer(),
    CM_CHF = col_integer(),
    CM_CHRNLUNG = col_integer(),
    CM_COAG = col_integer(),
    CM_DEPRESS = col_integer(),
    CM_DM = col_integer(),
    CM_DMCX = col_integer(),
    CM_DRUG = col_integer(),
    CM_HTN_C = col_integer(),
    CM_HYPOTHY = col_integer(),
    CM_LIVER = col_integer(),
    CM_LYMPH = col_integer(),
    CM_LYTES = col_integer(),
    CM_METS = col_integer(),
    CM_NEURO = col_integer(),
    CM_OBESE = col_integer(),
    CM_PARA = col_integer(),
    CM_PERIVASC = col_integer(),
    CM_PSYCH = col_integer(),
    CM_PULMCIRC = col_integer(),
    CM_RENLFAIL = col_integer(),
    CM_TUMOR = col_integer(),
    CM_ULCER = col_integer(),
    CM_VALVE = col_integer(),
    CM_WGHTLOSS = col_integer(),
    HOSP_NIS = col_integer(),
    KEY_NIS = col_double()
  )
)

# Assign labels
var_label(data$APRDRG) <- "All Patient Refined DRG"
var_label(data$APRDRG_Risk_Mortality) <- "All Patient Refined DRG: Risk of Mortality Subclass"
var_label(data$APRDRG_Severity) <- "All Patient Refined DRG: Severity of Illness Subclass"
var_label(data$CM_AIDS) <- "AHRQ comorbidity measure: Acquired immune deficiency syndrome"
var_label(data$CM_ALCOHOL) <- "AHRQ comorbidity measure: Alcohol abuse"
var_label(data$CM_ANEMDEF) <- "AHRQ comorbidity measure: Deficiency anemias"
var_label(data$CM_ARTH) <- "AHRQ comorbidity measure: Rheumatoid arthritis/collagen vascular diseases"
var_label(data$CM_BLDLOSS) <- "AHRQ comorbidity measure: Chronic blood loss anemia"
var_label(data$CM_CHF) <- "AHRQ comorbidity measure: Congestive heart failure"
var_label(data$CM_CHRNLUNG) <- "AHRQ comorbidity measure: Chronic pulmonary disease"
var_label(data$CM_COAG) <- "AHRQ comorbidity measure: Coagulopathy"
var_label(data$CM_DEPRESS) <- "AHRQ comorbidity measure: Depression"
var_label(data$CM_DM) <- "AHRQ comorbidity measure: Diabetes, uncomplicated"
var_label(data$CM_DMCX) <- "AHRQ comorbidity measure: Diabetes with chronic complications"
var_label(data$CM_DRUG) <- "AHRQ comorbidity measure: Drug abuse"
var_label(data$CM_HTN_C) <- "AHRQ comorbidity measure: Hypertension (combine uncomplicated and complicated)"
var_label(data$CM_HYPOTHY) <- "AHRQ comorbidity measure: Hypothyroidism"
var_label(data$CM_LIVER) <- "AHRQ comorbidity measure: Liver disease"
var_label(data$CM_LYMPH) <- "AHRQ comorbidity measure: Lymphoma"
var_label(data$CM_LYTES) <- "AHRQ comorbidity measure: Fluid and electrolyte disorders"
var_label(data$CM_METS) <- "AHRQ comorbidity measure: Metastatic cancer"
var_label(data$CM_NEURO) <- "AHRQ comorbidity measure: Other neurological disorders"
var_label(data$CM_OBESE) <- "AHRQ comorbidity measure: Obesity"
var_label(data$CM_PARA) <- "AHRQ comorbidity measure: Paralysis"
var_label(data$CM_PERIVASC) <- "AHRQ comorbidity measure: Peripheral vascular disorders"
var_label(data$CM_PSYCH) <- "AHRQ comorbidity measure: Psychoses"
var_label(data$CM_PULMCIRC) <- "AHRQ comorbidity measure: Pulmonary circulation disorders"
var_label(data$CM_RENLFAIL) <- "AHRQ comorbidity measure: Renal failure"
var_label(data$CM_TUMOR) <- "AHRQ comorbidity measure: Solid tumor without metastasis"
var_label(data$CM_ULCER) <- "AHRQ comorbidity measure: Peptic ulcer disease excluding bleeding"
var_label(data$CM_VALVE) <- "AHRQ comorbidity measure: Valvular disease"
var_label(data$CM_WGHTLOSS) <- "AHRQ comorbidity measure: Weight loss"
var_label(data$HOSP_NIS) <- "NIS hospital number"
var_label(data$KEY_NIS) <- "NIS record number"

# Convert special values to NA
data$APRDRG[data$APRDRG %in% c(-999, -888, -666)] <- NA
data$APRDRG_Risk_Mortality[data$APRDRG_Risk_Mortality %in% c(-9, -8, -6, -5)] <- NA
data$APRDRG_Severity[data$APRDRG_Severity %in% c(-9, -8, -6, -5)] <- NA
data$CM_AIDS[data$CM_AIDS %in% c(-9, -8, -6, -5)] <- NA
data$CM_ALCOHOL[data$CM_ALCOHOL %in% c(-9, -8, -6, -5)] <- NA
data$CM_ANEMDEF[data$CM_ANEMDEF %in% c(-9, -8, -6, -5)] <- NA
data$CM_ARTH[data$CM_ARTH %in% c(-9, -8, -6, -5)] <- NA
data$CM_BLDLOSS[data$CM_BLDLOSS %in% c(-9, -8, -6, -5)] <- NA
data$CM_CHF[data$CM_CHF %in% c(-9, -8, -6, -5)] <- NA
data$CM_CHRNLUNG[data$CM_CHRNLUNG %in% c(-9, -8, -6, -5)] <- NA
data$CM_COAG[data$CM_COAG %in% c(-9, -8, -6, -5)] <- NA
data$CM_DEPRESS[data$CM_DEPRESS %in% c(-9, -8, -6, -5)] <- NA
data$CM_DM[data$CM_DM %in% c(-9, -8, -6, -5)] <- NA
data$CM_DMCX[data$CM_DMCX %in% c(-9, -8, -6, -5)] <- NA
data$CM_DRUG[data$CM_DRUG %in% c(-9, -8, -6, -5)] <- NA
data$CM_HTN_C[data$CM_HTN_C %in% c(-9, -8, -6, -5)] <- NA
data$CM_HYPOTHY[data$CM_HYPOTHY %in% c(-9, -8, -6, -5)] <- NA
data$CM_LIVER[data$CM_LIVER %in% c(-9, -8, -6, -5)] <- NA
data$CM_LYMPH[data$CM_LYMPH %in% c(-9, -8, -6, -5)] <- NA
data$CM_LYTES[data$CM_LYTES %in% c(-9, -8, -6, -5)] <- NA
data$CM_METS[data$CM_METS %in% c(-9, -8, -6, -5)] <- NA
data$CM_NEURO[data$CM_NEURO %in% c(-9, -8, -6, -5)] <- NA
data$CM_OBESE[data$CM_OBESE %in% c(-9, -8, -6, -5)] <- NA
data$CM_PARA[data$CM_PARA %in% c(-9, -8, -6, -5)] <- NA
data$CM_PERIVASC[data$CM_PERIVASC %in% c(-9, -8, -6, -5)] <- NA
data$CM_PSYCH[data$CM_PSYCH %in% c(-9, -8, -6, -5)] <- NA
data$CM_PULMCIRC[data$CM_PULMCIRC %in% c(-9, -8, -6, -5)] <- NA
data$CM_RENLFAIL[data$CM_RENLFAIL %in% c(-9, -8, -6, -5)] <- NA
data$CM_TUMOR[data$CM_TUMOR %in% c(-9, -8, -6, -5)] <- NA
data$CM_ULCER[data$CM_ULCER %in% c(-9, -8, -6, -5)] <- NA
data$CM_VALVE[data$CM_VALVE %in% c(-9, -8, -6, -5)] <- NA
data$CM_WGHTLOSS[data$CM_WGHTLOSS %in% c(-9, -8, -6, -5)] <- NA
data$HOSP_NIS[data$HOSP_NIS %in% c(-9999, -8888, -6666)] <- NA
data$KEY_NIS[data$KEY_NIS %in% c(-999999999, -888888888, -666666666)] <- NA

# Save as Parquet
write_parquet(data, "./Data/parquet/NIS_2015Q1Q3_Severity.parquet")
