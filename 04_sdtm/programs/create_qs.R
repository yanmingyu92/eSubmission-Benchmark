# Program: create_qs.R
# Purpose: Create SDTM QS (Questionnaires) domain from raw data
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

# Last non-missing value of a vector within the eligible subset (NA if none)
last_value <- function(x, eligible) {
  if (any(eligible, na.rm = TRUE)) max(x[eligible], na.rm = TRUE) else NA_character_
}

# ==============================================================================
# Read Raw Data
# ==============================================================================

message("Reading raw data...")

qs_raw <- read_rda(file.path(path$raw, "qs_raw.rda"))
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

qs <- qs_raw %>%
  # Study and domain identifiers
  mutate(
    STUDYID = "CDISCPILOT01",
    DOMAIN = "QS"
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

  # Questionnaire details
  mutate(
    QSCAT = clean_chr(IT.QSCAT),
    QSSCAT = clean_chr(IT.QSSCAT),
    QSTESTCD = toupper(clean_chr(IT.QSTESTCD)),
    QSTEST = clean_chr(IT.QSTEST),

    # Original result as reported; standardized result is numeric where the
    # original result is a number
    QSORRES = clean_chr(IT.QSORRES),
    QSSTRESC = QSORRES,
    QSSTRESN = suppressWarnings(as.numeric(QSSTRESC)),
    QSDRVFL = clean_chr(IT.QSDRVFL),

    # Dates
    QSDTC = clean_chr(DTCOL)
  ) %>%
  filter(!is.na(QSTESTCD), !is.na(QSORRES))

# ==============================================================================
# Derive Sequence Number
# ==============================================================================

qs <- qs %>%
  derive_var_obs_number(
    new_var = QSSEQ,
    by_vars = exprs(USUBJID),
    order = exprs(QSDTC, QSCAT, QSTESTCD, QSSCAT),
    check_type = "none"
  )

# ==============================================================================
# Derive Baseline Flag and Study Day
# ==============================================================================

qs <- qs %>%
  group_by(USUBJID, QSTESTCD) %>%
  mutate(
    BL_ELIGIBLE = VISITNUM <= 3 & !is.na(QSSTRESN),
    BL_DATE = last_value(QSDTC, BL_ELIGIBLE),
    QSBLFL = if_else(BL_ELIGIBLE & QSDTC == BL_DATE, "Y", NA_character_)
  ) %>%
  ungroup() %>%
  select(-BL_ELIGIBLE, -BL_DATE) %>%
  derive_vars_dt(new_vars_prefix = "QS", dtc = QSDTC) %>%
  derive_vars_dy(
    reference_date = RFSTDT,
    source_vars = exprs(QSDY = QSDT)
  ) %>%
  select(-RFSTDT, -QSDT)

# ==============================================================================
# Set Variable Order
# ==============================================================================

qs_sdtm_vars <- c(
  "STUDYID", "DOMAIN", "USUBJID", "QSSEQ", "QSTESTCD", "QSTEST", "QSCAT",
  "QSSCAT", "QSORRES", "QSSTRESC", "QSSTRESN", "QSBLFL", "QSDRVFL",
  "VISITNUM", "VISIT", "VISITDY", "QSDTC", "QSDY"
)

qs <- qs %>%
  select(all_of(qs_sdtm_vars)) %>%
  arrange(USUBJID, QSSEQ)

# ==============================================================================
# Export
# ==============================================================================

message("Exporting qs.xpt...")

attr(qs, "label") <- "Questionnaires"

xportr_write(
  qs,
  path = file.path(path$sdtm, "qs.xpt")
)

message(paste("Created qs.xpt with", nrow(qs), "records"))

# ==============================================================================
# QC Summary
# ==============================================================================

cat("\n=== QS Domain Summary ===\n")
cat(sprintf("Total records: %d\n", nrow(qs)))
cat(sprintf("Unique subjects with QS: %d\n", n_distinct(qs$USUBJID)))
cat(sprintf("Subjects not matched to DM: %d\n", sum(is.na(qs$USUBJID))))
cat("\nRecords by questionnaire:\n")
print(table(qs$QSCAT, useNA = "ifany"))
cat("\nRecords with a numeric standard result: ", sum(!is.na(qs$QSSTRESN)), "\n")
cat("Baseline records flagged: ", sum(qs$QSBLFL == "Y", na.rm = TRUE), "\n")

message("\nqs.xpt created successfully!")
