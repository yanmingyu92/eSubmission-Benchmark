# Program: create_ae_v2.R
# Purpose: Create SDTM AE (Adverse Events) domain from raw data (variant 2)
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

# Convert EDC character value to numeric; non-numeric values become missing
clean_num <- function(x) {
  suppressWarnings(as.numeric(clean_chr(x)))
}

# Read the single data frame stored in an EDC .rda export
read_rda <- function(file) {
  env <- new.env()
  load(file, envir = env)
  env[[ls(env)[1]]]
}

# Convert an EDC date (MM/DD/YYYY) to ISO 8601 (YYYY-MM-DD); a partial date
# limited to the year is carried through unchanged
ae_date_to_iso <- function(x) {
  x <- clean_chr(x)
  out <- x
  full <- grepl("^\\d{2}/\\d{2}/\\d{4}$", x)
  out[full] <- format(mdy(x[full]), "%Y-%m-%d")
  out
}

# Convert "Yes"/"No" responses to SDTM "Y"/"N"
yes_no <- function(x) {
  x <- clean_chr(x)
  out <- x
  out[toupper(x) == "YES"] <- "Y"
  out[toupper(x) == "NO"] <- "N"
  out
}

# ==============================================================================
# Read Raw Data
# ==============================================================================

message("Reading raw data...")

ae_raw <- read_rda(file.path(path$raw, "ae_raw.rda"))
dm <- haven::read_xpt(file.path(path$sdtm, "dm.xpt"))

# Subject reference (USUBJID and treatment start date come from DM)
dm_ref <- dm %>%
  select(USUBJID, SITEID, SUBJID, RFSTDTC) %>%
  derive_vars_dt(new_vars_prefix = "RFST", dtc = RFSTDTC) %>%
  select(-RFSTDTC)

# ==============================================================================
# SDTM Variable Mapping
# ==============================================================================

message("Mapping SDTM variables...")

ae <- ae_raw %>%
  # Study and domain identifiers
  mutate(
    STUDYID = "CDISCPILOT01",
    DOMAIN = "AE"
  ) %>%

  # Subject identifiers (site and subject number parsed from PATNUM)
  mutate(
    SITEID = substr(PATNUM, 1, 3),
    SUBJID = sub("^\\d+-", "", PATNUM)
  ) %>%
  left_join(dm_ref, by = c("SITEID", "SUBJID")) %>%

  # Adverse event details
  mutate(
    AESPID = NA_character_,

    # MedDRA hierarchy (LLT through SOC) supplied with the coded raw data
    AETERM = clean_chr(IT.AETERM),
    AELLT = clean_chr(AELLT),
    AELLTCD = clean_num(AELLTCD),
    AEDECOD = clean_chr(AEDECOD),
    AEPTCD = clean_num(AEPTCD),
    AEHLT = clean_chr(AEHLT),
    AEHLTCD = clean_num(AEHLTCD),
    AEHLGT = clean_chr(AEHLGT),
    AEHLGTCD = clean_num(AEHLGTCD),
    AEBODSYS = clean_chr(AESOC),
    AEBDSYCD = clean_num(AEBDSYCD),
    AESOC = clean_chr(AESOC),
    AESOCCD = clean_num(AESOCCD),

    # Severity, seriousness and causality
    AESEV = toupper(str_remove(clean_chr(IT.AESEV), " Adverse Event$")),
    AESER = yes_no(IT.AESER),
    AEREL = toupper(clean_chr(IT.AEREL)),

    # Action taken and outcome
    AEACN = recode(clean_chr(IT.AEACN),
                   "Dose Reduced" = "DR",
                   "Drug Interrupted" = "DI",
                   "Drug Withdrawn" = "DW",
                   "Not Applicable" = "NA",
                   "Unknown" = "UNK"),
    AEACNOTH = NA_character_,
    AEOUT = case_when(
      AEOUTCOME == "Fatal" ~ "FATAL",
      AEOUTCOME == "Recovered/Resolved" ~ "RECOVERED/RESOLVED",
      AEOUTCOME == "Recovering/Resolving" ~ "RECOVERED",
      AEOUTCOME == "Not Recovered/not Resolved" ~ "NOT RECOVERED/NOT RESOLVED",
      AEOUTCOME == "Recovered/Resolved with Sequelae" ~ "RECOVERED/RESOLVED WITH SEQUELAE",
      AEOUTCOME == "Unknown" ~ "UNKNOWN",
      TRUE ~ NA_character_
    ),

    # Seriousness criteria
    AESCAN = yes_no(AESCAN),
    AESCNO = yes_no(AESCNO),
    AESDTH = yes_no(IT.AESDTH),
    AESHOSP = yes_no(IT.AESHOSP),
    AESLIFE = yes_no(IT.AESLIFE),
    AESOD = yes_no(AESOD),
    AEDIS = yes_no(AEDIS),

    # Dates
    AESTDTC = ae_date_to_iso(IT.AESTDAT),
    AEENDTC = ae_date_to_iso(IT.AEENDAT),
    AEDTC = clean_chr(AEDTCOL)
  ) %>%
  filter(!is.na(AETERM))

