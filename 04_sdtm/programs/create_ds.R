# Program: create_ds.R
# Purpose: Create SDTM DS (Disposition) domain from raw data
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

# Convert an EDC date (MM-DD-YYYY or MM/DD/YYYY) to ISO 8601 (YYYY-MM-DD)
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

ds_raw <- read_rda(file.path(path$raw, "ds_raw.rda"))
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

ds <- ds_raw %>%
  # Study and domain identifiers
  mutate(
    STUDYID = "CDISCPILOT01",
    DOMAIN = "DS"
  ) %>%

  # Subject identifiers (site and subject number parsed from PATNUM)
  mutate(
    SITEID = substr(PATNUM, 1, 3),
    SUBJID = sub("^\\d+-", "", PATNUM)
  ) %>%
  left_join(dm_ref, by = c("SITEID", "SUBJID")) %>%

  # Visit information
  mutate(VISIT_RAW = toupper(trimws(INSTANCE))) %>%
  left_join(tv_ref, by = "VISIT_RAW") %>%
  mutate(
    VISITNUM = coalesce(VISITNUM, suppressWarnings(as.numeric(str_extract(VISIT_RAW, "(?<=^UNSCHEDULED )[0-9.]+")))),
    VISIT = coalesce(TV_VISIT, VISIT_RAW)
  ) %>%

  # Disposition details (study termination visits recorded in the "other specify" field)
  mutate(
    DSTERM = toupper(clean_chr(coalesce(clean_chr(IT.DSTERM), clean_chr(OTHERSP)))),
    DSDECOD = toupper(clean_chr(coalesce(clean_chr(IT.DSDECOD), clean_chr(OTHERSP)))),
    DSCAT = if_else(DSDECOD %in% c("FINAL LAB VISIT", "FINAL RETRIEVAL VISIT"),
                    "OTHER EVENT", "DISPOSITION EVENT"),
    DSSPID = NA_character_,

    # Dates (date/time of disposition collected separately from the visit date)
    DSSTDTC = us_date_to_iso(IT.DSSTDAT),
    DSTMC = clean_chr(DSTMCOL),
    DSDTC = if_else(is.na(DSTMC), DSSTDTC, paste0(DSSTDTC, "T", DSTMC))
  ) %>%
  # Randomization is captured in DM (ARM/ACTARM); only disposition events are kept in DS
  filter(!is.na(DSDECOD), DSDECOD != "RANDOMIZED") %>%
  select(-DSTMC)

# ==============================================================================
# Derive Sequence Number
# ==============================================================================

ds <- ds %>%
  derive_var_obs_number(
    new_var = DSSEQ,
    by_vars = exprs(USUBJID),
    order = exprs(DSSTDTC, VISITNUM, DSDECOD),
    check_type = "none"
  )

# ==============================================================================
# Derive Study Day Variables
# ==============================================================================

ds <- ds %>%
  derive_vars_dt(new_vars_prefix = "DSST", dtc = DSSTDTC) %>%
  derive_vars_dy(
    reference_date = RFSTDT,
    source_vars = exprs(DSSTDY = DSSTDT)
  ) %>%
  select(-RFSTDT, -DSSTDT)

# ==============================================================================
# Set Variable Order
# ==============================================================================

ds_sdtm_vars <- c(
  "STUDYID", "DOMAIN", "USUBJID", "DSSEQ", "DSSPID", "DSTERM", "DSDECOD",
  "DSCAT", "VISITNUM", "VISIT", "DSDTC", "DSSTDTC", "DSSTDY"
)

ds <- ds %>%
  select(all_of(ds_sdtm_vars)) %>%
  arrange(USUBJID, DSSEQ)

# ==============================================================================
# Export
# ==============================================================================

message("Exporting ds.xpt...")

attr(ds, "label") <- "Disposition"

xportr_write(
  ds,
  path = file.path(path$sdtm, "ds.xpt")
)

message(paste("Created ds.xpt with", nrow(ds), "records"))

# ==============================================================================
# QC Summary
# ==============================================================================

cat("\n=== DS Domain Summary ===\n")
cat(sprintf("Total records: %d\n", nrow(ds)))
cat(sprintf("Unique subjects with DS: %d\n", n_distinct(ds$USUBJID)))
cat(sprintf("Subjects not matched to DM: %d\n", sum(is.na(ds$USUBJID))))
cat("\nRecords by disposition category:\n")
print(table(ds$DSCAT, useNA = "ifany"))
cat("\nTop standardized disposition terms:\n")
print(head(sort(table(ds$DSDECOD, useNA = "ifany"), decreasing = TRUE), 10))

message("\nds.xpt created successfully!")
