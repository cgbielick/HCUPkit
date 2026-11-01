# Load packages
library(readr)
library(labelled)
library(arrow)

# Read data
data <- read_fwf(
  "./Data/ASC/NIS_2015Q1Q3_DX_PR_GRPS.ASC",
  col_positions = fwf_positions(
    start = c(1, 4, 7, 10, 13, 16, 19, 22, 25, 28, 31, 34, 37, 40, 43, 46, 49, 52, 55, 58, 61, 64, 67, 70, 73, 76, 79, 82, 85, 88, 91, 94, 97, 100, 103, 106, 109, 112, 115, 118, 121, 124, 127, 130, 133, 136, 139, 142, 145, 148, 151, 154, 157, 160, 163, 166, 169, 172, 175, 178, 181, 184, 187, 189, 196, 203, 210, 217, 224, 231, 238, 245, 252, 259, 266, 273, 280, 287, 294, 301, 308, 315, 322, 329, 336, 343, 350, 357, 364, 371, 378, 385, 392, 399, 403, 407, 411, 415, 419, 423, 427, 431, 435, 439, 443, 447, 451, 455, 459, 463, 467, 471, 475, 479, 483, 487, 491, 495, 499, 503, 507, 511, 515, 519, 530, 532, 536, 540, 544, 548, 559, 566, 573, 580, 587, 592, 594, 604, 606, 608, 610, 612, 615, 617, 619, 621, 624, 627, 630, 633, 636, 639, 642, 645, 648, 651, 654, 657, 660, 663, 666, 673, 680, 687, 694, 701, 708, 715, 722, 729, 736, 743, 750, 757, 764, 771, 774, 777, 780, 783, 786, 789, 792, 795, 798, 801, 804, 807, 810, 813, 816, 819, 822, 825, 828, 831, 834, 837, 840, 843, 846, 849, 852, 855, 858, 861, 869, 871),
    end = c(3, 6, 9, 12, 15, 18, 21, 24, 27, 30, 33, 36, 39, 42, 45, 48, 51, 54, 57, 60, 63, 66, 69, 72, 75, 78, 81, 84, 87, 90, 93, 96, 99, 102, 105, 108, 111, 114, 117, 120, 123, 126, 129, 132, 135, 138, 141, 144, 147, 150, 153, 156, 159, 162, 165, 168, 171, 174, 177, 180, 183, 186, 188, 195, 202, 209, 216, 223, 230, 237, 244, 251, 258, 265, 272, 279, 286, 293, 300, 307, 314, 321, 328, 335, 342, 349, 356, 363, 370, 377, 384, 391, 398, 402, 406, 410, 414, 418, 422, 426, 430, 434, 438, 442, 446, 450, 454, 458, 462, 466, 470, 474, 478, 482, 486, 490, 494, 498, 502, 506, 510, 514, 518, 529, 531, 535, 539, 543, 547, 558, 565, 572, 579, 586, 591, 593, 603, 605, 607, 609, 611, 614, 616, 618, 620, 623, 626, 629, 632, 635, 638, 641, 644, 647, 650, 653, 656, 659, 662, 665, 672, 679, 686, 693, 700, 707, 714, 721, 728, 735, 742, 749, 756, 763, 770, 773, 776, 779, 782, 785, 788, 791, 794, 797, 800, 803, 806, 809, 812, 815, 818, 821, 824, 827, 830, 833, 836, 839, 842, 845, 848, 851, 854, 857, 860, 868, 870, 873),
    col_names = c("BODYSYSTEM1", "BODYSYSTEM2", "BODYSYSTEM3", "BODYSYSTEM4", "BODYSYSTEM5", "BODYSYSTEM6", "BODYSYSTEM7", "BODYSYSTEM8", "BODYSYSTEM9", "BODYSYSTEM10", "BODYSYSTEM11", "BODYSYSTEM12", "BODYSYSTEM13", "BODYSYSTEM14", "BODYSYSTEM15", "BODYSYSTEM16", "BODYSYSTEM17", "BODYSYSTEM18", "BODYSYSTEM19", "BODYSYSTEM20", "BODYSYSTEM21", "BODYSYSTEM22", "BODYSYSTEM23", "BODYSYSTEM24", "BODYSYSTEM25", "BODYSYSTEM26", "BODYSYSTEM27", "BODYSYSTEM28", "BODYSYSTEM29", "BODYSYSTEM30", "CHRON1", "CHRON2", "CHRON3", "CHRON4", "CHRON5", "CHRON6", "CHRON7", "CHRON8", "CHRON9", "CHRON10", "CHRON11", "CHRON12", "CHRON13", "CHRON14", "CHRON15", "CHRON16", "CHRON17", "CHRON18", "CHRON19", "CHRON20", "CHRON21", "CHRON22", "CHRON23", "CHRON24", "CHRON25", "CHRON26", "CHRON27", "CHRON28", "CHRON29", "CHRON30", "DRG", "DRG_NoPOA", "DRGVER", "DX1", "DX2", "DX3", "DX4", "DX5", "DX6", "DX7", "DX8", "DX9", "DX10", "DX11", "DX12", "DX13", "DX14", "DX15", "DX16", "DX17", "DX18", "DX19", "DX20", "DX21", "DX22", "DX23", "DX24", "DX25", "DX26", "DX27", "DX28", "DX29", "DX30", "DXCCS1", "DXCCS2", "DXCCS3", "DXCCS4", "DXCCS5", "DXCCS6", "DXCCS7", "DXCCS8", "DXCCS9", "DXCCS10", "DXCCS11", "DXCCS12", "DXCCS13", "DXCCS14", "DXCCS15", "DXCCS16", "DXCCS17", "DXCCS18", "DXCCS19", "DXCCS20", "DXCCS21", "DXCCS22", "DXCCS23", "DXCCS24", "DXCCS25", "DXCCS26", "DXCCS27", "DXCCS28", "DXCCS29", "DXCCS30", "DXMCCS1", "DXVER", "E_CCS1", "E_CCS2", "E_CCS3", "E_CCS4", "E_MCCS1", "ECODE1", "ECODE2", "ECODE3", "ECODE4", "HOSP_NIS", "HOSPBRTH", "KEY_NIS", "MDC", "MDC_NoPOA", "NCHRONIC", "NDX", "NECODE", "NEOMAT", "NPR", "ORPROC", "PCLASS1", "PCLASS2", "PCLASS3", "PCLASS4", "PCLASS5", "PCLASS6", "PCLASS7", "PCLASS8", "PCLASS9", "PCLASS10", "PCLASS11", "PCLASS12", "PCLASS13", "PCLASS14", "PCLASS15", "PR1", "PR2", "PR3", "PR4", "PR5", "PR6", "PR7", "PR8", "PR9", "PR10", "PR11", "PR12", "PR13", "PR14", "PR15", "PRCCS1", "PRCCS2", "PRCCS3", "PRCCS4", "PRCCS5", "PRCCS6", "PRCCS7", "PRCCS8", "PRCCS9", "PRCCS10", "PRCCS11", "PRCCS12", "PRCCS13", "PRCCS14", "PRCCS15", "PRDAY1", "PRDAY2", "PRDAY3", "PRDAY4", "PRDAY5", "PRDAY6", "PRDAY7", "PRDAY8", "PRDAY9", "PRDAY10", "PRDAY11", "PRDAY12", "PRDAY13", "PRDAY14", "PRDAY15", "PRMCCS1", "PRVER", "SERVICELINE")
  ),
  col_types = cols(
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
    DRG = col_integer(),
    DRG_NoPOA = col_integer(),
    DRGVER = col_integer(),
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
    DXMCCS1 = col_character(),
    DXVER = col_integer(),
    E_CCS1 = col_integer(),
    E_CCS2 = col_integer(),
    E_CCS3 = col_integer(),
    E_CCS4 = col_integer(),
    E_MCCS1 = col_character(),
    ECODE1 = col_character(),
    ECODE2 = col_character(),
    ECODE3 = col_character(),
    ECODE4 = col_character(),
    HOSP_NIS = col_integer(),
    HOSPBRTH = col_integer(),
    KEY_NIS = col_double(),
    MDC = col_integer(),
    MDC_NoPOA = col_integer(),
    NCHRONIC = col_integer(),
    NDX = col_integer(),
    NECODE = col_integer(),
    NEOMAT = col_integer(),
    NPR = col_integer(),
    ORPROC = col_integer(),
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
    PRMCCS1 = col_character(),
    PRVER = col_integer(),
    SERVICELINE = col_integer()
  )
)