# ==============================================================================
# Derive Sequence Number
# ==============================================================================

ae <- ae %>%
  derive_var_obs_number(
    new_var = AESEQ,
    by_vars = exprs(USUBJID, AESTDTC),
    order = exprs(AETERM),
    check_type = "none"
  )

# ==============================================================================
# Derive Study Day Variables
# ==============================================================================

ae <- ae %>%
  derive_vars_dt(new_vars_prefix = "AEST", dtc = AESTDTC) %>%
  derive_vars_dt(new_vars_prefix = "AEEN", dtc = AEENDTC) %>%
  derive_vars_dy(
    reference_date = RFSTDT,
    source_vars = exprs(AESTDY = AESTDT, AEENDY = AEENDT)
  ) %>%
  select(-RFSTDT, -AESTDT, -AEENDT)

# ==============================================================================
# Set Variable Order
# ==============================================================================

ae_sdtm_vars <- c(
  "STUDYID", "DOMAIN", "USUBJID", "AESEQ", "AESPID",
  "AETERM", "AELLT", "AELLTCD", "AEDECOD", "AEPTCD",
  "AEHLT", "AEHLTCD", "AEHLGT", "AEHLGTCD",
  "AEBODSYS", "AEBDSYCD", "AESOC", "AESOCCD",
  "AESEV", "AESER", "AEACN", "AEACNOTH", "AEREL",
  "AEOUT", "AESTDTC", "AESTDY", "AEENDTC", "AEENDY",
  "AEDTC", "AESCAN", "AESCNO", "AESDTH", "AESHOSP",
  "AESLIFE", "AESOD", "AEDIS"
)

ae <- ae %>%
  select(all_of(ae_sdtm_vars)) %>%
  arrange(USUBJID, AESTDTC, AESEQ, AETERM)

# ==============================================================================
# Export
# ==============================================================================

message("Exporting ae.xpt...")

attr(ae, "label") <- "Adverse Events"

xportr_write(
  ae,
  path = file.path(path$sdtm, "ae.xpt")
)

message(paste("Created ae.xpt with", nrow(ae), "records"))

# ==============================================================================
# QC Summary
# ==============================================================================

cat("\n=== AE Domain Summary ===\n")
cat(sprintf("Total records: %d\n", nrow(ae)))
cat(sprintf("Unique subjects with AEs: %d\n", n_distinct(ae$USUBJID)))
cat(sprintf("Subjects not matched to DM: %d\n", sum(is.na(ae$USUBJID))))
cat("\nAE by Severity:\n")
print(table(ae$AESEV, useNA = "ifany"))
cat("\nAE by Outcome:\n")
print(table(ae$AEOUT, useNA = "ifany"))
cat("\nSerious AEs:\n")
print(table(ae$AESER, useNA = "ifany"))

message("\nae.xpt created successfully!")
