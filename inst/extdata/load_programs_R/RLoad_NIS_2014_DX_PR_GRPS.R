# Load packages
library(readr)
library(labelled)
library(arrow)

# Read data
data <- read_fwf(
  "./Data/ASC/NIS_2014_DX_PR_GRPS.ASC",
  col_positions = fwf_positions(
    start = c(1, 6, 16, 19, 22, 25, 28, 31, 34, 37, 40, 43, 46, 49, 52, 55, 58, 61, 64, 67, 70, 73, 76, 79, 82, 85, 88, 91, 94, 97, 100, 103, 106, 109, 112, 115, 118, 121, 124, 127, 130, 133, 136, 139, 142, 145, 148, 151, 154, 157, 160, 163, 166, 169, 172, 175, 178, 181, 184, 187, 190, 193, 196, 207, 218, 221, 224, 227, 230, 233, 236, 239, 242, 245, 248, 251, 254, 257, 260, 263),
    end = c(5, 15, 18, 21, 24, 27, 30, 33, 36, 39, 42, 45, 48, 51, 54, 57, 60, 63, 66, 69, 72, 75, 78, 81, 84, 87, 90, 93, 96, 99, 102, 105, 108, 111, 114, 117, 120, 123, 126, 129, 132, 135, 138, 141, 144, 147, 150, 153, 156, 159, 162, 165, 168, 171, 174, 177, 180, 183, 186, 189, 192, 195, 206, 217, 220, 223, 226, 229, 232, 235, 238, 241, 244, 247, 250, 253, 256, 259, 262, 270),
    col_names = c("HOSP_NIS", "KEY_NIS", "BODYSYSTEM1", "BODYSYSTEM2", "BODYSYSTEM3", "BODYSYSTEM4", "BODYSYSTEM5", "BODYSYSTEM6", "BODYSYSTEM7", "BODYSYSTEM8", "BODYSYSTEM9", "BODYSYSTEM10", "BODYSYSTEM11", "BODYSYSTEM12", "BODYSYSTEM13", "BODYSYSTEM14", "BODYSYSTEM15", "BODYSYSTEM16", "BODYSYSTEM17", "BODYSYSTEM18", "BODYSYSTEM19", "BODYSYSTEM20", "BODYSYSTEM21", "BODYSYSTEM22", "BODYSYSTEM23", "BODYSYSTEM24", "BODYSYSTEM25", "BODYSYSTEM26", "BODYSYSTEM27", "BODYSYSTEM28", "BODYSYSTEM29", "BODYSYSTEM30", "CHRON1", "CHRON2", "CHRON3", "CHRON4", "CHRON5", "CHRON6", "CHRON7", "CHRON8", "CHRON9", "CHRON10", "CHRON11", "CHRON12", "CHRON13", "CHRON14", "CHRON15", "CHRON16", "CHRON17", "CHRON18", "CHRON19", "CHRON20", "CHRON21", "CHRON22", "CHRON23", "CHRON24", "CHRON25", "CHRON26", "CHRON27", "CHRON28", "CHRON29", "CHRON30", "DXMCCS1", "E_MCCS1", "PCLASS1", "PCLASS2", "PCLASS3", "PCLASS4", "PCLASS5", "PCLASS6", "PCLASS7", "PCLASS8", "PCLASS9", "PCLASS10", "PCLASS11", "PCLASS12", "PCLASS13", "PCLASS14", "PCLASS15", "PRMCCS1")
  ),
  col_types = cols(
    HOSP_NIS = col_integer(),
    KEY_NIS = col_double(),
    BODYSYSTEM1 = col_integer(),
    BODYSYSTEM2 = col_integer(),
    BODYSYSTEM3 = col_integer(),
    BODYSYSTEM4 = col_integer(),
    BODYSYSTEM5 = col_integer(),
    BODYSYSTEM6 = col_integer(),
    BODYSYSTEM7 = col_integer(),
    BODYSYSTEM8 = col_integer(),
    BODYSYSTEM9 = col_integer(),
    BODYSYSTEM10 = col_integer(),
    BODYSYSTEM11 = col_integer(),
    BODYSYSTEM12 = col_integer(),
    BODYSYSTEM13 = col_integer(),
    BODYSYSTEM14 = col_integer(),
    BODYSYSTEM15 = col_integer(),
    BODYSYSTEM16 = col_integer(),
    BODYSYSTEM17 = col_integer(),
    BODYSYSTEM18 = col_integer(),
    BODYSYSTEM19 = col_integer(),
    BODYSYSTEM20 = col_integer(),
    BODYSYSTEM21 = col_integer(),
    BODYSYSTEM22 = col_integer(),
    BODYSYSTEM23 = col_integer(),
    BODYSYSTEM24 = col_integer(),
    BODYSYSTEM25 = col_integer(),
    BODYSYSTEM26 = col_integer(),
    BODYSYSTEM27 = col_integer(),
    BODYSYSTEM28 = col_integer(),
    BODYSYSTEM29 = col_integer(),
    BODYSYSTEM30 = col_integer(),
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
    CHRON26 = col_integer(),
    CHRON27 = col_integer(),
    CHRON28 = col_integer(),
    CHRON29 = col_integer(),
    CHRON30 = col_integer(),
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
var_label(data$BODYSYSTEM1) <- "Body system 1"
var_label(data$BODYSYSTEM2) <- "Body system 2"
var_label(data$BODYSYSTEM3) <- "Body system 3"
var_label(data$BODYSYSTEM4) <- "Body system 4"
var_label(data$BODYSYSTEM5) <- "Body system 5"
var_label(data$BODYSYSTEM6) <- "Body system 6"
var_label(data$BODYSYSTEM7) <- "Body system 7"
var_label(data$BODYSYSTEM8) <- "Body system 8"
var_label(data$BODYSYSTEM9) <- "Body system 9"
var_label(data$BODYSYSTEM10) <- "Body system 10"
var_label(data$BODYSYSTEM11) <- "Body system 11"
var_label(data$BODYSYSTEM12) <- "Body system 12"
var_label(data$BODYSYSTEM13) <- "Body system 13"
var_label(data$BODYSYSTEM14) <- "Body system 14"
var_label(data$BODYSYSTEM15) <- "Body system 15"
var_label(data$BODYSYSTEM16) <- "Body system 16"
var_label(data$BODYSYSTEM17) <- "Body system 17"
var_label(data$BODYSYSTEM18) <- "Body system 18"
var_label(data$BODYSYSTEM19) <- "Body system 19"
var_label(data$BODYSYSTEM20) <- "Body system 20"
var_label(data$BODYSYSTEM21) <- "Body system 21"
var_label(data$BODYSYSTEM22) <- "Body system 22"
var_label(data$BODYSYSTEM23) <- "Body system 23"
var_label(data$BODYSYSTEM24) <- "Body system 24"
var_label(data$BODYSYSTEM25) <- "Body system 25"
var_label(data$BODYSYSTEM26) <- "Body system 26"
var_label(data$BODYSYSTEM27) <- "Body system 27"
var_label(data$BODYSYSTEM28) <- "Body system 28"
var_label(data$BODYSYSTEM29) <- "Body system 29"
var_label(data$BODYSYSTEM30) <- "Body system 30"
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
var_label(data$CHRON26) <- "Chronic condition indicator 26"
var_label(data$CHRON27) <- "Chronic condition indicator 27"
var_label(data$CHRON28) <- "Chronic condition indicator 28"
var_label(data$CHRON29) <- "Chronic condition indicator 29"
var_label(data$CHRON30) <- "Chronic condition indicator 30"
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
data$BODYSYSTEM1[data$BODYSYSTEM1 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM2[data$BODYSYSTEM2 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM3[data$BODYSYSTEM3 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM4[data$BODYSYSTEM4 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM5[data$BODYSYSTEM5 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM6[data$BODYSYSTEM6 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM7[data$BODYSYSTEM7 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM8[data$BODYSYSTEM8 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM9[data$BODYSYSTEM9 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM10[data$BODYSYSTEM10 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM11[data$BODYSYSTEM11 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM12[data$BODYSYSTEM12 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM13[data$BODYSYSTEM13 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM14[data$BODYSYSTEM14 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM15[data$BODYSYSTEM15 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM16[data$BODYSYSTEM16 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM17[data$BODYSYSTEM17 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM18[data$BODYSYSTEM18 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM19[data$BODYSYSTEM19 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM20[data$BODYSYSTEM20 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM21[data$BODYSYSTEM21 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM22[data$BODYSYSTEM22 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM23[data$BODYSYSTEM23 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM24[data$BODYSYSTEM24 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM25[data$BODYSYSTEM25 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM26[data$BODYSYSTEM26 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM27[data$BODYSYSTEM27 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM28[data$BODYSYSTEM28 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM29[data$BODYSYSTEM29 %in% c(-99, -88, -66)] <- NA
data$BODYSYSTEM30[data$BODYSYSTEM30 %in% c(-99, -88, -66)] <- NA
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
data$CHRON26[data$CHRON26 %in% c(-99, -88, -66)] <- NA
data$CHRON27[data$CHRON27 %in% c(-99, -88, -66)] <- NA
data$CHRON28[data$CHRON28 %in% c(-99, -88, -66)] <- NA
data$CHRON29[data$CHRON29 %in% c(-99, -88, -66)] <- NA
data$CHRON30[data$CHRON30 %in% c(-99, -88, -66)] <- NA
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
write_parquet(data, "./Data/parquet/NIS_2014_DX_PR_GRPS.parquet")
