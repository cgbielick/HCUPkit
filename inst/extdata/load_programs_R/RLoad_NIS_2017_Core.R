# Load packages
library(readr)
library(labelled)
library(arrow)

# Read data
data <- read_fwf(
  "./Data/ASC/NIS_2017_Core.ASC",
  col_positions = fwf_positions(
    start = c(1, 4, 6, 8, 10, 12, 23, 25, 27, 30, 32, 35, 37, 39, 41, 44, 46, 51, 58, 65, 72, 79, 86, 93, 100, 107, 114, 121, 128, 135, 142, 149, 156, 163, 170, 177, 184, 191, 198, 205, 212, 219, 226, 233, 240, 247, 254, 261, 268, 275, 282, 289, 296, 303, 310, 317, 324, 331, 333, 335, 342, 349, 356, 363, 370, 377, 384, 391, 398, 405, 412, 419, 426, 433, 440, 447, 454, 461, 468, 475, 482, 489, 496, 503, 510, 520, 525, 527, 529, 533, 535, 538, 541, 544, 547, 550, 553, 556, 559, 562, 565, 568, 571, 574, 577, 580, 583, 586, 589, 592, 595, 598, 601, 604, 607, 610, 613, 615, 617, 627, 629, 631, 635),
    end = c(3, 5, 7, 9, 11, 22, 24, 26, 29, 31, 34, 36, 38, 40, 43, 45, 50, 57, 64, 71, 78, 85, 92, 99, 106, 113, 120, 127, 134, 141, 148, 155, 162, 169, 176, 183, 190, 197, 204, 211, 218, 225, 232, 239, 246, 253, 260, 267, 274, 281, 288, 295, 302, 309, 316, 323, 330, 332, 334, 341, 348, 355, 362, 369, 376, 383, 390, 397, 404, 411, 418, 425, 432, 439, 446, 453, 460, 467, 474, 481, 488, 495, 502, 509, 519, 524, 526, 528, 532, 534, 537, 540, 543, 546, 549, 552, 555, 558, 561, 564, 567, 570, 573, 576, 579, 582, 585, 588, 591, 594, 597, 600, 603, 606, 609, 612, 614, 616, 626, 628, 630, 634, 636),
    col_names = c("AGE", "AGE_NEONATE", "AMONTH", "AWEEKEND", "DIED", "DISCWT", "DISPUNIFORM", "DQTR", "DRG", "DRGVER", "DRG_NoPOA", "DXVER", "ELECTIVE", "FEMALE", "HCUP_ED", "HOSP_DIVISION", "HOSP_NIS", "I10_DX1", "I10_DX2", "I10_DX3", "I10_DX4", "I10_DX5", "I10_DX6", "I10_DX7", "I10_DX8", "I10_DX9", "I10_DX10", "I10_DX11", "I10_DX12", "I10_DX13", "I10_DX14", "I10_DX15", "I10_DX16", "I10_DX17", "I10_DX18", "I10_DX19", "I10_DX20", "I10_DX21", "I10_DX22", "I10_DX23", "I10_DX24", "I10_DX25", "I10_DX26", "I10_DX27", "I10_DX28", "I10_DX29", "I10_DX30", "I10_DX31", "I10_DX32", "I10_DX33", "I10_DX34", "I10_DX35", "I10_DX36", "I10_DX37", "I10_DX38", "I10_DX39", "I10_DX40", "I10_NDX", "I10_NPR", "I10_PR1", "I10_PR2", "I10_PR3", "I10_PR4", "I10_PR5", "I10_PR6", "I10_PR7", "I10_PR8", "I10_PR9", "I10_PR10", "I10_PR11", "I10_PR12", "I10_PR13", "I10_PR14", "I10_PR15", "I10_PR16", "I10_PR17", "I10_PR18", "I10_PR19", "I10_PR20", "I10_PR21", "I10_PR22", "I10_PR23", "I10_PR24", "I10_PR25", "KEY_NIS", "LOS", "MDC", "MDC_NoPOA", "NIS_STRATUM", "PAY1", "PL_NCHS", "PRDAY1", "PRDAY2", "PRDAY3", "PRDAY4", "PRDAY5", "PRDAY6", "PRDAY7", "PRDAY8", "PRDAY9", "PRDAY10", "PRDAY11", "PRDAY12", "PRDAY13", "PRDAY14", "PRDAY15", "PRDAY16", "PRDAY17", "PRDAY18", "PRDAY19", "PRDAY20", "PRDAY21", "PRDAY22", "PRDAY23", "PRDAY24", "PRDAY25", "PRVER", "RACE", "TOTCHG", "TRAN_IN", "TRAN_OUT", "YEAR", "ZIPINC_QRTL")
  ),
  col_types = cols(
    AGE = col_integer(),
    AGE_NEONATE = col_integer(),
    AMONTH = col_integer(),
    AWEEKEND = col_integer(),
    DIED = col_integer(),
    DISCWT = col_double(),
    DISPUNIFORM = col_integer(),
    DQTR = col_integer(),
    DRG = col_integer(),
    DRGVER = col_integer(),
    DRG_NoPOA = col_integer(),
    DXVER = col_integer(),
    ELECTIVE = col_integer(),
    FEMALE = col_integer(),
    HCUP_ED = col_integer(),
    HOSP_DIVISION = col_integer(),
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
    I10_DX31 = col_character(),
    I10_DX32 = col_character(),
    I10_DX33 = col_character(),
    I10_DX34 = col_character(),
    I10_DX35 = col_character(),
    I10_DX36 = col_character(),
    I10_DX37 = col_character(),
    I10_DX38 = col_character(),
    I10_DX39 = col_character(),
    I10_DX40 = col_character(),
    I10_NDX = col_integer(),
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
    I10_PR16 = col_character(),
    I10_PR17 = col_character(),
    I10_PR18 = col_character(),
    I10_PR19 = col_character(),
    I10_PR20 = col_character(),
    I10_PR21 = col_character(),
    I10_PR22 = col_character(),
    I10_PR23 = col_character(),
    I10_PR24 = col_character(),
    I10_PR25 = col_character(),
    KEY_NIS = col_double(),
    LOS = col_integer(),
    MDC = col_integer(),
    MDC_NoPOA = col_integer(),
    NIS_STRATUM = col_integer(),
    PAY1 = col_integer(),
    PL_NCHS = col_integer(),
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
    PRDAY16 = col_integer(),
    PRDAY17 = col_integer(),
    PRDAY18 = col_integer(),
    PRDAY19 = col_integer(),
    PRDAY20 = col_integer(),
    PRDAY21 = col_integer(),
    PRDAY22 = col_integer(),
    PRDAY23 = col_integer(),
    PRDAY24 = col_integer(),
    PRDAY25 = col_integer(),
    PRVER = col_integer(),
    RACE = col_integer(),
    TOTCHG = col_double(),
    TRAN_IN = col_integer(),
    TRAN_OUT = col_integer(),
    YEAR = col_integer(),
    ZIPINC_QRTL = col_integer()
  )
)

