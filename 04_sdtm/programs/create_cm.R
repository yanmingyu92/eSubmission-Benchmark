# Program: create_cm.R
# Purpose: Create SDTM CM (Concomitant Medications) domain from raw data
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

# Convert EDC character date to numeric; non-numeric values become missing
clean_num <- function(x) {
  suppressWarnings(as.numeric(clean_chr(x)))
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

cm_raw <- read_rda(file.path(path$raw, "cm_raw.rda"))
dm <- haven::read_xpt(file.path(path$sdtm, "dm.xpt"))
tv <- haven::read_xpt(file.path(path$sdtm, "tv.xpt"))

# Subject reference (USUBJID and treatment start date come from DM)
dm_ref <- dm %>%
  select(USUBJID, SITEID, SUBJID, RFSTDTC) %>%
  derive_vars_dt(new_vars_prefix = "RFST", dtc = RFSTDTC) %>%
  select(-RFSTDTC)

# Planned visit reference (VISITNUM/VISITDY come from TV)
tv_ref <- tv %>%
  transmute(
    VISIT_RAW = toupper(trimws(VISIT)),
    TV_VISIT = VISIT,
    VISITNUM,
    VISITDY
  ) %>%
  distinct()

# ==============================================================================
# SDTM Variable Mapping
# ==============================================================================

message("Mapping SDTM variables...")

cm <- cm_raw %>%
  # Study and domain identifiers
  mutate(
    STUDYID = "CDISCPILOT01",
    DOMAIN = "CM"
  ) %>%

  # Subject identifiers (site and subject number parsed from PATNUM)
  mutate(
    SITEID = substr(PATNUM, 1, 3),
    SUBJID = sub("^\\d+-", "", PATNUM)
  ) %>%
  left_join(dm_ref, by = c("SITEID", "SUBJID")) %>%

  # Visit information
  mutate(VISIT_RAW = toupper(trimws(VISITNAME))) %>%
  left_join(tv_ref, by = "VISIT_RAW") %>%
  mutate(
    VISITNUM = coalesce(VISITNUM, suppressWarnings(as.numeric(str_extract(VISIT_RAW, "(?<=^UNSCHEDULED )[0-9.]+")))),
    VISIT = coalesce(TV_VISIT, VISIT_RAW)
  ) %>%

  # Medication details (CMDECOD is the dictionary-coded term supplied with the raw data)
  mutate(
    CMTRT = clean_chr(IT.CMTRT),
    CMDECOD = clean_chr(IT.CMDECOD),
    CMINDC = clean_chr(IT.CMINDC),
    CMCLAS = clean_chr(IT.CMCLAS),
    CMDOSE = clean_num(IT.CMDOSE),
    CMDOSU = clean_chr(IT.CMDOSU),
    CMDOSFRQ = clean_chr(IT.CMFRQ),
    CMROUTE = toupper(clean_chr(IT.CMROUTE)),

    # Dates
    CMDTC = iso_dtc(DTCOL),
    CMSTDTC = iso_dtc(IT.CMSTDAT),
    CMENDTC = iso_dtc(IT.CMENDAT)
  ) %>%
  filter(!is.na(CMTRT))

# ==============================================================================
# Derive Sequence Number
# ==============================================================================

cm <- cm %>%
  derive_var_obs_number(
    new_var = CMSEQ,
    by_vars = exprs(USUBJID),
    order = exprs(CMSTDTC, CMDECOD, CMTRT),
    check_type = "none"
  )

# ==============================================================================
# Derive Study Day Variables
# ==============================================================================

cm <- cm %>%
  derive_vars_dt(new_vars_prefix = "CMST", dtc = CMSTDTC) %>%
  derive_vars_dt(new_vars_prefix = "CMEN", dtc = CMENDTC) %>%
  derive_vars_dy(
    reference_date = RFSTDT,
    source_vars = exprs(CMSTDY = CMSTDT, CMENDY = CMENDT)
  ) %>%
  select(-RFSTDT, -CMSTDT, -CMENDT)

# ==============================================================================
# Set Variable Order
# ==============================================================================

cm_sdtm_vars <- c(
  "STUDYID", "DOMAIN", "USUBJID", "CMSEQ", "CMTRT", "CMDECOD",
  "CMINDC", "CMCLAS", "CMDOSE", "CMDOSU", "CMDOSFRQ", "CMROUTE",
  "VISITNUM", "VISIT", "VISITDY", "CMDTC", "CMSTDTC", "CMENDTC",
  "CMSTDY", "CMENDY"
)

cm <- cm %>%
  select(all_of(cm_sdtm_vars)) %>%
  arrange(USUBJID, CMSEQ)

# ==============================================================================
# Export
# ==============================================================================

message("Exporting cm.xpt...")

attr(cm, "label") <- "Concomitant Medications"

xportr_write(
  cm,
  path = file.path(path$sdtm, "cm.xpt")
)

message(paste("Created cm.xpt with", nrow(cm), "records"))

# ==============================================================================
# QC Summary
# ==============================================================================

cat("\n=== CM Domain Summary ===\n")
cat(sprintf("Total records: %d\n", nrow(cm)))
cat(sprintf("Unique subjects with CM: %d\n", n_distinct(cm$USUBJID)))
cat(sprintf("Subjects not matched to DM: %d\n", sum(is.na(cm$USUBJID))))
cat("\nTop medication classes:\n")
print(head(sort(table(cm$CMCLAS, useNA = "ifany"), decreasing = TRUE), 10))
cat("\nRoute:\n")
print(table(cm$CMROUTE, useNA = "ifany"))
cat("\nRecords with missing CMSEQ: ", sum(is.na(cm$CMSEQ)), "\n")

message("\ncm.xpt created successfully!")
