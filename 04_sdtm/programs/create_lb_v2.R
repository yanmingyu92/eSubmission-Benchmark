# Program: create_lb_v2.R
# Purpose: Create SDTM LB (Laboratory Test Results) domain from raw data (variant 2)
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

# Last non-missing value of a vector within the eligible subset (NA if none)
last_value <- function(x, eligible) {
  if (any(eligible, na.rm = TRUE)) max(x[eligible], na.rm = TRUE) else NA_character_
}

# ==============================================================================
# Read Raw Data
# ==============================================================================

message("Reading raw data...")

lb_raw <- read_rda(file.path(path$raw, "lb_raw.rda"))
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

lb <- lb_raw %>%
  # Study and domain identifiers
  mutate(
    STUDYID = "CDISCPILOT01",
    DOMAIN = "LB"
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

  # Lab test details
  mutate(
    LBCAT = toupper(clean_chr(IT.LBCAT)),
    LBTESTCD = toupper(clean_chr(IT.LBTESTCD)),
    LBTEST = clean_chr(IT.LBTEST),
    LBORRES = clean_chr(IT.LBORRES),
    LBORRESN = suppressWarnings(as.numeric(LBORRES)),
    LBORRESU = clean_chr(IT.LBORRESU),
    LBORNRLO = clean_num(IT.LBULO),
    LBORNRHI = clean_num(IT.LBLLO),

    # Standardized results are supplied by the central laboratory; a standard
    # result exists only when an original result was reported
    LBSTRESC = if_else(is.na(LBORRES), NA_character_, clean_chr(IT.LBSTRESC)),
    LBSTRESN = if_else(is.na(LBORRES), NA_real_, suppressWarnings(as.numeric(IT.LBSTRESN))),
    LBSTRESU = LBORRESU,
    LBNRIND = toupper(clean_chr(IT.LBNRIND)),

    # Dates
    LBDTC = clean_chr(DTCOL)
  ) %>%
  filter(!is.na(LBTESTCD)) %>%
  mutate(
    LBSTRESN = if_else(LBORRESU == "F", (LBORRESN - 32) / 1.8, LBSTRESN),
    LBSTRESC = as.character(LBSTRESN)
  )

# ==============================================================================
# Derive Standard Reference Range Limits
# ==============================================================================

# Conversion factor from original to standard units, per test and unit pair
conv_lookup <- lb %>%
  filter(!is.na(LBSTRESN), LBORRESN > 0) %>%
  group_by(LBTESTCD, LBORRESU, LBSTRESU) %>%
  summarise(CONV_FACTOR = median(LBSTRESN / LBORRESN), .groups = "drop")

lb <- lb %>%
  left_join(conv_lookup, by = c("LBTESTCD", "LBORRESU", "LBSTRESU")) %>%
  mutate(
    LBSTNRLO = LBORNRLO * CONV_FACTOR,
    LBSTNRHI = LBORNRHI * CONV_FACTOR
  ) %>%
  select(-CONV_FACTOR)

# ==============================================================================
# Derive Sequence Number
# ==============================================================================

lb <- lb %>%
  derive_var_obs_number(
    new_var = LBSEQ,
    by_vars = exprs(USUBJID),
    order = exprs(LBDTC, VISITNUM, LBTESTCD),
    check_type = "none"
  ) %>%
  mutate(LBSEQ = LBSEQ - 1L)

# ==============================================================================
# Derive Baseline Flag and Study Day
# ==============================================================================

lb <- lb %>%
  group_by(USUBJID, LBTESTCD) %>%
  mutate(
    BL_ELIGIBLE = VISITNUM <= 3 & !is.na(LBSTRESN),
    BL_DATE = last_value(LBDTC, BL_ELIGIBLE),
    LBBLFL = if_else(BL_ELIGIBLE & LBDTC == BL_DATE, "Y", NA_character_)
  ) %>%
  ungroup() %>%
  select(-BL_ELIGIBLE, -BL_DATE) %>%
  derive_vars_dt(new_vars_prefix = "LB", dtc = LBDTC) %>%
  derive_vars_dy(
    reference_date = RFSTDT,
    source_vars = exprs(LBDY = LBDT)
  ) %>%
  select(-RFSTDT, -LBDT)

# ==============================================================================
# Set Variable Order
# ==============================================================================

lb_sdtm_vars <- c(
  "STUDYID", "DOMAIN", "USUBJID", "LBSEQ", "LBTESTCD", "LBTEST", "LBCAT",
  "LBORRES", "LBORRESU", "LBORNRLO", "LBORNRHI", "LBSTRESC", "LBSTRESN",
  "LBSTRESU", "LBSTNRLO", "LBSTNRHI", "LBNRIND", "LBBLFL",
  "VISITNUM", "VISIT", "VISITDY", "LBDTC", "LBDY"
)

lb <- lb %>%
  select(all_of(lb_sdtm_vars)) %>%
  arrange(USUBJID, LBSEQ)

# ==============================================================================
# Export
# ==============================================================================

message("Exporting lb.xpt...")

attr(lb, "label") <- "Laboratory Test Results"

xportr_write(
  lb,
  path = file.path(path$sdtm, "lb.xpt")
)

message(paste("Created lb.xpt with", nrow(lb), "records"))

# ==============================================================================
# QC Summary
# ==============================================================================

cat("\n=== LB Domain Summary ===\n")
cat(sprintf("Total records: %d\n", nrow(lb)))
cat(sprintf("Unique subjects with LB: %d\n", n_distinct(lb$USUBJID)))
cat(sprintf("Subjects not matched to DM: %d\n", sum(is.na(lb$USUBJID))))
cat("\nRecords by lab category:\n")
print(table(lb$LBCAT, useNA = "ifany"))
cat("\nReference range indicator:\n")
print(table(lb$LBNRIND, useNA = "ifany"))
cat("\nBaseline records flagged: ", sum(lb$LBBLFL == "Y", na.rm = TRUE), "\n")
cat("Records with missing LBSEQ: ", sum(is.na(lb$LBSEQ)), "\n")

message("\nlb.xpt created successfully!")
