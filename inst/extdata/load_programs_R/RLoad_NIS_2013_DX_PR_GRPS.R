# Load packages
library(readr)
library(labelled)
library(arrow)

# Read data
data <- read_fwf(
  "./Data/ASC/NIS_2013_DX_PR_GRPS.ASC",
  col_positions = fwf_positions(
    start = c(1, 6, 16, 19, 22, 25, 28, 31, 34, 37, 40, 43, 46, 49, 52, 55, 58, 61, 64, 67, 70, 73, 76, 79, 82, 85, 88, 91, 94, 97, 100, 103, 106, 109, 112, 115, 118, 121, 124, 127, 130, 133, 136, 139, 142, 145, 148, 151, 154, 157, 160, 163, 166, 177, 188, 191, 194, 197, 200, 203, 206, 209, 212, 215, 218, 221, 224, 227, 230, 233),
    end = c(5, 15, 18, 21, 24, 27, 30, 33, 36, 39, 42, 45, 48, 51, 54, 57, 60, 63, 66, 69, 72, 75, 78, 81, 84, 87, 90, 93, 96, 99, 102, 105, 108, 111, 114, 117, 120, 123, 126, 129, 132, 135, 138, 141, 144, 147, 150, 153, 156, 159, 162, 165, 176, 187, 190, 193, 196, 199, 202, 205, 208, 211, 214, 217, 220, 223, 226, 229, 232, 240),
    col_names = c("HOSP_NIS", "KEY_NIS", "CHRON1", "CHRON2", "CHRON3", "CHRON4", "CHRON5", "CHRON6", "CHRON7", "CHRON8", "CHRON9", "CHRON10", "CHRON11", "CHRON12", "CHRON13", "CHRON14", "CHRON15", "CHRON16", "CHRON17", "CHRON18", "CHRON19", "CHRON20", "CHRON21", "CHRON22", "CHRON23", "CHRON24", "CHRON25", "CHRONB1", "CHRONB2", "CHRONB3", "CHRONB4", "CHRONB5", "CHRONB6", "CHRONB7", "CHRONB8", "CHRONB9", "CHRONB10", "CHRONB11", "CHRONB12", "CHRONB13", "CHRONB14", "CHRONB15", "CHRONB16", "CHRONB17", "CHRONB18", "CHRONB19", "CHRONB20", "CHRONB21", "CHRONB22", "CHRONB23", "CHRONB24", "CHRONB25", "DXMCCS1", "E_MCCS1", "PCLASS1", "PCLASS2", "PCLASS3", "PCLASS4", "PCLASS5", "PCLASS6", "PCLASS7", "PCLASS8", "PCLASS9", "PCLASS10", "PCLASS11", "PCLASS12", "PCLASS13", "PCLASS14", "PCLASS15", "PRMCCS1")
  ),
  col_types = cols(
    HOSP_NIS = col_integer(),
    KEY_NIS = col_double(),
    CHRON1 = col_integer(),
    CHRON2 = col_integer(),
    CHRON3 = col_integer(),
    CHRON4 = col_integer(),
    CHRON5 = col_integer(),
    CHRON6 = col_integer(),
    CHRON7 = col_integer(),
    CHRON8 = col_integer(),
    CHRON9 = col_integer(),
    CHRON10 = col_integer(),
    CHRON11 = col_integer(),
    CHRON12 = col_integer(),
    CHRON13 = col_integer(),
    CHRON14 = col_integer(),
    CHRON15 = col_integer(),
    CHRON16 = col_integer(),
    CHRON17 = col_integer(),
    CHRON18 = col_integer(),
    CHRON19 = col_integer(),
    CHRON20 = col_integer(),
    CHRON21 = col_integer(),
    CHRON22 = col_integer(),
    CHRON23 = col_integer(),
    CHRON24 = col_integer(),
    CHRON25 = col_integer(),
    CHRONB1 = col_integer(),
    CHRONB2 = col_integer(),
    CHRONB3 = col_integer(),
    CHRONB4 = col_integer(),
    CHRONB5 = col_integer(),
    CHRONB6 = col_integer(),
    CHRONB7 = col_integer(),
    CHRONB8 = col_integer(),
    CHRONB9 = col_integer(),
    CHRONB10 = col_integer(),
    CHRONB11 = col_integer(),
    CHRONB12 = col_integer(),
    CHRONB13 = col_integer(),
    CHRONB14 = col_integer(),
    CHRONB15 = col_integer(),
    CHRONB16 = col_integer(),
    CHRONB17 = col_integer(),
    CHRONB18 = col_integer(),
    CHRONB19 = col_integer(),
    CHRONB20 = col_integer(),
    CHRONB21 = col_integer(),
    CHRONB22 = col_integer(),
    CHRONB23 = col_integer(),
    CHRONB24 = col_integer(),
    CHRONB25 = col_integer(),
    DXMCCS1 = col_character(),
    E_MCCS1 = col_character(),
    PCLASS1 = col_integer(),
    PCLASS2 = col_integer(),
    PCLASS3 = col_integer(),
    PCLASS4 = col_integer(),
    PCLASS5 = col_integer(),
    PCLASS6 = col_integer(),
    PCLASS7 = col_integer(),
    PCLASS8 = col_integer(),
    PCLASS9 = col_integer(),
    PCLASS10 = col_integer(),
    PCLASS11 = col_integer(),
    PCLASS12 = col_integer(),
    PCLASS13 = col_integer(),
    PCLASS14 = col_integer(),
    PCLASS15 = col_integer(),
    PRMCCS1 = col_character()
  )
)

