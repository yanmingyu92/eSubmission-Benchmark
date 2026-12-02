# Program: create_dm_v2.R
# Purpose: Create SDTM DM (Demographics) domain from raw data (variant 2)
# Author: eSubmission Benchmark
# Date: 2024

# ==============================================================================
# Setup
# ==============================================================================

library(admiral)
library(admiraldev)
library(haven)
library(dplyr)
library(tidyr)
library(lubridate)
library(stringr)
library(xportr)

source("path.R")

# ==============================================================================
# Helper Functions
# ==============================================================================

# Convert EDC missing codes ("", "NA") to true missing values
clean_chr <- function(x) {
  x <- trimws(as.character(x))
  x[x %in% c("", "NA")] <- NA_character_
  x
}

# Read the single data frame stored in an EDC .rda export
read_rda <- function(file) {
  env <- new.env()
  load(file, envir = env)
  env[[ls(env)[1]]]
}

# Convert an EDC date (MM/DD/YYYY) to ISO 8601 (YYYY-MM-DD)
us_date_to_iso <- function(x) {
  x <- clean_chr(x)
  out <- format(mdy(x), "%Y-%m-%d")
  out[is.na(x)] <- NA_character_
  out
}

# ==============================================================================
# Read Raw Data
# ==============================================================================

message("Reading raw data...")

dm_raw <- read_rda(file.path(path$raw, "dm_raw.rda"))

# ==============================================================================
# SDTM Variable Mapping
# ==============================================================================

message("Mapping SDTM variables...")

dm <- dm_raw %>%
  # Study and domain identifiers
  mutate(
    STUDYID = "CDISCPILOT01",
    DOMAIN = "DM"
  ) %>%

  # Subject identifiers (site and subject number parsed from PATNUM; USUBJID
  # follows the XX-XXX-XXXX pattern using the two-digit study suffix)
  mutate(
    SITEID = substr(PATNUM, 1, 3),
    SUBJID = sub("^\\d+-", "", PATNUM),
    USUBJID = paste(substr(STUDYID, nchar(STUDYID) - 1, nchar(STUDYID)), SITEID, SUBJID, sep = "-")
  ) %>%

  # Demographics
  mutate(
    BRTHDTC = NA_character_,
    AGE = as.integer(IT.AGE),
    AGEU = "YEARS",
    SEX = recode(clean_chr(IT.SEX), "Female" = "F", "Male" = "M"),
    RACE = recode(clean_chr(IT.RACE),
                  "White" = "W",
                  "Black or African American" = "B",
                  "American Indian or Alaska Native" = "I",
                  "Asian" = "A"),
    ETHNIC = recode(clean_chr(IT.ETHNIC),
                    "Hispanic or Latino" = "H",
                    "Not Hispanic or Latino" = "NH"),
    COUNTRY = "USA"
  ) %>%

  # Treatment variables
  mutate(
    ARMCD = clean_chr(PLANNED_ARMCD),
    ARM = recode(clean_chr(PLANNED_ARM),
                 "Placebo" = "Placebo",
                 "Xan Low" = "Xanomeline Low Dose",
                 "Xan High" = "Xanomeline High Dose",
                 "Screen Failure" = "Screen Failure"),
    ACTARMCD = clean_chr(ACTUAL_ARMCD),
    ACTARM = recode(clean_chr(ACTUAL_ARM),
                    "Placebo" = "Placebo",
                    "Xan Low" = "Xanomeline Low Dose",
                    "Xan High" = "Xanomeline High Dose",
                    "Screen Failure" = "Screen Failure")
  ) %>%

  # Date variables
  mutate(
    RFSTDTC = NA_character_,
    RFENDTC = NA_character_,
    RFXSTDTC = NA_character_,
    RFXENDTC = NA_character_,
    RFICDTC = us_date_to_iso(IC_DT),
    RFPENDTC = NA_character_,
    DTHDTC = NA_character_,
    DTHFL = NA_character_,
    DMDTC = us_date_to_iso(COL_DT),
    DMDY = NA_integer_
  ) %>%
  filter(!is.na(USUBJID))

# ==============================================================================
# Set Variable Order
# ==============================================================================

dm_sdtm_vars <- c(
  "STUDYID", "DOMAIN", "USUBJID", "SUBJID", "RFSTDTC", "RFENDTC",
  "RFXSTDTC", "RFXENDTC", "RFICDTC", "RFPENDTC", "DTHDTC", "DTHFL",
  "SITEID", "BRTHDTC", "AGE", "AGEU", "SEX", "RACE", "ETHNIC",
  "ARMCD", "ARM", "ACTARMCD", "ACTARM", "COUNTRY", "DMDTC", "DMDY"
)

dm <- dm %>%
  select(all_of(dm_sdtm_vars)) %>%
  arrange(USUBJID)

# ==============================================================================
# Export
# ==============================================================================

message("Exporting dm.xpt...")

attr(dm, "label") <- "Demographics"

xportr_write(
  dm,
  path = file.path(path$sdtm, "dm.xpt")
)

message(paste("Created dm.xpt with", nrow(dm), "records"))

# ==============================================================================
# QC Summary
# ==============================================================================

cat("\n=== DM Domain Summary ===\n")
cat(sprintf("Number of subjects: %d\n", nrow(dm)))
cat(sprintf("Unique USUBJIDs: %d\n", n_distinct(dm$USUBJID)))
cat("\nTreatment distribution:\n")
print(table(dm$ARM, useNA = "ifany"))
cat("\nRace:\n")
print(table(dm$RACE, useNA = "ifany"))
cat("\nEthnicity:\n")
print(table(dm$ETHNIC, useNA = "ifany"))
cat("\nCountry:\n")
print(table(dm$COUNTRY, useNA = "ifany"))

message("\ndm.xpt created successfully!")