# Assign labels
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
var_label(data$DRG) <- "DRG in effect on discharge date"
var_label(data$DRG_NoPOA) <- "DRG in use on discharge date, calculated without POA"
var_label(data$DRGVER) <- "DRG grouper version used on discharge date"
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
var_label(data$DXMCCS1) <- "Multi-Level CCS:  Diagnosis 1"
var_label(data$DXVER) <- "Diagnosis Version"
var_label(data$E_CCS1) <- "CCS: E Code 1"
var_label(data$E_CCS2) <- "CCS: E Code 2"
var_label(data$E_CCS3) <- "CCS: E Code 3"
var_label(data$E_CCS4) <- "CCS: E Code 4"
var_label(data$E_MCCS1) <- "Multi-Level CCS:  E Code 1"
var_label(data$ECODE1) <- "E code 1"
var_label(data$ECODE2) <- "E code 2"
var_label(data$ECODE3) <- "E code 3"
var_label(data$ECODE4) <- "E code 4"
var_label(data$HOSP_NIS) <- "NIS hospital number"
var_label(data$HOSPBRTH) <- "Indicator of birth in this hospital"
var_label(data$KEY_NIS) <- "NIS record number"
var_label(data$MDC) <- "MDC in effect on discharge date"
var_label(data$MDC_NoPOA) <- "MDC in use on discharge date, calculated without POA"
var_label(data$NCHRONIC) <- "Number of chronic conditions"
var_label(data$NDX) <- "Number of diagnoses on this record"
var_label(data$NECODE) <- "Number of E codes on this record"
var_label(data$NEOMAT) <- "Neonatal and/or maternal DX and/or PR"
var_label(data$NPR) <- "Number of procedures on this record"
var_label(data$ORPROC) <- "Major operating room procedure indicator"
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
var_label(data$PRMCCS1) <- "Multi-Level CCS:  Procedure 1"
var_label(data$PRVER) <- "Procedure Version"
var_label(data$SERVICELINE) <- "Hospital Service Line"

