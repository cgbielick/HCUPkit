# Load packages
library(readr)
library(labelled)
library(arrow)

# Read data
data <- read_fwf(
  "./Data/ASC/NIS_2015Q4_DX_PR_GRPS.ASC",
  col_positions = fwf_positions(
    start = c(1, 4, 7, 9, 11, 16, 23, 30, 37, 44, 51, 58, 65, 72, 79, 86, 93, 100, 107, 114, 121, 128, 135, 142, 149, 156, 163, 170, 177, 184, 191, 198, 205, 212, 219, 226, 233, 240, 247, 254, 256, 259, 261, 268, 275, 282, 289, 296, 303, 310, 317, 324, 331, 338, 345, 352, 359, 366, 376, 378, 380, 383, 386, 389, 392, 395, 398, 401, 404, 407, 410, 413, 416, 419, 422, 425),
    end = c(3, 6, 8, 10, 15, 22, 29, 36, 43, 50, 57, 64, 71, 78, 85, 92, 99, 106, 113, 120, 127, 134, 141, 148, 155, 162, 169, 176, 183, 190, 197, 204, 211, 218, 225, 232, 239, 246, 253, 255, 258, 260, 267, 274, 281, 288, 295, 302, 309, 316, 323, 330, 337, 344, 351, 358, 365, 375, 377, 379, 382, 385, 388, 391, 394, 397, 400, 403, 406, 409, 412, 415, 418, 421, 424, 426),
    col_names = c("DRG", "DRG_NoPOA", "DRGVER", "DXVER", "HOSP_NIS", "I10_DX1", "I10_DX2", "I10_DX3", "I10_DX4", "I10_DX5", "I10_DX6", "I10_DX7", "I10_DX8", "I10_DX9", "I10_DX10", "I10_DX11", "I10_DX12", "I10_DX13", "I10_DX14", "I10_DX15", "I10_DX16", "I10_DX17", "I10_DX18", "I10_DX19", "I10_DX20", "I10_DX21", "I10_DX22", "I10_DX23", "I10_DX24", "I10_DX25", "I10_DX26", "I10_DX27", "I10_DX28", "I10_DX29", "I10_DX30", "I10_ECAUSE1", "I10_ECAUSE2", "I10_ECAUSE3", "I10_ECAUSE4", "I10_NDX", "I10_NECAUSE", "I10_NPR", "I10_PR1", "I10_PR2", "I10_PR3", "I10_PR4", "I10_PR5", "I10_PR6", "I10_PR7", "I10_PR8", "I10_PR9", "I10_PR10", "I10_PR11", "I10_PR12", "I10_PR13", "I10_PR14", "I10_PR15", "KEY_NIS", "MDC", "MDC_NoPOA", "PRDAY1", "PRDAY2", "PRDAY3", "PRDAY4", "PRDAY5", "PRDAY6", "PRDAY7", "PRDAY8", "PRDAY9", "PRDAY10", "PRDAY11", "PRDAY12", "PRDAY13", "PRDAY14", "PRDAY15", "PRVER")
  ),
  col_types = cols(
    DRG = col_integer(),
    DRG_NoPOA = col_integer(),
    DRGVER = col_integer(),
    DXVER = col_integer(),
    HOSP_NIS = col_integer(),
    I10_DX1 = col_character(),
    I10_DX2 = col_character(),
    I10_DX3 = col_character(),
    I10_DX4 = col_character(),
    I10_DX5 = col_character(),
    I10_DX6 = col_character(),
    I10_DX7 = col_character(),
    I10_DX8 = col_character(),
    I10_DX9 = col_character(),
    I10_DX10 = col_character(),
    I10_DX11 = col_character(),
    I10_DX12 = col_character(),
    I10_DX13 = col_character(),
    I10_DX14 = col_character(),
    I10_DX15 = col_character(),
    I10_DX16 = col_character(),
    I10_DX17 = col_character(),
    I10_DX18 = col_character(),
    I10_DX19 = col_character(),
    I10_DX20 = col_character(),
    I10_DX21 = col_character(),
    I10_DX22 = col_character(),
    I10_DX23 = col_character(),
    I10_DX24 = col_character(),
    I10_DX25 = col_character(),
    I10_DX26 = col_character(),
    I10_DX27 = col_character(),
    I10_DX28 = col_character(),
    I10_DX29 = col_character(),
    I10_DX30 = col_character(),
    I10_ECAUSE1 = col_character(),
    I10_ECAUSE2 = col_character(),
    I10_ECAUSE3 = col_character(),
    I10_ECAUSE4 = col_character(),
    I10_NDX = col_integer(),
    I10_NECAUSE = col_integer(),
    I10_NPR = col_integer(),
    I10_PR1 = col_character(),
    I10_PR2 = col_character(),
    I10_PR3 = col_character(),
    I10_PR4 = col_character(),
    I10_PR5 = col_character(),
    I10_PR6 = col_character(),
    I10_PR7 = col_character(),
    I10_PR8 = col_character(),
    I10_PR9 = col_character(),
    I10_PR10 = col_character(),
    I10_PR11 = col_character(),
    I10_PR12 = col_character(),
    I10_PR13 = col_character(),
    I10_PR14 = col_character(),
    I10_PR15 = col_character(),
    KEY_NIS = col_double(),
    MDC = col_integer(),
    MDC_NoPOA = col_integer(),
    PRDAY1 = col_integer(),
    PRDAY2 = col_integer(),
    PRDAY3 = col_integer(),
    PRDAY4 = col_integer(),
    PRDAY5 = col_integer(),
    PRDAY6 = col_integer(),
    PRDAY7 = col_integer(),
    PRDAY8 = col_integer(),
    PRDAY9 = col_integer(),
    PRDAY10 = col_integer(),
    PRDAY11 = col_integer(),
    PRDAY12 = col_integer(),
    PRDAY13 = col_integer(),
    PRDAY14 = col_integer(),
    PRDAY15 = col_integer(),
    PRVER = col_integer()
  )
)