# Assign labels
var_label(data$HOSP_NIS) <- "NIS hospital number"
var_label(data$KEY_NIS) <- "NIS record number"
var_label(data$CHRON1) <- "Chronic condition indicator 1"
var_label(data$CHRON2) <- "Chronic condition indicator 2"
var_label(data$CHRON3) <- "Chronic condition indicator 3"
var_label(data$CHRON4) <- "Chronic condition indicator 4"
var_label(data$CHRON5) <- "Chronic condition indicator 5"
var_label(data$CHRON6) <- "Chronic condition indicator 6"
var_label(data$CHRON7) <- "Chronic condition indicator 7"
var_label(data$CHRON8) <- "Chronic condition indicator 8"
var_label(data$CHRON9) <- "Chronic condition indicator 9"
var_label(data$CHRON10) <- "Chronic condition indicator 10"
var_label(data$CHRON11) <- "Chronic condition indicator 11"
var_label(data$CHRON12) <- "Chronic condition indicator 12"
var_label(data$CHRON13) <- "Chronic condition indicator 13"
var_label(data$CHRON14) <- "Chronic condition indicator 14"
var_label(data$CHRON15) <- "Chronic condition indicator 15"
var_label(data$CHRON16) <- "Chronic condition indicator 16"
var_label(data$CHRON17) <- "Chronic condition indicator 17"
var_label(data$CHRON18) <- "Chronic condition indicator 18"
var_label(data$CHRON19) <- "Chronic condition indicator 19"
var_label(data$CHRON20) <- "Chronic condition indicator 20"
var_label(data$CHRON21) <- "Chronic condition indicator 21"
var_label(data$CHRON22) <- "Chronic condition indicator 22"
var_label(data$CHRON23) <- "Chronic condition indicator 23"
var_label(data$CHRON24) <- "Chronic condition indicator 24"
var_label(data$CHRON25) <- "Chronic condition indicator 25"
var_label(data$CHRONB1) <- "Chronic condition body system 1"
var_label(data$CHRONB2) <- "Chronic condition body system 2"
var_label(data$CHRONB3) <- "Chronic condition body system 3"
var_label(data$CHRONB4) <- "Chronic condition body system 4"
var_label(data$CHRONB5) <- "Chronic condition body system 5"
var_label(data$CHRONB6) <- "Chronic condition body system 6"
var_label(data$CHRONB7) <- "Chronic condition body system 7"
var_label(data$CHRONB8) <- "Chronic condition body system 8"
var_label(data$CHRONB9) <- "Chronic condition body system 9"
var_label(data$CHRONB10) <- "Chronic condition body system 10"
var_label(data$CHRONB11) <- "Chronic condition body system 11"
var_label(data$CHRONB12) <- "Chronic condition body system 12"
var_label(data$CHRONB13) <- "Chronic condition body system 13"
var_label(data$CHRONB14) <- "Chronic condition body system 14"
var_label(data$CHRONB15) <- "Chronic condition body system 15"
var_label(data$CHRONB16) <- "Chronic condition body system 16"
var_label(data$CHRONB17) <- "Chronic condition body system 17"
var_label(data$CHRONB18) <- "Chronic condition body system 18"
var_label(data$CHRONB19) <- "Chronic condition body system 19"
var_label(data$CHRONB20) <- "Chronic condition body system 20"
var_label(data$CHRONB21) <- "Chronic condition body system 21"
var_label(data$CHRONB22) <- "Chronic condition body system 22"
var_label(data$CHRONB23) <- "Chronic condition body system 23"
var_label(data$CHRONB24) <- "Chronic condition body system 24"
var_label(data$CHRONB25) <- "Chronic condition body system 25"
var_label(data$DXMCCS1) <- "Multi-Level CCS:  Diagnosis 1"
var_label(data$E_MCCS1) <- "Multi-Level CCS:  E Code 1"
var_label(data$PCLASS1) <- "Procedure class 1"
var_label(data$PCLASS2) <- "Procedure class 2"
var_label(data$PCLASS3) <- "Procedure class 3"
var_label(data$PCLASS4) <- "Procedure class 4"
var_label(data$PCLASS5) <- "Procedure class 5"
var_label(data$PCLASS6) <- "Procedure class 6"
var_label(data$PCLASS7) <- "Procedure class 7"
var_label(data$PCLASS8) <- "Procedure class 8"
var_label(data$PCLASS9) <- "Procedure class 9"
var_label(data$PCLASS10) <- "Procedure class 10"
var_label(data$PCLASS11) <- "Procedure class 11"
var_label(data$PCLASS12) <- "Procedure class 12"
var_label(data$PCLASS13) <- "Procedure class 13"
var_label(data$PCLASS14) <- "Procedure class 14"
var_label(data$PCLASS15) <- "Procedure class 15"
var_label(data$PRMCCS1) <- "Multi-Level CCS:  Procedure 1"

