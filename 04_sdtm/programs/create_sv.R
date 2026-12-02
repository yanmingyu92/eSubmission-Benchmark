# Program: create_sv.R
# Purpose: Create SDTM SV (Subject Visits) domain from raw data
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

# Convert an EDC date (DD-Mon-YYYY) to ISO 8601 (YYYY-MM-DD)
edc_date_to_iso <- function(x) {
  x <- clean_chr(x)
  out <- format(dmy(x), "%Y-%m-%d")
  out[is.na(x)] <- NA_character_
  out
}

# ==============================================================================
# Read Raw Data
# ==============================================================================

message("Reading raw data...")

# Visit dates are collected on the visit-level vital signs form
vs_raw <- read_rda(file.path(path$raw, "vs_raw.rda"))
dm <- haven::read_xpt(file.path(path$sdtm, "dm.xpt"))
tv <- haven::read_xpt(file.path(path$sdtm, "tv.xpt"))

# Subject reference (USUBJID comes from DM)
dm_ref <- dm %>%
  select(USUBJID, SITEID, SUBJID)

# Planned visit reference (VISITNUM/VISITDY come from TV, in numeric visit order)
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

sv <- vs_raw %>%
  # Study and domain identifiers
  mutate(
    STUDYID = "CDISCPILOT01",
    DOMAIN = "SV"
  ) %>%

  # Subject identifiers (site and subject number parsed from PATNUM)
  mutate(
    SITEID = substr(PATNUM, 1, 3),
    SUBJID = sub("^\\d+-", "", PATNUM)
  ) %>%
  left_join(dm_ref, by = c("SITEID", "SUBJID")) %>%

  # One visit record per subject per visit date
  mutate(
    VISIT_RAW = toupper(trimws(INSTANCE)),
    SVSTDTC = edc_date_to_iso(VTLD)
  ) %>%
  filter(!is.na(SVSTDTC)) %>%
  distinct(USUBJID, VISIT_RAW, SVSTDTC, .keep_all = TRUE) %>%

  # Visit information
  left_join(tv_ref, by = "VISIT_RAW") %>%
  mutate(
    VISITNUM = coalesce(VISITNUM, suppressWarnings(as.numeric(str_extract(VISIT_RAW, "(?<=^UNSCHEDULED )[0-9.]+")))),
    VISIT = coalesce(TV_VISIT, VISIT_RAW),
    SVENDTC = SVSTDTC
  ) %>%
  filter(!is.na(VISITNUM))

# ==============================================================================
# Set Variable Order
# ==============================================================================

sv_sdtm_vars <- c(
  "STUDYID", "DOMAIN", "USUBJID", "VISITNUM", "VISIT", "VISITDY",
  "SVSTDTC", "SVENDTC"
)

sv <- sv %>%
  select(all_of(sv_sdtm_vars)) %>%
  arrange(USUBJID, SVSTDTC, VISITNUM)

# ==============================================================================
# Export
# ==============================================================================

message("Exporting sv.xpt...")

attr(sv, "label") <- "Subject Visits"

xportr_write(
  sv,
  path = file.path(path$sdtm, "sv.xpt")
)

message(paste("Created sv.xpt with", nrow(sv), "records"))

# ==============================================================================
# QC Summary
# ==============================================================================

cat("\n=== SV Domain Summary ===\n")
cat(sprintf("Total records: %d\n", nrow(sv)))
cat(sprintf("Unique subjects with SV: %d\n", n_distinct(sv$USUBJID)))
cat(sprintf("Subjects not matched to DM: %d\n", sum(is.na(sv$USUBJID))))
cat("\nRecords by visit:\n")
print(sv %>% count(VISITNUM, VISIT) %>% as.data.frame())

message("\nsv.xpt created successfully!")
