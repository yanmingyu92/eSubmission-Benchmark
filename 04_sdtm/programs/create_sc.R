# Program: create_sc.R
# Purpose: Create SDTM SC (Subject Characteristics) domain from raw data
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

# Convert a full or partial ISO 8601 date (YYYY[-MM[-DD]]) to SDTM --DTC
iso_dtc <- function(x) {
  clean_chr(x)
}

# ==============================================================================
# Define Subject Characteristics Parameters
# ==============================================================================

sc_param_lookup <- tibble::tribble(
  ~raw_test,   ~SCTESTCD, ~SCTEST,            ~SCCAT,       ~SCORRESU, ~SCSTRESU,
  "IT.EDLEVEL","EDLEVEL", "Education Level",  "EDUCATION",  "YEARS",   "YEARS"
)

# ==============================================================================
# Read Raw Data
# ==============================================================================

message("Reading raw data...")

sc_raw <- read_rda(file.path(path$raw, "sc_raw.rda"))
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

sc <- sc_raw %>%
  # Study and domain identifiers
  mutate(
    STUDYID = "CDISCPILOT01",
    DOMAIN = "SC"
  ) %>%

  # Subject identifiers (site and subject number parsed from PATNUM)
  mutate(
    SITEID = substr(PATNUM, 1, 3),
    SUBJID = sub("^\\d+-", "", PATNUM)
  ) %>%
  left_join(dm_ref, by = c("SITEID", "SUBJID")) %>%

  # Reshape to Findings structure (one record per characteristic per subject)
  pivot_longer(
    cols = any_of(sc_param_lookup$raw_test),
    names_to = "raw_test",
    values_to = "SCORRES",
    values_drop_na = TRUE
  ) %>%
  left_join(sc_param_lookup, by = "raw_test") %>%
  mutate(
    # Results (years of education are reported in the standard unit already)
    SCORRES = clean_chr(SCORRES),
    SCSTRESC = SCORRES,
    SCSTRESN = suppressWarnings(as.numeric(SCSTRESC)),

    # Dates
    SCDTC = iso_dtc(COL_DT)
  ) %>%
  filter(!is.na(SCORRES))

# ==============================================================================
# Derive Sequence Number
# ==============================================================================

sc <- sc %>%
  derive_var_obs_number(
    new_var = SCSEQ,
    by_vars = exprs(USUBJID),
    order = exprs(SCTESTCD, SCDTC),
    check_type = "none"
  )

# ==============================================================================
# Derive Study Day Variables
# ==============================================================================

sc <- sc %>%
  derive_vars_dt(new_vars_prefix = "SC", dtc = SCDTC) %>%
  derive_vars_dy(
    reference_date = RFSTDT,
    source_vars = exprs(SCDY = SCDT)
  ) %>%
  select(-RFSTDT, -SCDT)

# ==============================================================================
# Set Variable Order
# ==============================================================================

sc_sdtm_vars <- c(
  "STUDYID", "DOMAIN", "USUBJID", "SCSEQ", "SCTESTCD", "SCTEST", "SCCAT",
  "SCORRES", "SCORRESU", "SCSTRESC", "SCSTRESN", "SCSTRESU", "SCDTC", "SCDY"
)

sc <- sc %>%
  select(all_of(sc_sdtm_vars)) %>%
  arrange(USUBJID, SCSEQ)

# ==============================================================================
# Export
# ==============================================================================

message("Exporting sc.xpt...")

attr(sc, "label") <- "Subject Characteristics"

xportr_write(
  sc,
  path = file.path(path$sdtm, "sc.xpt")
)

message(paste("Created sc.xpt with", nrow(sc), "records"))

# ==============================================================================
# QC Summary
# ==============================================================================

cat("\n=== SC Domain Summary ===\n")
cat(sprintf("Total records: %d\n", nrow(sc)))
cat(sprintf("Unique subjects with SC: %d\n", n_distinct(sc$USUBJID)))
cat(sprintf("Subjects not matched to DM: %d\n", sum(is.na(sc$USUBJID))))
cat("\nRecords by characteristic:\n")
print(table(sc$SCTESTCD, useNA = "ifany"))
cat("\nSummary of numeric results:\n")
print(summary(sc$SCSTRESN))
cat("Records with missing SCSTRESC: ", sum(is.na(sc$SCSTRESC)), "\n")
cat("Records with missing SCSEQ: ", sum(is.na(sc$SCSEQ)), "\n")

message("\nsc.xpt created successfully!")
