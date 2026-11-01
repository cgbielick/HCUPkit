# Load packages
library(readr)
library(labelled)
library(arrow)

# Read data
data <- read_fwf(
  "./Data/ASC/NIS_2021_Severity.ASC",
  col_positions = fwf_positions(
    start = c(1, 6, 16, 20, 22),
    end = c(5, 15, 19, 21, 23),
    col_names = c("HOSP_NIS", "KEY_NIS", "APRDRG", "APRDRG_Risk_Mortality", "APRDRG_Severity")
  ),
  col_types = cols(
    HOSP_NIS = col_integer(),
    KEY_NIS = col_double(),
    APRDRG = col_integer(),
    APRDRG_Risk_Mortality = col_integer(),
    APRDRG_Severity = col_integer()
  )
)

# Assign labels
var_label(data$HOSP_NIS) <- "NIS hospital number"
var_label(data$KEY_NIS) <- "NIS record number"
var_label(data$APRDRG) <- "All Patient Refined DRG"
var_label(data$APRDRG_Risk_Mortality) <- "All Patient Refined DRG: Risk of Mortality Subclass"
var_label(data$APRDRG_Severity) <- "All Patient Refined DRG: Severity of Illness Subclass"

# Convert special values to NA
data$HOSP_NIS[data$HOSP_NIS %in% c(-9999, -8888, -6666)] <- NA
data$KEY_NIS[data$KEY_NIS %in% c(-999999999, -888888888, -666666666)] <- NA
data$APRDRG[data$APRDRG %in% c(-999, -888, -666)] <- NA
data$APRDRG_Risk_Mortality[data$APRDRG_Risk_Mortality %in% c(-9, -8, -6, -5)] <- NA
data$APRDRG_Severity[data$APRDRG_Severity %in% c(-9, -8, -6, -5)] <- NA

# Save as Parquet
write_parquet(data, "./Data/parquet/NIS_2021_Severity.parquet")
