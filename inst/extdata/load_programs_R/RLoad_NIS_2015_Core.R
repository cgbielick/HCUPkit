# Load packages
library(readr)
library(labelled)
library(arrow)

# Read data
data <- read_fwf(
  "./Data/ASC/NIS_2015_Core.ASC",
  col_positions = fwf_positions(
    start = c(1, 4, 6, 8, 10, 12, 23, 25, 27, 29, 31, 34, 36, 41, 51, 56, 60, 62, 65, 67, 77, 79, 81, 85),
    end = c(3, 5, 7, 9, 11, 22, 24, 26, 28, 30, 33, 35, 40, 50, 55, 59, 61, 64, 66, 76, 78, 80, 84, 86),
    col_names = c("AGE", "AGE_NEONATE", "AMONTH", "AWEEKEND", "DIED", "DISCWT", "DISPUNIFORM", "DQTR", "ELECTIVE", "FEMALE", "HCUP_ED", "HOSP_DIVISION", "HOSP_NIS", "KEY_NIS", "LOS", "NIS_STRATUM", "PAY1", "PL_NCHS", "RACE", "TOTCHG", "TRAN_IN", "TRAN_OUT", "YEAR", "ZIPINC_QRTL")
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
    ELECTIVE = col_integer(),
    FEMALE = col_integer(),
    HCUP_ED = col_integer(),
    HOSP_DIVISION = col_integer(),
    HOSP_NIS = col_integer(),
    KEY_NIS = col_double(),
    LOS = col_integer(),
    NIS_STRATUM = col_integer(),
    PAY1 = col_integer(),
    PL_NCHS = col_integer(),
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
var_label(data$ELECTIVE) <- "Elective versus non-elective admission"
var_label(data$FEMALE) <- "Indicator of sex"
var_label(data$HCUP_ED) <- "HCUP Emergency Department service indicator"
var_label(data$HOSP_DIVISION) <- "Census Division of hospital"
var_label(data$HOSP_NIS) <- "NIS hospital number"
var_label(data$KEY_NIS) <- "NIS record number"
var_label(data$LOS) <- "Length of stay (cleaned)"
var_label(data$NIS_STRATUM) <- "NIS hospital stratum"
var_label(data$PAY1) <- "Primary expected payer (uniform)"
var_label(data$PL_NCHS) <- "Patient Location: NCHS Urban-Rural Code"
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
data$ELECTIVE[data$ELECTIVE %in% c(-9, -8, -6, -5)] <- NA
data$FEMALE[data$FEMALE %in% c(-9, -8, -6, -5)] <- NA
data$HCUP_ED[data$HCUP_ED %in% c(-99, -88, -66)] <- NA
data$HOSP_DIVISION[data$HOSP_DIVISION %in% c(-9, -8, -6, -5)] <- NA
data$HOSP_NIS[data$HOSP_NIS %in% c(-9999, -8888, -6666)] <- NA
data$KEY_NIS[data$KEY_NIS %in% c(-999999999, -888888888, -666666666)] <- NA
data$LOS[data$LOS %in% c(-9999, -8888, -6666)] <- NA
data$NIS_STRATUM[data$NIS_STRATUM %in% c(-999, -888, -666)] <- NA
data$PAY1[data$PAY1 %in% c(-9, -8, -6, -5)] <- NA
data$PL_NCHS[data$PL_NCHS %in% c(-99, -88, -66)] <- NA
data$RACE[data$RACE %in% c(-9, -8, -6, -5)] <- NA
data$TOTCHG[data$TOTCHG %in% c(-999999999, -888888888, -666666666)] <- NA
data$TRAN_IN[data$TRAN_IN %in% c(-9, -8, -6, -5)] <- NA
data$TRAN_OUT[data$TRAN_OUT %in% c(-9, -8, -6, -5)] <- NA
data$YEAR[data$YEAR %in% c(-999, -888, -666)] <- NA
data$ZIPINC_QRTL[data$ZIPINC_QRTL %in% c(-9, -8, -6, -5)] <- NA

# Save as Parquet
write_parquet(data, "./Data/parquet/NIS_2015_Core.parquet")
