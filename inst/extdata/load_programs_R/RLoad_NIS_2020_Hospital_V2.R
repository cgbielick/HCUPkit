# Load packages
library(readr)
library(labelled)
library(arrow)

# Read data
data <- read_fwf(
  "./Data/ASC/NIS_2020_Hospital.ASC",
  col_positions = fwf_positions(
    start = c(1, 12, 14, 16, 18, 23, 25, 27, 31, 39, 43, 51, 55, 61),
    end = c(11, 13, 15, 17, 22, 24, 26, 30, 38, 42, 50, 54, 60, 64),
    col_names = c("DISCWT", "HOSP_BEDSIZE", "HOSP_DIVISION", "HOSP_LOCTEACH", "HOSP_NIS", "HOSP_REGION", "H_CONTRL", "NIS_STRATUM", "N_DISC_U", "N_HOSP_U", "S_DISC_U", "S_HOSP_U", "TOTAL_DISC", "YEAR")
  ),
  col_types = cols(
    DISCWT = col_double(),
    HOSP_BEDSIZE = col_integer(),
    HOSP_DIVISION = col_integer(),
    HOSP_LOCTEACH = col_integer(),
    HOSP_NIS = col_integer(),
    HOSP_REGION = col_integer(),
    H_CONTRL = col_integer(),
    NIS_STRATUM = col_integer(),
    N_DISC_U = col_integer(),
    N_HOSP_U = col_integer(),
    S_DISC_U = col_integer(),
    S_HOSP_U = col_integer(),
    TOTAL_DISC = col_integer(),
    YEAR = col_integer()
  )
)

# Assign labels
var_label(data$DISCWT) <- "NIS discharge weight"
var_label(data$HOSP_BEDSIZE) <- "Relative bed size category of hospital (STRATA)"
var_label(data$HOSP_DIVISION) <- "Census Division of hospital (STRATA)"
var_label(data$HOSP_LOCTEACH) <- "Location/teaching status of hospital (STRATA)"
var_label(data$HOSP_NIS) <- "NIS hospital number"
var_label(data$HOSP_REGION) <- "Region of hospital"
var_label(data$H_CONTRL) <- "Control/ownership of hospital (STRATA)"
var_label(data$NIS_STRATUM) <- "NIS hospital stratum"
var_label(data$N_DISC_U) <- "Number of universe discharges in the stratum"
var_label(data$N_HOSP_U) <- "Number of universe hospitals in the stratum"
var_label(data$S_DISC_U) <- "Number of sample discharges in the stratum"
var_label(data$S_HOSP_U) <- "Number of sample hospitals in the stratum"
var_label(data$TOTAL_DISC) <- "Total number of discharges from this hospital in the NIS"
var_label(data$YEAR) <- "Calendar year"

# Convert special values to NA
data$DISCWT[data$DISCWT %in% c(-99.9999999, -88.8888888, -66.6666666)] <- NA
data$HOSP_BEDSIZE[data$HOSP_BEDSIZE %in% c(-9, -8, -6, -5)] <- NA
data$HOSP_DIVISION[data$HOSP_DIVISION %in% c(-9, -8, -6, -5)] <- NA
data$HOSP_LOCTEACH[data$HOSP_LOCTEACH %in% c(-9, -8, -6, -5)] <- NA
data$HOSP_NIS[data$HOSP_NIS %in% c(-9999, -8888, -6666)] <- NA
data$HOSP_REGION[data$HOSP_REGION %in% c(-9, -8, -6, -5)] <- NA
data$H_CONTRL[data$H_CONTRL %in% c(-9, -8, -6, -5)] <- NA
data$NIS_STRATUM[data$NIS_STRATUM %in% c(-999, -888, -666)] <- NA
data$N_DISC_U[data$N_DISC_U %in% c(-9999999, -8888888, -6666666)] <- NA
data$N_HOSP_U[data$N_HOSP_U %in% c(-999, -888, -666)] <- NA
data$S_DISC_U[data$S_DISC_U %in% c(-9999999, -8888888, -6666666)] <- NA
data$S_HOSP_U[data$S_HOSP_U %in% c(-999, -888, -666)] <- NA
data$TOTAL_DISC[data$TOTAL_DISC %in% c(-99999, -88888, -66666)] <- NA
data$YEAR[data$YEAR %in% c(-999, -888, -666)] <- NA

# Save as Parquet
write_parquet(data, "./Data/parquet/NIS_2020_Hospital.parquet")