# Assign labels
var_label(data$DRG) <- "DRG in effect on discharge date"
var_label(data$DRG_NoPOA) <- "DRG in use on discharge date, calculated without POA"
var_label(data$DRGVER) <- "DRG grouper version used on discharge date"
var_label(data$DXVER) <- "Diagnosis Version"
var_label(data$HOSP_NIS) <- "NIS hospital number"
var_label(data$I10_DX1) <- "ICD-10-CM Diagnosis 1"
var_label(data$I10_DX2) <- "ICD-10-CM Diagnosis 2"
var_label(data$I10_DX3) <- "ICD-10-CM Diagnosis 3"
var_label(data$I10_DX4) <- "ICD-10-CM Diagnosis 4"
var_label(data$I10_DX5) <- "ICD-10-CM Diagnosis 5"
var_label(data$I10_DX6) <- "ICD-10-CM Diagnosis 6"
var_label(data$I10_DX7) <- "ICD-10-CM Diagnosis 7"
var_label(data$I10_DX8) <- "ICD-10-CM Diagnosis 8"
var_label(data$I10_DX9) <- "ICD-10-CM Diagnosis 9"
var_label(data$I10_DX10) <- "ICD-10-CM Diagnosis 10"
var_label(data$I10_DX11) <- "ICD-10-CM Diagnosis 11"
var_label(data$I10_DX12) <- "ICD-10-CM Diagnosis 12"
var_label(data$I10_DX13) <- "ICD-10-CM Diagnosis 13"
var_label(data$I10_DX14) <- "ICD-10-CM Diagnosis 14"
var_label(data$I10_DX15) <- "ICD-10-CM Diagnosis 15"
var_label(data$I10_DX16) <- "ICD-10-CM Diagnosis 16"
var_label(data$I10_DX17) <- "ICD-10-CM Diagnosis 17"
var_label(data$I10_DX18) <- "ICD-10-CM Diagnosis 18"
var_label(data$I10_DX19) <- "ICD-10-CM Diagnosis 19"
var_label(data$I10_DX20) <- "ICD-10-CM Diagnosis 20"
var_label(data$I10_DX21) <- "ICD-10-CM Diagnosis 21"
var_label(data$I10_DX22) <- "ICD-10-CM Diagnosis 22"
var_label(data$I10_DX23) <- "ICD-10-CM Diagnosis 23"
var_label(data$I10_DX24) <- "ICD-10-CM Diagnosis 24"
var_label(data$I10_DX25) <- "ICD-10-CM Diagnosis 25"
var_label(data$I10_DX26) <- "ICD-10-CM Diagnosis 26"
var_label(data$I10_DX27) <- "ICD-10-CM Diagnosis 27"
var_label(data$I10_DX28) <- "ICD-10-CM Diagnosis 28"
var_label(data$I10_DX29) <- "ICD-10-CM Diagnosis 29"
var_label(data$I10_DX30) <- "ICD-10-CM Diagnosis 30"
var_label(data$I10_ECAUSE1) <- "ICD-10-CM External cause 1"
var_label(data$I10_ECAUSE2) <- "ICD-10-CM External cause 2"
var_label(data$I10_ECAUSE3) <- "ICD-10-CM External cause 3"
var_label(data$I10_ECAUSE4) <- "ICD-10-CM External cause 4"
var_label(data$I10_NDX) <- "ICD-10-CM Number of diagnoses on this record"
var_label(data$I10_NECAUSE) <- "ICD-10-CM Number of external cause codes on this record"
var_label(data$I10_NPR) <- "ICD-10-PCS Number of procedures on this record"
var_label(data$I10_PR1) <- "ICD-10-PCS Procedure 1"
var_label(data$I10_PR2) <- "ICD-10-PCS Procedure 2"
var_label(data$I10_PR3) <- "ICD-10-PCS Procedure 3"
var_label(data$I10_PR4) <- "ICD-10-PCS Procedure 4"
var_label(data$I10_PR5) <- "ICD-10-PCS Procedure 5"
var_label(data$I10_PR6) <- "ICD-10-PCS Procedure 6"
var_label(data$I10_PR7) <- "ICD-10-PCS Procedure 7"
var_label(data$I10_PR8) <- "ICD-10-PCS Procedure 8"
var_label(data$I10_PR9) <- "ICD-10-PCS Procedure 9"
var_label(data$I10_PR10) <- "ICD-10-PCS Procedure 10"
var_label(data$I10_PR11) <- "ICD-10-PCS Procedure 11"
var_label(data$I10_PR12) <- "ICD-10-PCS Procedure 12"
var_label(data$I10_PR13) <- "ICD-10-PCS Procedure 13"
var_label(data$I10_PR14) <- "ICD-10-PCS Procedure 14"
var_label(data$I10_PR15) <- "ICD-10-PCS Procedure 15"
var_label(data$KEY_NIS) <- "NIS record number"
var_label(data$MDC) <- "MDC in effect on discharge date"
var_label(data$MDC_NoPOA) <- "MDC in use on discharge date, calculated without POA"
var_label(data$PRDAY1) <- "Number of days from admission to I10_PR1"
var_label(data$PRDAY2) <- "Number of days from admission to I10_PR2"
var_label(data$PRDAY3) <- "Number of days from admission to I10_PR3"
var_label(data$PRDAY4) <- "Number of days from admission to I10_PR4"
var_label(data$PRDAY5) <- "Number of days from admission to I10_PR5"
var_label(data$PRDAY6) <- "Number of days from admission to I10_PR6"
var_label(data$PRDAY7) <- "Number of days from admission to I10_PR7"
var_label(data$PRDAY8) <- "Number of days from admission to I10_PR8"
var_label(data$PRDAY9) <- "Number of days from admission to I10_PR9"
var_label(data$PRDAY10) <- "Number of days from admission to I10_PR10"
var_label(data$PRDAY11) <- "Number of days from admission to I10_PR11"
var_label(data$PRDAY12) <- "Number of days from admission to I10_PR12"
var_label(data$PRDAY13) <- "Number of days from admission to I10_PR13"
var_label(data$PRDAY14) <- "Number of days from admission to I10_PR14"
var_label(data$PRDAY15) <- "Number of days from admission to I10_PR15"
var_label(data$PRVER) <- "Procedure Version"