# Convert special values to NA
data$HOSP_NIS[data$HOSP_NIS %in% c(-9999, -8888, -6666)] <- NA
data$KEY_NIS[data$KEY_NIS %in% c(-999999999, -888888888, -666666666)] <- NA
data$CHRON1[data$CHRON1 %in% c(-99, -88, -66)] <- NA
data$CHRON2[data$CHRON2 %in% c(-99, -88, -66)] <- NA
data$CHRON3[data$CHRON3 %in% c(-99, -88, -66)] <- NA
data$CHRON4[data$CHRON4 %in% c(-99, -88, -66)] <- NA
data$CHRON5[data$CHRON5 %in% c(-99, -88, -66)] <- NA
data$CHRON6[data$CHRON6 %in% c(-99, -88, -66)] <- NA
data$CHRON7[data$CHRON7 %in% c(-99, -88, -66)] <- NA
data$CHRON8[data$CHRON8 %in% c(-99, -88, -66)] <- NA
data$CHRON9[data$CHRON9 %in% c(-99, -88, -66)] <- NA
data$CHRON10[data$CHRON10 %in% c(-99, -88, -66)] <- NA
data$CHRON11[data$CHRON11 %in% c(-99, -88, -66)] <- NA
data$CHRON12[data$CHRON12 %in% c(-99, -88, -66)] <- NA
data$CHRON13[data$CHRON13 %in% c(-99, -88, -66)] <- NA
data$CHRON14[data$CHRON14 %in% c(-99, -88, -66)] <- NA
data$CHRON15[data$CHRON15 %in% c(-99, -88, -66)] <- NA
data$CHRON16[data$CHRON16 %in% c(-99, -88, -66)] <- NA
data$CHRON17[data$CHRON17 %in% c(-99, -88, -66)] <- NA
data$CHRON18[data$CHRON18 %in% c(-99, -88, -66)] <- NA
data$CHRON19[data$CHRON19 %in% c(-99, -88, -66)] <- NA
data$CHRON20[data$CHRON20 %in% c(-99, -88, -66)] <- NA
data$CHRON21[data$CHRON21 %in% c(-99, -88, -66)] <- NA
data$CHRON22[data$CHRON22 %in% c(-99, -88, -66)] <- NA
data$CHRON23[data$CHRON23 %in% c(-99, -88, -66)] <- NA
data$CHRON24[data$CHRON24 %in% c(-99, -88, -66)] <- NA
data$CHRON25[data$CHRON25 %in% c(-99, -88, -66)] <- NA
data$CHRONB1[data$CHRONB1 %in% c(-99, -88, -66)] <- NA
data$CHRONB2[data$CHRONB2 %in% c(-99, -88, -66)] <- NA
data$CHRONB3[data$CHRONB3 %in% c(-99, -88, -66)] <- NA
data$CHRONB4[data$CHRONB4 %in% c(-99, -88, -66)] <- NA
data$CHRONB5[data$CHRONB5 %in% c(-99, -88, -66)] <- NA
data$CHRONB6[data$CHRONB6 %in% c(-99, -88, -66)] <- NA
data$CHRONB7[data$CHRONB7 %in% c(-99, -88, -66)] <- NA
data$CHRONB8[data$CHRONB8 %in% c(-99, -88, -66)] <- NA
data$CHRONB9[data$CHRONB9 %in% c(-99, -88, -66)] <- NA
data$CHRONB10[data$CHRONB10 %in% c(-99, -88, -66)] <- NA
data$CHRONB11[data$CHRONB11 %in% c(-99, -88, -66)] <- NA
data$CHRONB12[data$CHRONB12 %in% c(-99, -88, -66)] <- NA
data$CHRONB13[data$CHRONB13 %in% c(-99, -88, -66)] <- NA
data$CHRONB14[data$CHRONB14 %in% c(-99, -88, -66)] <- NA
data$CHRONB15[data$CHRONB15 %in% c(-99, -88, -66)] <- NA
data$CHRONB16[data$CHRONB16 %in% c(-99, -88, -66)] <- NA
data$CHRONB17[data$CHRONB17 %in% c(-99, -88, -66)] <- NA
data$CHRONB18[data$CHRONB18 %in% c(-99, -88, -66)] <- NA
data$CHRONB19[data$CHRONB19 %in% c(-99, -88, -66)] <- NA
data$CHRONB20[data$CHRONB20 %in% c(-99, -88, -66)] <- NA
data$CHRONB21[data$CHRONB21 %in% c(-99, -88, -66)] <- NA
data$CHRONB22[data$CHRONB22 %in% c(-99, -88, -66)] <- NA
data$CHRONB23[data$CHRONB23 %in% c(-99, -88, -66)] <- NA
data$CHRONB24[data$CHRONB24 %in% c(-99, -88, -66)] <- NA
data$CHRONB25[data$CHRONB25 %in% c(-99, -88, -66)] <- NA
data$PCLASS1[data$PCLASS1 %in% c(-99, -88, -66)] <- NA
data$PCLASS2[data$PCLASS2 %in% c(-99, -88, -66)] <- NA
data$PCLASS3[data$PCLASS3 %in% c(-99, -88, -66)] <- NA
data$PCLASS4[data$PCLASS4 %in% c(-99, -88, -66)] <- NA
data$PCLASS5[data$PCLASS5 %in% c(-99, -88, -66)] <- NA
data$PCLASS6[data$PCLASS6 %in% c(-99, -88, -66)] <- NA
data$PCLASS7[data$PCLASS7 %in% c(-99, -88, -66)] <- NA
data$PCLASS8[data$PCLASS8 %in% c(-99, -88, -66)] <- NA
data$PCLASS9[data$PCLASS9 %in% c(-99, -88, -66)] <- NA
data$PCLASS10[data$PCLASS10 %in% c(-99, -88, -66)] <- NA
data$PCLASS11[data$PCLASS11 %in% c(-99, -88, -66)] <- NA
data$PCLASS12[data$PCLASS12 %in% c(-99, -88, -66)] <- NA
data$PCLASS13[data$PCLASS13 %in% c(-99, -88, -66)] <- NA
data$PCLASS14[data$PCLASS14 %in% c(-99, -88, -66)] <- NA
data$PCLASS15[data$PCLASS15 %in% c(-99, -88, -66)] <- NA

# Save as Parquet
write_parquet(data, "./Data/parquet/NIS_2013_DX_PR_GRPS.parquet")
