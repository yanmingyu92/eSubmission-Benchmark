# Program: create_mh.R
# Purpose: Create SDTM MH (Medical History) domain from raw data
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

# Convert a full or partial ISO 8601 date (YYYY[-MM[-DD]]) to SDTM --DTC
iso_dtc <- function(x) {
  clean_chr(x)
}

# Read the single data frame stored in an EDC .rda export
read_rda <- function(file) {
  env <- new.env()
  load(file, envir = env)
  env[[ls(env)[1]]]
}

# ==============================================================================
# Read Raw Data
# ==============================================================================

message("Reading raw data...")

mh_raw <- read_rda(file.path(path$raw, "mh_raw.rda"))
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

mh <- mh_raw %>%
  # Study and domain identifiers
  mutate(
    STUDYID = "CDISCPILOT01",
    DOMAIN = "MH"
  ) %>%

  # Subject identifiers (site and subject number parsed from PATNUM)
  mutate(
    SITEID = substr(PATNUM, 1, 3),
    SUBJID = sub("^\\d+-", "", PATNUM)
  ) %>%
  left_join(dm_ref, by = c("SITEID", "SUBJID")) %>%

  # Medical history details (MedDRA hierarchy terms supplied with the raw data;
  # MHBODSYS is taken from the System Organ Class level)
  mutate(
    MHSPID = NA_character_,
    MHTERM = clean_chr(IT.MHTERM),
    MHLLT = NA_character_,
    MHDECOD = clean_chr(IT.MHDECOD),
    MHHLT = clean_chr(IT.MHHLT),
    MHHLGT = clean_chr(IT.MHHLGT),
    MHCAT = toupper(clean_chr(FOLDERL)),
    MHBODSYS = clean_chr(IT.MHBODSYS),
    MHSEV = NA_character_,

    # Medical history is collected once, at the screening visit
    VISITNUM = 1,
    VISIT = "SCREENING 1",
    VISITDY = -7,

    # Dates
    MHDTC = iso_dtc(DTCOL),
    MHSTDTC = iso_dtc(IT.MHSTDAT),
    MHENDTC = iso_dtc(IT.MHENDAT)
  ) %>%
  filter(!is.na(MHTERM))

# ==============================================================================
# Derive Sequence Number
# ==============================================================================

mh <- mh %>%
  derive_var_obs_number(
    new_var = MHSEQ,
    by_vars = exprs(USUBJID),
    order = exprs(MHSTDTC, MHBODSYS, MHDECOD, MHTERM),
    check_type = "none"
  )

# ==============================================================================
# Derive Study Day Variables
# ==============================================================================

mh <- mh %>%
  derive_vars_dt(new_vars_prefix = "MH", dtc = MHDTC) %>%
  derive_vars_dy(
    reference_date = RFSTDT,
    source_vars = exprs(MHDY = MHDT)
  ) %>%
  select(-RFSTDT, -MHDT)

# ==============================================================================
# Set Variable Order
# ==============================================================================

mh_sdtm_vars <- c(
  "STUDYID", "DOMAIN", "USUBJID", "MHSEQ", "MHSPID", "MHTERM", "MHLLT",
  "MHDECOD", "MHHLT", "MHHLGT", "MHCAT", "MHBODSYS", "MHSEV",
  "VISITNUM", "VISIT", "VISITDY", "MHDTC", "MHSTDTC", "MHENDTC", "MHDY"
)

mh <- mh %>%
  select(all_of(mh_sdtm_vars)) %>%
  arrange(USUBJID, MHSEQ)

# ==============================================================================
# Export
# ==============================================================================

message("Exporting mh.xpt...")

attr(mh, "label") <- "Medical History"

xportr_write(
  mh,
  path = file.path(path$sdtm, "mh.xpt")
)

message(paste("Created mh.xpt with", nrow(mh), "records"))

# ==============================================================================
# QC Summary
# ==============================================================================

cat("\n=== MH Domain Summary ===\n")
cat(sprintf("Total records: %d\n", nrow(mh)))
cat(sprintf("Unique subjects with MH: %d\n", n_distinct(mh$USUBJID)))
cat(sprintf("Subjects not matched to DM: %d\n", sum(is.na(mh$USUBJID))))
cat("\nRecords by category:\n")
print(table(mh$MHCAT, useNA = "ifany"))
cat("\nTop body systems:\n")
print(head(sort(table(mh$MHBODSYS, useNA = "ifany"), decreasing = TRUE), 10))
cat("\nRecords with a coded preferred term: ", sum(!is.na(mh$MHDECOD)), "\n")

message("\nmh.xpt created successfully!")