# Convert special values to NA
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
data$DRG[data$DRG %in% c(-99, -88, -66)] <- NA
data$DRG_NoPOA[data$DRG_NoPOA %in% c(-99, -88, -66)] <- NA
data$DRGVER[data$DRGVER %in% c(-9, -8, -6, -5)] <- NA
data$DXCCS1[data$DXCCS1 %in% c(-999, -888, -666)] <- NA
data$DXCCS2[data$DXCCS2 %in% c(-999, -888, -666)] <- NA
data$DXCCS3[data$DXCCS3 %in% c(-999, -888, -666)] <- NA
data$DXCCS4[data$DXCCS4 %in% c(-999, -888, -666)] <- NA
data$DXCCS5[data$DXCCS5 %in% c(-999, -888, -666)] <- NA
data$DXCCS6[data$DXCCS6 %in% c(-999, -888, -666)] <- NA
data$DXCCS7[data$DXCCS7 %in% c(-999, -888, -666)] <- NA
data$DXCCS8[data$DXCCS8 %in% c(-999, -888, -666)] <- NA
data$DXCCS9[data$DXCCS9 %in% c(-999, -888, -666)] <- NA
data$DXCCS10[data$DXCCS10 %in% c(-999, -888, -666)] <- NA
data$DXCCS11[data$DXCCS11 %in% c(-999, -888, -666)] <- NA
data$DXCCS12[data$DXCCS12 %in% c(-999, -888, -666)] <- NA
data$DXCCS13[data$DXCCS13 %in% c(-999, -888, -666)] <- NA
data$DXCCS14[data$DXCCS14 %in% c(-999, -888, -666)] <- NA
data$DXCCS15[data$DXCCS15 %in% c(-999, -888, -666)] <- NA
data$DXCCS16[data$DXCCS16 %in% c(-999, -888, -666)] <- NA
data$DXCCS17[data$DXCCS17 %in% c(-999, -888, -666)] <- NA
data$DXCCS18[data$DXCCS18 %in% c(-999, -888, -666)] <- NA
data$DXCCS19[data$DXCCS19 %in% c(-999, -888, -666)] <- NA
data$DXCCS20[data$DXCCS20 %in% c(-999, -888, -666)] <- NA
data$DXCCS21[data$DXCCS21 %in% c(-999, -888, -666)] <- NA
data$DXCCS22[data$DXCCS22 %in% c(-999, -888, -666)] <- NA
data$DXCCS23[data$DXCCS23 %in% c(-999, -888, -666)] <- NA
data$DXCCS24[data$DXCCS24 %in% c(-999, -888, -666)] <- NA
data$DXCCS25[data$DXCCS25 %in% c(-999, -888, -666)] <- NA
data$DXCCS26[data$DXCCS26 %in% c(-999, -888, -666)] <- NA
data$DXCCS27[data$DXCCS27 %in% c(-999, -888, -666)] <- NA
data$DXCCS28[data$DXCCS28 %in% c(-999, -888, -666)] <- NA
data$DXCCS29[data$DXCCS29 %in% c(-999, -888, -666)] <- NA
data$DXCCS30[data$DXCCS30 %in% c(-999, -888, -666)] <- NA
data$DXVER[data$DXVER %in% c(-9, -8, -6, -5)] <- NA
data$E_CCS1[data$E_CCS1 %in% c(-999, -888, -666)] <- NA
data$E_CCS2[data$E_CCS2 %in% c(-999, -888, -666)] <- NA
data$E_CCS3[data$E_CCS3 %in% c(-999, -888, -666)] <- NA
data$E_CCS4[data$E_CCS4 %in% c(-999, -888, -666)] <- NA
data$HOSP_NIS[data$HOSP_NIS %in% c(-9999, -8888, -6666)] <- NA
data$HOSPBRTH[data$HOSPBRTH %in% c(-9, -8, -6, -5)] <- NA
data$KEY_NIS[data$KEY_NIS %in% c(-999999999, -888888888, -666666666)] <- NA
data$MDC[data$MDC %in% c(-9, -8, -6, -5)] <- NA
data$MDC_NoPOA[data$MDC_NoPOA %in% c(-9, -8, -6, -5)] <- NA
data$NCHRONIC[data$NCHRONIC %in% c(-9, -8, -6, -5)] <- NA
data$NDX[data$NDX %in% c(-9, -8, -6, -5)] <- NA
data$NECODE[data$NECODE %in% c(-99, -88, -66)] <- NA
data$NEOMAT[data$NEOMAT %in% c(-9, -8, -6, -5)] <- NA
data$NPR[data$NPR %in% c(-9, -8, -6, -5)] <- NA
data$ORPROC[data$ORPROC %in% c(-9, -8, -6, -5)] <- NA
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
data$PRVER[data$PRVER %in% c(-9, -8, -6, -5)] <- NA
data$SERVICELINE[data$SERVICELINE %in% c(-99, -88, -66)] <- NA

# Save as Parquet
write_parquet(data, "./Data/parquet/NIS_2015Q1Q3_DX_PR_GRPS.parquet")
