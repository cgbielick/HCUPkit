# Load packages
library(readr)
library(labelled)
library(arrow)

# Read data
data <- read_fwf(
  "./Data/ASC/NIS_2014_Core.ASC",
  col_positions = fwf_positions(
    start = c(1, 4, 6, 8, 10, 12, 23, 25, 27, 30, 33, 35, 38, 43, 48, 53, 58, 63, 68, 73, 78, 83, 88, 93, 98, 103, 108, 113, 118, 123, 128, 133, 138, 143, 148, 153, 158, 163, 168, 173, 178, 183, 188, 191, 194, 197, 200, 203, 206, 209, 212, 215, 218, 221, 224, 227, 230, 233, 236, 239, 242, 245, 248, 251, 254, 257, 260, 263, 266, 269, 272, 275, 278, 283, 288, 293, 298, 300, 304, 308, 312, 316, 318, 321, 323, 325, 330, 340, 345, 347, 349, 351, 353, 355, 358, 360, 364, 366, 368, 370, 373, 377, 381, 385, 389, 393, 397, 401, 405, 409, 413, 417, 421, 425, 429, 433, 436, 439, 442, 445, 448, 451, 454, 457, 460, 463, 466, 469, 472, 475, 478, 481, 484, 487, 490, 493, 496, 499, 502, 505, 508, 511, 514, 517, 520, 523, 525, 528, 538, 540, 542, 546),
    end = c(3, 5, 7, 9, 11, 22, 24, 26, 29, 32, 34, 37, 42, 47, 52, 57, 62, 67, 72, 77, 82, 87, 92, 97, 102, 107, 112, 117, 122, 127, 132, 137, 142, 147, 152, 157, 162, 167, 172, 177, 182, 187, 190, 193, 196, 199, 202, 205, 208, 211, 214, 217, 220, 223, 226, 229, 232, 235, 238, 241, 244, 247, 250, 253, 256, 259, 262, 265, 268, 271, 274, 277, 282, 287, 292, 297, 299, 303, 307, 311, 315, 317, 320, 322, 324, 329, 339, 344, 346, 348, 350, 352, 354, 357, 359, 363, 365, 367, 369, 372, 376, 380, 384, 388, 392, 396, 400, 404, 408, 412, 416, 420, 424, 428, 432, 435, 438, 441, 444, 447, 450, 453, 456, 459, 462, 465, 468, 471, 474, 477, 480, 483, 486, 489, 492, 495, 498, 501, 504, 507, 510, 513, 516, 519, 522, 524, 527, 537, 539, 541, 545, 547),
    col_names = c("AGE", "AGE_NEONATE", "AMONTH", "AWEEKEND", "DIED", "DISCWT", "DISPUNIFORM", "DQTR", "DRG", "DRG24", "DRGVER", "DRG_NoPOA", "DX1", "DX2", "DX3", "DX4", "DX5", "DX6", "DX7", "DX8", "DX9", "DX10", "DX11", "DX12", "DX13", "DX14", "DX15", "DX16", "DX17", "DX18", "DX19", "DX20", "DX21", "DX22", "DX23", "DX24", "DX25", "DX26", "DX27", "DX28", "DX29", "DX30", "DXCCS1", "DXCCS2", "DXCCS3", "DXCCS4", "DXCCS5", "DXCCS6", "DXCCS7", "DXCCS8", "DXCCS9", "DXCCS10", "DXCCS11", "DXCCS12", "DXCCS13", "DXCCS14", "DXCCS15", "DXCCS16", "DXCCS17", "DXCCS18", "DXCCS19", "DXCCS20", "DXCCS21", "DXCCS22", "DXCCS23", "DXCCS24", "DXCCS25", "DXCCS26", "DXCCS27", "DXCCS28", "DXCCS29", "DXCCS30", "ECODE1", "ECODE2", "ECODE3", "ECODE4", "ELECTIVE", "E_CCS1", "E_CCS2", "E_CCS3", "E_CCS4", "FEMALE", "HCUP_ED", "HOSPBRTH", "HOSP_DIVISION", "HOSP_NIS", "KEY_NIS", "LOS", "MDC", "MDC24", "MDC_NoPOA", "NCHRONIC", "NDX", "NECODE", "NEOMAT", "NIS_STRATUM", "NPR", "ORPROC", "PAY1", "PL_NCHS", "PR1", "PR2", "PR3", "PR4", "PR5", "PR6", "PR7", "PR8", "PR9", "PR10", "PR11", "PR12", "PR13", "PR14", "PR15", "PRCCS1", "PRCCS2", "PRCCS3", "PRCCS4", "PRCCS5", "PRCCS6", "PRCCS7", "PRCCS8", "PRCCS9", "PRCCS10", "PRCCS11", "PRCCS12", "PRCCS13", "PRCCS14", "PRCCS15", "PRDAY1", "PRDAY2", "PRDAY3", "PRDAY4", "PRDAY5", "PRDAY6", "PRDAY7", "PRDAY8", "PRDAY9", "PRDAY10", "PRDAY11", "PRDAY12", "PRDAY13", "PRDAY14", "PRDAY15", "RACE", "SERVICELINE", "TOTCHG", "TRAN_IN", "TRAN_OUT", "YEAR", "ZIPINC_QRTL")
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
    DRG24 = col_integer(),
    DRGVER = col_integer(),
    DRG_NoPOA = col_integer(),
    DX1 = col_character(),
    DX2 = col_character(),
    DX3 = col_character(),
    DX4 = col_character(),
    DX5 = col_character(),
    DX6 = col_character(),
    DX7 = col_character(),
    DX8 = col_character(),
    DX9 = col_character(),
    DX10 = col_character(),
    DX11 = col_character(),
    DX12 = col_character(),
    DX13 = col_character(),
    DX14 = col_character(),
    DX15 = col_character(),
    DX16 = col_character(),
    DX17 = col_character(),
    DX18 = col_character(),
    DX19 = col_character(),
    DX20 = col_character(),
    DX21 = col_character(),
    DX22 = col_character(),
    DX23 = col_character(),
    DX24 = col_character(),
    DX25 = col_character(),
    DX26 = col_character(),
    DX27 = col_character(),
    DX28 = col_character(),
    DX29 = col_character(),
    DX30 = col_character(),
    DXCCS1 = col_integer(),
    DXCCS2 = col_integer(),
    DXCCS3 = col_integer(),
    DXCCS4 = col_integer(),
    DXCCS5 = col_integer(),
    DXCCS6 = col_integer(),
    DXCCS7 = col_integer(),
    DXCCS8 = col_integer(),
    DXCCS9 = col_integer(),
    DXCCS10 = col_integer(),
    DXCCS11 = col_integer(),
    DXCCS12 = col_integer(),
    DXCCS13 = col_integer(),
    DXCCS14 = col_integer(),
    DXCCS15 = col_integer(),
    DXCCS16 = col_integer(),
    DXCCS17 = col_integer(),
    DXCCS18 = col_integer(),
    DXCCS19 = col_integer(),
    DXCCS20 = col_integer(),
    DXCCS21 = col_integer(),
    DXCCS22 = col_integer(),
    DXCCS23 = col_integer(),
    DXCCS24 = col_integer(),
    DXCCS25 = col_integer(),
    DXCCS26 = col_integer(),
    DXCCS27 = col_integer(),
    DXCCS28 = col_integer(),
    DXCCS29 = col_integer(),
    DXCCS30 = col_integer(),
    ECODE1 = col_character(),
    ECODE2 = col_character(),
    ECODE3 = col_character(),
    ECODE4 = col_character(),
    ELECTIVE = col_integer(),
    E_CCS1 = col_integer(),
    E_CCS2 = col_integer(),
    E_CCS3 = col_integer(),
    E_CCS4 = col_integer(),
    FEMALE = col_integer(),
    HCUP_ED = col_integer(),
    HOSPBRTH = col_integer(),
    HOSP_DIVISION = col_integer(),
    HOSP_NIS = col_integer(),
    KEY_NIS = col_double(),
    LOS = col_integer(),
    MDC = col_integer(),
    MDC24 = col_integer(),
    MDC_NoPOA = col_integer(),
    NCHRONIC = col_integer(),
    NDX = col_integer(),
    NECODE = col_integer(),
    NEOMAT = col_integer(),
    NIS_STRATUM = col_integer(),
    NPR = col_integer(),
    ORPROC = col_integer(),
    PAY1 = col_integer(),
    PL_NCHS = col_integer(),
    PR1 = col_character(),
    PR2 = col_character(),
    PR3 = col_character(),
    PR4 = col_character(),
    PR5 = col_character(),
    PR6 = col_character(),
    PR7 = col_character(),
    PR8 = col_character(),
    PR9 = col_character(),
    PR10 = col_character(),
    PR11 = col_character(),
    PR12 = col_character(),
    PR13 = col_character(),
    PR14 = col_character(),
    PR15 = col_character(),
    PRCCS1 = col_integer(),
    PRCCS2 = col_integer(),
    PRCCS3 = col_integer(),
    PRCCS4 = col_integer(),
    PRCCS5 = col_integer(),
    PRCCS6 = col_integer(),
    PRCCS7 = col_integer(),
    PRCCS8 = col_integer(),
    PRCCS9 = col_integer(),
    PRCCS10 = col_integer(),
    PRCCS11 = col_integer(),
    PRCCS12 = col_integer(),
    PRCCS13 = col_integer(),
    PRCCS14 = col_integer(),
    PRCCS15 = col_integer(),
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
    RACE = col_integer(),
    SERVICELINE = col_integer(),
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
var_label(data$DRG24) <- "DRG, version 24"
var_label(data$DRGVER) <- "DRG grouper version used on discharge date"
var_label(data$DRG_NoPOA) <- "DRG in use on discharge date, calculated without POA"
var_label(data$DX1) <- "Diagnosis 1"
var_label(data$DX2) <- "Diagnosis 2"
var_label(data$DX3) <- "Diagnosis 3"
var_label(data$DX4) <- "Diagnosis 4"
var_label(data$DX5) <- "Diagnosis 5"
var_label(data$DX6) <- "Diagnosis 6"
var_label(data$DX7) <- "Diagnosis 7"
var_label(data$DX8) <- "Diagnosis 8"
var_label(data$DX9) <- "Diagnosis 9"
var_label(data$DX10) <- "Diagnosis 10"
var_label(data$DX11) <- "Diagnosis 11"
var_label(data$DX12) <- "Diagnosis 12"
var_label(data$DX13) <- "Diagnosis 13"
var_label(data$DX14) <- "Diagnosis 14"
var_label(data$DX15) <- "Diagnosis 15"
var_label(data$DX16) <- "Diagnosis 16"
var_label(data$DX17) <- "Diagnosis 17"
var_label(data$DX18) <- "Diagnosis 18"
var_label(data$DX19) <- "Diagnosis 19"
var_label(data$DX20) <- "Diagnosis 20"
var_label(data$DX21) <- "Diagnosis 21"
var_label(data$DX22) <- "Diagnosis 22"
var_label(data$DX23) <- "Diagnosis 23"
var_label(data$DX24) <- "Diagnosis 24"
var_label(data$DX25) <- "Diagnosis 25"
var_label(data$DX26) <- "Diagnosis 26"
var_label(data$DX27) <- "Diagnosis 27"
var_label(data$DX28) <- "Diagnosis 28"
var_label(data$DX29) <- "Diagnosis 29"
var_label(data$DX30) <- "Diagnosis 30"
var_label(data$DXCCS1) <- "CCS: diagnosis 1"
var_label(data$DXCCS2) <- "CCS: diagnosis 2"
var_label(data$DXCCS3) <- "CCS: diagnosis 3"
var_label(data$DXCCS4) <- "CCS: diagnosis 4"
var_label(data$DXCCS5) <- "CCS: diagnosis 5"
var_label(data$DXCCS6) <- "CCS: diagnosis 6"
var_label(data$DXCCS7) <- "CCS: diagnosis 7"
var_label(data$DXCCS8) <- "CCS: diagnosis 8"
var_label(data$DXCCS9) <- "CCS: diagnosis 9"
var_label(data$DXCCS10) <- "CCS: diagnosis 10"
var_label(data$DXCCS11) <- "CCS: diagnosis 11"
var_label(data$DXCCS12) <- "CCS: diagnosis 12"
var_label(data$DXCCS13) <- "CCS: diagnosis 13"
var_label(data$DXCCS14) <- "CCS: diagnosis 14"
var_label(data$DXCCS15) <- "CCS: diagnosis 15"
var_label(data$DXCCS16) <- "CCS: diagnosis 16"
var_label(data$DXCCS17) <- "CCS: diagnosis 17"
var_label(data$DXCCS18) <- "CCS: diagnosis 18"
var_label(data$DXCCS19) <- "CCS: diagnosis 19"
var_label(data$DXCCS20) <- "CCS: diagnosis 20"
var_label(data$DXCCS21) <- "CCS: diagnosis 21"
var_label(data$DXCCS22) <- "CCS: diagnosis 22"
var_label(data$DXCCS23) <- "CCS: diagnosis 23"
var_label(data$DXCCS24) <- "CCS: diagnosis 24"
var_label(data$DXCCS25) <- "CCS: diagnosis 25"
var_label(data$DXCCS26) <- "CCS: diagnosis 26"
var_label(data$DXCCS27) <- "CCS: diagnosis 27"
var_label(data$DXCCS28) <- "CCS: diagnosis 28"
var_label(data$DXCCS29) <- "CCS: diagnosis 29"
var_label(data$DXCCS30) <- "CCS: diagnosis 30"
var_label(data$ECODE1) <- "E code 1"
var_label(data$ECODE2) <- "E code 2"
var_label(data$ECODE3) <- "E code 3"
var_label(data$ECODE4) <- "E code 4"
var_label(data$ELECTIVE) <- "Elective versus non-elective admission"
var_label(data$E_CCS1) <- "CCS: E Code 1"
var_label(data$E_CCS2) <- "CCS: E Code 2"
var_label(data$E_CCS3) <- "CCS: E Code 3"
var_label(data$E_CCS4) <- "CCS: E Code 4"
var_label(data$FEMALE) <- "Indicator of sex"
var_label(data$HCUP_ED) <- "HCUP Emergency Department service indicator"
var_label(data$HOSPBRTH) <- "Indicator of birth in this hospital"
var_label(data$HOSP_DIVISION) <- "Census Division of hospital"
var_label(data$HOSP_NIS) <- "NIS hospital number"
var_label(data$KEY_NIS) <- "NIS record number"
var_label(data$LOS) <- "Length of stay (cleaned)"
var_label(data$MDC) <- "MDC in effect on discharge date"
var_label(data$MDC24) <- "MDC, version 24"
var_label(data$MDC_NoPOA) <- "MDC in use on discharge date, calculated without POA"
var_label(data$NCHRONIC) <- "Number of chronic conditions"
var_label(data$NDX) <- "Number of diagnoses on this record"
var_label(data$NECODE) <- "Number of E codes on this record"
var_label(data$NEOMAT) <- "Neonatal and/or maternal DX and/or PR"
var_label(data$NIS_STRATUM) <- "NIS hospital stratum"
var_label(data$NPR) <- "Number of procedures on this record"
var_label(data$ORPROC) <- "Major operating room procedure indicator"
var_label(data$PAY1) <- "Primary expected payer (uniform)"
var_label(data$PL_NCHS) <- "Patient Location: NCHS Urban-Rural Code"
var_label(data$PR1) <- "Procedure 1"
var_label(data$PR2) <- "Procedure 2"
var_label(data$PR3) <- "Procedure 3"
var_label(data$PR4) <- "Procedure 4"
var_label(data$PR5) <- "Procedure 5"
var_label(data$PR6) <- "Procedure 6"
var_label(data$PR7) <- "Procedure 7"
var_label(data$PR8) <- "Procedure 8"
var_label(data$PR9) <- "Procedure 9"
var_label(data$PR10) <- "Procedure 10"
var_label(data$PR11) <- "Procedure 11"
var_label(data$PR12) <- "Procedure 12"
var_label(data$PR13) <- "Procedure 13"
var_label(data$PR14) <- "Procedure 14"
var_label(data$PR15) <- "Procedure 15"
var_label(data$PRCCS1) <- "CCS: procedure 1"
var_label(data$PRCCS2) <- "CCS: procedure 2"
var_label(data$PRCCS3) <- "CCS: procedure 3"
var_label(data$PRCCS4) <- "CCS: procedure 4"
var_label(data$PRCCS5) <- "CCS: procedure 5"
var_label(data$PRCCS6) <- "CCS: procedure 6"
var_label(data$PRCCS7) <- "CCS: procedure 7"
var_label(data$PRCCS8) <- "CCS: procedure 8"
var_label(data$PRCCS9) <- "CCS: procedure 9"
var_label(data$PRCCS10) <- "CCS: procedure 10"
var_label(data$PRCCS11) <- "CCS: procedure 11"
var_label(data$PRCCS12) <- "CCS: procedure 12"
var_label(data$PRCCS13) <- "CCS: procedure 13"
var_label(data$PRCCS14) <- "CCS: procedure 14"
var_label(data$PRCCS15) <- "CCS: procedure 15"
var_label(data$PRDAY1) <- "Number of days from admission to PR1"
var_label(data$PRDAY2) <- "Number of days from admission to PR2"
var_label(data$PRDAY3) <- "Number of days from admission to PR3"
var_label(data$PRDAY4) <- "Number of days from admission to PR4"
var_label(data$PRDAY5) <- "Number of days from admission to PR5"
var_label(data$PRDAY6) <- "Number of days from admission to PR6"
var_label(data$PRDAY7) <- "Number of days from admission to PR7"
var_label(data$PRDAY8) <- "Number of days from admission to PR8"
var_label(data$PRDAY9) <- "Number of days from admission to PR9"
var_label(data$PRDAY10) <- "Number of days from admission to PR10"
var_label(data$PRDAY11) <- "Number of days from admission to PR11"
var_label(data$PRDAY12) <- "Number of days from admission to PR12"
var_label(data$PRDAY13) <- "Number of days from admission to PR13"
var_label(data$PRDAY14) <- "Number of days from admission to PR14"
var_label(data$PRDAY15) <- "Number of days from admission to PR15"
var_label(data$RACE) <- "Race (uniform)"
var_label(data$SERVICELINE) <- "Hospital Service Line"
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
data$DRG24[data$DRG24 %in% c(-99, -88, -66)] <- NA
data$DRGVER[data$DRGVER %in% c(-9, -8, -6, -5)] <- NA
data$DRG_NoPOA[data$DRG_NoPOA %in% c(-99, -88, -66)] <- NA
data$DXCCS1[data$DXCCS1 %in% c(-99, -88, -66)] <- NA
data$DXCCS2[data$DXCCS2 %in% c(-99, -88, -66)] <- NA
data$DXCCS3[data$DXCCS3 %in% c(-99, -88, -66)] <- NA
data$DXCCS4[data$DXCCS4 %in% c(-99, -88, -66)] <- NA
data$DXCCS5[data$DXCCS5 %in% c(-99, -88, -66)] <- NA
data$DXCCS6[data$DXCCS6 %in% c(-99, -88, -66)] <- NA
data$DXCCS7[data$DXCCS7 %in% c(-99, -88, -66)] <- NA
data$DXCCS8[data$DXCCS8 %in% c(-99, -88, -66)] <- NA
data$DXCCS9[data$DXCCS9 %in% c(-99, -88, -66)] <- NA
data$DXCCS10[data$DXCCS10 %in% c(-99, -88, -66)] <- NA
data$DXCCS11[data$DXCCS11 %in% c(-99, -88, -66)] <- NA
data$DXCCS12[data$DXCCS12 %in% c(-99, -88, -66)] <- NA
data$DXCCS13[data$DXCCS13 %in% c(-99, -88, -66)] <- NA
data$DXCCS14[data$DXCCS14 %in% c(-99, -88, -66)] <- NA
data$DXCCS15[data$DXCCS15 %in% c(-99, -88, -66)] <- NA
data$DXCCS16[data$DXCCS16 %in% c(-99, -88, -66)] <- NA
data$DXCCS17[data$DXCCS17 %in% c(-99, -88, -66)] <- NA
data$DXCCS18[data$DXCCS18 %in% c(-99, -88, -66)] <- NA
data$DXCCS19[data$DXCCS19 %in% c(-99, -88, -66)] <- NA
data$DXCCS20[data$DXCCS20 %in% c(-99, -88, -66)] <- NA
data$DXCCS21[data$DXCCS21 %in% c(-99, -88, -66)] <- NA
data$DXCCS22[data$DXCCS22 %in% c(-99, -88, -66)] <- NA
data$DXCCS23[data$DXCCS23 %in% c(-99, -88, -66)] <- NA
data$DXCCS24[data$DXCCS24 %in% c(-99, -88, -66)] <- NA
data$DXCCS25[data$DXCCS25 %in% c(-99, -88, -66)] <- NA
data$DXCCS26[data$DXCCS26 %in% c(-99, -88, -66)] <- NA
data$DXCCS27[data$DXCCS27 %in% c(-99, -88, -66)] <- NA
data$DXCCS28[data$DXCCS28 %in% c(-99, -88, -66)] <- NA
data$DXCCS29[data$DXCCS29 %in% c(-99, -88, -66)] <- NA
data$DXCCS30[data$DXCCS30 %in% c(-99, -88, -66)] <- NA
data$ELECTIVE[data$ELECTIVE %in% c(-9, -8, -6, -5)] <- NA
data$E_CCS1[data$E_CCS1 %in% c(-999, -888, -666)] <- NA
data$E_CCS2[data$E_CCS2 %in% c(-999, -888, -666)] <- NA
data$E_CCS3[data$E_CCS3 %in% c(-999, -888, -666)] <- NA
data$E_CCS4[data$E_CCS4 %in% c(-999, -888, -666)] <- NA
data$FEMALE[data$FEMALE %in% c(-9, -8, -6, -5)] <- NA
data$HCUP_ED[data$HCUP_ED %in% c(-99, -88, -66)] <- NA
data$HOSPBRTH[data$HOSPBRTH %in% c(-9, -8, -6, -5)] <- NA
data$HOSP_DIVISION[data$HOSP_DIVISION %in% c(-9, -8, -6, -5)] <- NA
data$HOSP_NIS[data$HOSP_NIS %in% c(-9999, -8888, -6666)] <- NA
data$KEY_NIS[data$KEY_NIS %in% c(-999999999, -888888888, -666666666)] <- NA
data$LOS[data$LOS %in% c(-9999, -8888, -6666)] <- NA
data$MDC[data$MDC %in% c(-9, -8, -6, -5)] <- NA
data$MDC24[data$MDC24 %in% c(-9, -8, -6, -5)] <- NA
data$MDC_NoPOA[data$MDC_NoPOA %in% c(-9, -8, -6, -5)] <- NA
data$NCHRONIC[data$NCHRONIC %in% c(-9, -8, -6, -5)] <- NA
data$NDX[data$NDX %in% c(-9, -8, -6, -5)] <- NA
data$NECODE[data$NECODE %in% c(-99, -88, -66)] <- NA
data$NEOMAT[data$NEOMAT %in% c(-9, -8, -6, -5)] <- NA
data$NIS_STRATUM[data$NIS_STRATUM %in% c(-999, -888, -666)] <- NA
data$NPR[data$NPR %in% c(-9, -8, -6, -5)] <- NA
data$ORPROC[data$ORPROC %in% c(-9, -8, -6, -5)] <- NA
data$PAY1[data$PAY1 %in% c(-9, -8, -6, -5)] <- NA
data$PL_NCHS[data$PL_NCHS %in% c(-99, -88, -66)] <- NA
data$PRCCS1[data$PRCCS1 %in% c(-99, -88, -66)] <- NA
data$PRCCS2[data$PRCCS2 %in% c(-99, -88, -66)] <- NA
data$PRCCS3[data$PRCCS3 %in% c(-99, -88, -66)] <- NA
data$PRCCS4[data$PRCCS4 %in% c(-99, -88, -66)] <- NA
data$PRCCS5[data$PRCCS5 %in% c(-99, -88, -66)] <- NA
data$PRCCS6[data$PRCCS6 %in% c(-99, -88, -66)] <- NA
data$PRCCS7[data$PRCCS7 %in% c(-99, -88, -66)] <- NA
data$PRCCS8[data$PRCCS8 %in% c(-99, -88, -66)] <- NA
data$PRCCS9[data$PRCCS9 %in% c(-99, -88, -66)] <- NA
data$PRCCS10[data$PRCCS10 %in% c(-99, -88, -66)] <- NA
data$PRCCS11[data$PRCCS11 %in% c(-99, -88, -66)] <- NA
data$PRCCS12[data$PRCCS12 %in% c(-99, -88, -66)] <- NA
data$PRCCS13[data$PRCCS13 %in% c(-99, -88, -66)] <- NA
data$PRCCS14[data$PRCCS14 %in% c(-99, -88, -66)] <- NA
data$PRCCS15[data$PRCCS15 %in% c(-99, -88, -66)] <- NA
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
data$RACE[data$RACE %in% c(-9, -8, -6, -5)] <- NA
data$SERVICELINE[data$SERVICELINE %in% c(-99, -88, -66)] <- NA
data$TOTCHG[data$TOTCHG %in% c(-999999999, -888888888, -666666666)] <- NA
data$TRAN_IN[data$TRAN_IN %in% c(-9, -8, -6, -5)] <- NA
data$TRAN_OUT[data$TRAN_OUT %in% c(-9, -8, -6, -5)] <- NA
data$YEAR[data$YEAR %in% c(-999, -888, -666)] <- NA
data$ZIPINC_QRTL[data$ZIPINC_QRTL %in% c(-9, -8, -6, -5)] <- NA

# Save as Parquet
write_parquet(data, "./Data/parquet/NIS_2014_Core.parquet")