# Assign labels
var_label(data$AGE) <- "Age in years at admission"
var_label(data$AGE_NEONATE) <- "Neonatal age (first 28 days after birth) indicator"
var_label(data$AMONTH) <- "Admission month"
var_label(data$AWEEKEND) <- "Admission day is a weekend"
var_label(data$DIED) <- "Died during hospitalization"
var_label(data$DISCWT) <- "NIS discharge weight"
var_label(data$DISPUNIFORM) <- "Disposition of patient (uniform)"
var_label(data$DQTR) <- "Discharge quarter"
var_label(data$DRG) <- "DRG in effect on discharge date"
var_label(data$DRGVER) <- "DRG grouper version used on discharge date"
var_label(data$DRG_NoPOA) <- "DRG in use on discharge date, calculated without POA"
var_label(data$DXVER) <- "Diagnosis Version"
var_label(data$ELECTIVE) <- "Elective versus non-elective admission"
var_label(data$FEMALE) <- "Indicator of sex"
var_label(data$HCUP_ED) <- "HCUP Emergency Department service indicator"
var_label(data$HOSP_DIVISION) <- "Census Division of hospital"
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
var_label(data$I10_DX31) <- "ICD-10-CM Diagnosis 31"
var_label(data$I10_DX32) <- "ICD-10-CM Diagnosis 32"
var_label(data$I10_DX33) <- "ICD-10-CM Diagnosis 33"
var_label(data$I10_DX34) <- "ICD-10-CM Diagnosis 34"
var_label(data$I10_DX35) <- "ICD-10-CM Diagnosis 35"
var_label(data$I10_DX36) <- "ICD-10-CM Diagnosis 36"
var_label(data$I10_DX37) <- "ICD-10-CM Diagnosis 37"
var_label(data$I10_DX38) <- "ICD-10-CM Diagnosis 38"
var_label(data$I10_DX39) <- "ICD-10-CM Diagnosis 39"
var_label(data$I10_DX40) <- "ICD-10-CM Diagnosis 40"
var_label(data$I10_NDX) <- "ICD-10-CM Number of diagnoses on this record"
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
var_label(data$I10_PR16) <- "ICD-10-PCS Procedure 16"
var_label(data$I10_PR17) <- "ICD-10-PCS Procedure 17"
var_label(data$I10_PR18) <- "ICD-10-PCS Procedure 18"
var_label(data$I10_PR19) <- "ICD-10-PCS Procedure 19"
var_label(data$I10_PR20) <- "ICD-10-PCS Procedure 20"
var_label(data$I10_PR21) <- "ICD-10-PCS Procedure 21"
var_label(data$I10_PR22) <- "ICD-10-PCS Procedure 22"
var_label(data$I10_PR23) <- "ICD-10-PCS Procedure 23"
var_label(data$I10_PR24) <- "ICD-10-PCS Procedure 24"
var_label(data$I10_PR25) <- "ICD-10-PCS Procedure 25"
var_label(data$KEY_NIS) <- "NIS record number"
var_label(data$LOS) <- "Length of stay (cleaned)"
var_label(data$MDC) <- "MDC in effect on discharge date"
var_label(data$MDC_NoPOA) <- "MDC in use on discharge date, calculated without POA"
var_label(data$NIS_STRATUM) <- "NIS hospital stratum"
var_label(data$PAY1) <- "Primary expected payer (uniform)"
var_label(data$PL_NCHS) <- "Patient Location: NCHS Urban-Rural Code"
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
var_label(data$PRDAY16) <- "Number of days from admission to I10_PR16"
var_label(data$PRDAY17) <- "Number of days from admission to I10_PR17"
var_label(data$PRDAY18) <- "Number of days from admission to I10_PR18"
var_label(data$PRDAY19) <- "Number of days from admission to I10_PR19"
var_label(data$PRDAY20) <- "Number of days from admission to I10_PR20"
var_label(data$PRDAY21) <- "Number of days from admission to I10_PR21"
var_label(data$PRDAY22) <- "Number of days from admission to I10_PR22"
var_label(data$PRDAY23) <- "Number of days from admission to I10_PR23"
var_label(data$PRDAY24) <- "Number of days from admission to I10_PR24"
var_label(data$PRDAY25) <- "Number of days from admission to I10_PR25"
var_label(data$PRVER) <- "Procedure Version"
var_label(data$RACE) <- "Race (uniform)"
var_label(data$TOTCHG) <- "Total charges (cleaned)"
var_label(data$TRAN_IN) <- "Transfer in indicator"
var_label(data$TRAN_OUT) <- "Transfer out indicator"
var_label(data$YEAR) <- "Calendar year"
var_label(data$ZIPINC_QRTL) <- "Median household income national quartile for patient ZIP Code"