# Convert special values to NA
data$DRG[data$DRG %in% c(-99, -88, -66)] <- NA
data$DRG_NoPOA[data$DRG_NoPOA %in% c(-99, -88, -66)] <- NA
data$DRGVER[data$DRGVER %in% c(-9, -8, -6, -5)] <- NA
data$DXVER[data$DXVER %in% c(-9, -8, -6, -5)] <- NA
data$HOSP_NIS[data$HOSP_NIS %in% c(-9999, -8888, -6666)] <- NA
data$I10_NDX[data$I10_NDX %in% c(-9, -8, -6, -5)] <- NA
data$I10_NECAUSE[data$I10_NECAUSE %in% c(-99, -88, -66)] <- NA
data$I10_NPR[data$I10_NPR %in% c(-9, -8, -6, -5)] <- NA
data$KEY_NIS[data$KEY_NIS %in% c(-999999999, -888888888, -666666666)] <- NA
data$MDC[data$MDC %in% c(-9, -8, -6, -5)] <- NA
data$MDC_NoPOA[data$MDC_NoPOA %in% c(-9, -8, -6, -5)] <- NA
data$PRDAY1[data$PRDAY1 %in% c(-99, -88, -66)] <- NA
data$PRDAY2[data$PRDAY2 %in% c(-99, -88, -66)] <- NA
data$PRDAY3[data$PRDAY3 %in% c(-99, -88, -66)] <- NA
data$PRDAY4[data$PRDAY4 %in% c(-99, -88, -66)] <- NA
data$PRDAY5[data$PRDAY5 %in% c(-99, -88, -66)] <- NA
data$PRDAY6[data$PRDAY6 %in% c(-99, -88, -66)] <- NA
data$PRDAY7[data$PRDAY7 %in% c(-99, -88, -66)] <- NA
data$PRDAY8[data$PRDAY8 %in% c(-99, -88, -66)] <- NA
data$PRDAY9[data$PRDAY9 %in% c(-99, -88, -66)] <- NA
data$PRDAY10[data$PRDAY10 %in% c(-99, -88, -66)] <- NA
data$PRDAY11[data$PRDAY11 %in% c(-99, -88, -66)] <- NA
data$PRDAY12[data$PRDAY12 %in% c(-99, -88, -66)] <- NA
data$PRDAY13[data$PRDAY13 %in% c(-99, -88, -66)] <- NA
data$PRDAY14[data$PRDAY14 %in% c(-99, -88, -66)] <- NA
data$PRDAY15[data$PRDAY15 %in% c(-99, -88, -66)] <- NA
data$PRVER[data$PRVER %in% c(-9, -8, -6, -5)] <- NA

# Save as Parquet
write_parquet(data, "./Data/parquet/NIS_2015Q4_DX_PR_GRPS.parquet")
