# Program: create_suppae.R
# Purpose: Create SDTM SUPPAE (Supplemental Qualifiers for AE) domain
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
# Read Parent Domain Data
# ==============================================================================

message("Reading parent domain data...")

ae <- haven::read_xpt(file.path(path$sdtm, "ae.xpt"))
dm <- haven::read_xpt(file.path(path$sdtm, "dm.xpt"))

# ==============================================================================
# Supplemental Qualifier Definitions
# ==============================================================================

suppae_qnam_lookup <- tibble::tribble(
  ~QNAM,      ~QLABEL,
  "TRTEMFL",  "TREATMENT EMERGENT FLAG"
)

# ==============================================================================
# Derive Supplemental Qualifiers
# ==============================================================================

message("Deriving supplemental qualifiers...")

# TRTEMFL: event starts on or after the first dose of study drug
suppae <- ae %>%
  select(STUDYID, USUBJID, AESEQ, AESTDTC) %>%
  left_join(dm %>% select(USUBJID, RFSTDTC), by = "USUBJID") %>%
  mutate(
    TRTEMFL = case_when(
      is.na(AESTDTC) | is.na(RFSTDTC) ~ NA_character_,
      substr(AESTDTC, 1, 10) >= substr(RFSTDTC, 1, 10) ~ "Y",
      TRUE ~ "N"
    )
  ) %>%
  filter(!is.na(TRTEMFL)) %>%
  arrange(USUBJID, AESEQ) %>%
  mutate(
    RDOMAIN = "AE",
    IDVAR = "AESEQ",
    IDVARVAL = as.character(AESEQ),
    QNAM = TRTEMFL,
    QVAL = TRTEMFL,
    QORIG = "DERIVED",
    QEVAL = "CLINICAL STUDY SPONSOR"
  ) %>%
  left_join(suppae_qnam_lookup, by = "QNAM") %>%
  transmute(
    STUDYID, RDOMAIN, USUBJID, IDVAR, IDVARVAL,
    QNAM, QLABEL, QVAL, QORIG, QEVAL
  )

# ==============================================================================
# Export
# ==============================================================================

message("Exporting suppae.xpt...")

attr(suppae, "label") <- "Supplemental Qualifiers for AE"

xportr_write(
  suppae,
  path = file.path(path$sdtm, "suppae.xpt")
)

message(paste("Created suppae.xpt with", nrow(suppae), "records"))

# ==============================================================================
# QC Summary
# ==============================================================================

cat("\n=== SUPPAE Domain Summary ===\n")
cat(sprintf("Total records: %d\n", nrow(suppae)))
cat(sprintf("Unique subjects: %d\n", n_distinct(suppae$USUBJID)))
cat("\nRecords by qualifier:\n")
print(table(suppae$QNAM, suppae$QVAL, useNA = "ifany"))

message("\nsuppae.xpt created successfully!")