# Convert special values to NA
data$AGE[data$AGE %in% c(-99, -88, -66)] <- NA
data$AGE_NEONATE[data$AGE_NEONATE %in% c(-9, -8, -6, -5)] <- NA
data$AMONTH[data$AMONTH %in% c(-9, -8, -6, -5)] <- NA
data$AWEEKEND[data$AWEEKEND %in% c(-9, -8, -6, -5)] <- NA
data$DIED[data$DIED %in% c(-9, -8, -6, -5)] <- NA
data$DISCWT[data$DISCWT %in% c(-99.9999999, -88.8888888, -66.6666666)] <- NA
data$DISPUNIFORM[data$DISPUNIFORM %in% c(-9, -8, -6, -5)] <- NA
data$DQTR[data$DQTR %in% c(-9, -8, -6, -5)] <- NA
data$DRG[data$DRG %in% c(-99, -88, -66)] <- NA
data$DRGVER[data$DRGVER %in% c(-9, -8, -6, -5)] <- NA
data$DRG_NoPOA[data$DRG_NoPOA %in% c(-99, -88, -66)] <- NA
data$DXVER[data$DXVER %in% c(-9, -8, -6, -5)] <- NA
data$ELECTIVE[data$ELECTIVE %in% c(-9, -8, -6, -5)] <- NA
data$FEMALE[data$FEMALE %in% c(-9, -8, -6, -5)] <- NA
data$HCUP_ED[data$HCUP_ED %in% c(-99, -88, -66)] <- NA
data$HOSP_DIVISION[data$HOSP_DIVISION %in% c(-9, -8, -6, -5)] <- NA
data$HOSP_NIS[data$HOSP_NIS %in% c(-9999, -8888, -6666)] <- NA
data$I10_NDX[data$I10_NDX %in% c(-9, -8, -6, -5)] <- NA
data$I10_NPR[data$I10_NPR %in% c(-9, -8, -6, -5)] <- NA
data$KEY_NIS[data$KEY_NIS %in% c(-999999999, -888888888, -666666666)] <- NA
data$LOS[data$LOS %in% c(-9999, -8888, -6666)] <- NA
data$MDC[data$MDC %in% c(-9, -8, -6, -5)] <- NA
data$MDC_NoPOA[data$MDC_NoPOA %in% c(-9, -8, -6, -5)] <- NA
data$NIS_STRATUM[data$NIS_STRATUM %in% c(-999, -888, -666)] <- NA
data$PAY1[data$PAY1 %in% c(-9, -8, -6, -5)] <- NA
data$PL_NCHS[data$PL_NCHS %in% c(-99, -88, -66)] <- NA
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
data$PRDAY16[data$PRDAY16 %in% c(-99, -88, -66)] <- NA
data$PRDAY17[data$PRDAY17 %in% c(-99, -88, -66)] <- NA
data$PRDAY18[data$PRDAY18 %in% c(-99, -88, -66)] <- NA
data$PRDAY19[data$PRDAY19 %in% c(-99, -88, -66)] <- NA
data$PRDAY20[data$PRDAY20 %in% c(-99, -88, -66)] <- NA
data$PRDAY21[data$PRDAY21 %in% c(-99, -88, -66)] <- NA
data$PRDAY22[data$PRDAY22 %in% c(-99, -88, -66)] <- NA
data$PRDAY23[data$PRDAY23 %in% c(-99, -88, -66)] <- NA
data$PRDAY24[data$PRDAY24 %in% c(-99, -88, -66)] <- NA
data$PRDAY25[data$PRDAY25 %in% c(-99, -88, -66)] <- NA
data$PRVER[data$PRVER %in% c(-9, -8, -6, -5)] <- NA
data$RACE[data$RACE %in% c(-9, -8, -6, -5)] <- NA
data$TOTCHG[data$TOTCHG %in% c(-999999999, -888888888, -666666666)] <- NA
data$TRAN_IN[data$TRAN_IN %in% c(-9, -8, -6, -5)] <- NA
data$TRAN_OUT[data$TRAN_OUT %in% c(-9, -8, -6, -5)] <- NA
data$YEAR[data$YEAR %in% c(-999, -888, -666)] <- NA
data$ZIPINC_QRTL[data$ZIPINC_QRTL %in% c(-9, -8, -6, -5)] <- NA

# Save as Parquet
write_parquet(data, "./Data/parquet/NIS_2017_Core.parquet")
