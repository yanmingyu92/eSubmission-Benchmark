# Program: create_ex.R
# Purpose: Create SDTM EX (Exposure) domain from raw data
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

ec_raw <- read_rda(file.path(path$raw, "ec_raw.rda"))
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
# Controlled Terminology Lookups
# ==============================================================================

unit_lookup <- tibble::tribble(
  ~raw_unit,    ~EXDOSU,
  "Milligram",  "mg",
  "Gram",       "g",
  "Microgram",  "ug",
  "Milliliter", "mL"
)

form_lookup <- tibble::tribble(
  ~raw_form,  ~EXDOSFRM,
  "patch",    "PATCH",
  "tablet",   "TABLET",
  "capsule",  "CAPSULE",
  "solution", "SOLUTION"
)

frequency_lookup <- tibble::tribble(
  ~raw_frq,       ~EXDOSFRQ,
  "Daily",        "QD",
  "Twice Daily",  "BID",
  "Three Times Daily", "TID",
  "Every Other Day",   "QOD",
  "Once Weekly",       "QW"
)

route_lookup <- tibble::tribble(
  ~raw_route,     ~EXROUTE,
  "Transdermal",  "TRANSDERMAL",
  "Oral",         "ORAL",
  "Intravenous",  "INTRAVENOUS",
  "Subcutaneous", "SUBCUTANEOUS",
  "Intramuscular","INTRAMUSCULAR"
)

# ==============================================================================
# SDTM Variable Mapping
# ==============================================================================

message("Mapping SDTM variables...")

ex <- ec_raw %>%
  # Study and domain identifiers
  mutate(
    STUDYID = "CDISCPILOT01",
    DOMAIN = "EX"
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

  # Treatment details
  mutate(
    RAW_UNIT = clean_chr(IT.ECDOSU),
    RAW_FORM = tolower(clean_chr(DOSFM)),
    RAW_FRQ = clean_chr(DOSFRQ),
    RAW_ROUTE = tolower(clean_chr(IT.ECROUTE))
  ) %>%
  left_join(unit_lookup, by = c("RAW_UNIT" = "raw_unit")) %>%
  left_join(form_lookup, by = c("RAW_FORM" = "raw_form")) %>%
  left_join(frequency_lookup, by = c("RAW_FRQ" = "raw_frq")) %>%
  left_join(route_lookup, by = c("RAW_ROUTE" = "raw_route")) %>%
  mutate(
    EXTRT = toupper(clean_chr(DRUGAD)),
    EXDOSE = suppressWarnings(as.numeric(clean_chr(IT.ECDSTXT))),
    EXDOSU = coalesce(EXDOSU, toupper(RAW_UNIT)),
    EXDOSFRM = coalesce(EXDOSFRM, toupper(clean_chr(DOSFM))),
    EXDOSFRQ = coalesce(EXDOSFRQ, toupper(RAW_FRQ)),
    EXROUTE = coalesce(EXROUTE, toupper(clean_chr(IT.ECROUTE))),
    EXADJ = NA_character_,

    # Dates
    EXSTDTC = edc_date_to_iso(IT.ECSTDAT),
    EXENDTC = edc_date_to_iso(IT.ECENDAT)
  ) %>%
  filter(!is.na(EXTRT), !is.na(EXSTDTC))

# ==============================================================================
# Derive Sequence Number
# ==============================================================================

ex <- ex %>%
  derive_var_obs_number(
    new_var = EXSEQ,
    by_vars = exprs(USUBJID),
    order = exprs(EXSTDTC, VISITNUM, EXENDTC),
    check_type = "none"
  )

# ==============================================================================
# Derive Study Day Variables
# ==============================================================================

ex <- ex %>%
  derive_vars_dt(new_vars_prefix = "EXST", dtc = EXSTDTC) %>%
  derive_vars_dt(new_vars_prefix = "EXEN", dtc = EXENDTC) %>%
  derive_vars_dy(
    reference_date = RFSTDT,
    source_vars = exprs(EXSTDY = EXSTDT, EXENDY = EXENDT)
  ) %>%
  select(-RFSTDT, -EXSTDT, -EXENDT)

# ==============================================================================
# Set Variable Order
# ==============================================================================

ex_sdtm_vars <- c(
  "STUDYID", "DOMAIN", "USUBJID", "EXSEQ", "EXTRT", "EXDOSE", "EXDOSU",
  "EXDOSFRM", "EXDOSFRQ", "EXROUTE", "VISITNUM", "VISIT", "VISITDY",
  "EXSTDTC", "EXENDTC", "EXSTDY", "EXENDY", "EXADJ"
)

ex <- ex %>%
  select(all_of(ex_sdtm_vars)) %>%
  arrange(USUBJID, EXSEQ)

# ==============================================================================
# Export
# ==============================================================================

message("Exporting ex.xpt...")

attr(ex, "label") <- "Exposure"

xportr_write(
  ex,
  path = file.path(path$sdtm, "ex.xpt")
)

message(paste("Created ex.xpt with", nrow(ex), "records"))

# ==============================================================================
# QC Summary
# ==============================================================================

cat("\n=== EX Domain Summary ===\n")
cat(sprintf("Total records: %d\n", nrow(ex)))
cat(sprintf("Unique subjects with EX: %d\n", n_distinct(ex$USUBJID)))
cat(sprintf("Subjects not matched to DM: %d\n", sum(is.na(ex$USUBJID))))
cat("\nRecords by treatment and dose:\n")
print(table(ex$EXTRT, ex$EXDOSE, useNA = "ifany"))
cat("\nDose units:\n")
print(table(ex$EXDOSU, useNA = "ifany"))
cat("\nRoute:\n")
print(table(ex$EXROUTE, useNA = "ifany"))
cat("\nRecords with missing study day: ", sum(is.na(ex$EXSTDY)), "\n")

message("\nex.xpt created successfully!")
