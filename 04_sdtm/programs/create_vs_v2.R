# Program: create_vs_v2.R
# Purpose: Create SDTM VS (Vital Signs) domain from raw data (variant 2)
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

vs_raw <- read_rda(file.path(path$raw, "vs_raw.rda"))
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
# Define Vital Signs Parameters
# ==============================================================================

vs_param_lookup <- tibble::tribble(
  ~raw_test, ~VSTESTCD, ~VSTEST,                    ~VSORRESU,   ~VSSTRESU,   ~VSORRESN_UNIT,
  "HEIGHT",  "HEIGHT",  "Height",                   "IN",        "cm",        2.54,
  "WEIGHT",  "WEIGHT",  "Weight",                   "LB",        "kg",        0.45359237,
  "TEMP",    "TEMP",    "Temperature",              "F",         "C",         NA_real_,
  "PULSE",   "HR",      "Pulse Rate",               "BEATS/MIN", "BEATS/MIN", 1,
  "SYS_BP",  "SYSBP",   "Systolic Blood Pressure",  "mmHg",      "mmHg",      1,
  "DIA_BP",  "DIABP",   "Diastolic Blood Pressure", "mmHg",      "mmHg",      1
)

# ==============================================================================
# SDTM Variable Mapping
# ==============================================================================

message("Mapping SDTM variables...")

vs <- vs_raw %>%
  # Study and domain identifiers
  mutate(
    STUDYID = "CDISCPILOT01",
    DOMAIN = "VS"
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
    VISIT = coalesce(TV_VISIT, VISIT_RAW),
    VSDTC = edc_date_to_iso(VTLD)
  )

# ==============================================================================
# Reshape to Long Format (Findings structure)
# ==============================================================================

vs_long <- vs %>%
  pivot_longer(
    cols = c(IT.HEIGHT_VSORRES, IT.WEIGHT, IT.TEMP, PULSE, SYS_BP, DIA_BP),
    names_to = "raw_test",
    values_to = "VSORRES",
    values_drop_na = TRUE
  ) %>%
  mutate(
    raw_test = recode(raw_test,
                      "IT.HEIGHT_VSORRES" = "HEIGHT",
                      "IT.WEIGHT" = "WEIGHT",
                      "IT.TEMP" = "TEMP")
  ) %>%
  left_join(vs_param_lookup, by = "raw_test") %>%
  mutate(VSORRES = clean_chr(VSORRES)) %>%
  filter(!is.na(VSORRES), !is.na(VSTESTCD))

# ==============================================================================
# Complete Variable Mapping
# ==============================================================================

vs_sdtm <- vs_long %>%
  mutate(
    VSORRESN = suppressWarnings(as.numeric(VSORRES)),

    # Standard results in standard units (temperature: Fahrenheit to Celsius)
    VSSTRESN = if_else(VSTESTCD == "TEMP", (VSORRESN - 32) * 5 / 9, VSORRESN * VSORRESN_UNIT),
    VSSTRESC = as.character(VSSTRESN),

    # Position and location
    VSPOS = clean_chr(SUBPOS),
    VSLOC = if_else(VSTESTCD == "TEMP", clean_chr(IT.TEMP_LOC), NA_character_),

    # Status and reason
    VSSTAT = NA_character_,
    VSREASND = NA_character_,

    # Derived flag
    VSDRVFL = NA_character_
  ) %>%
  select(-VSORRESN_UNIT)

# ==============================================================================
# Derive Baseline Flag
# ==============================================================================

vs_sdtm <- vs_sdtm %>%
  group_by(USUBJID, VSTESTCD) %>%
  mutate(
    BL_ELIGIBLE = VISITNUM < 3 & !is.na(VSSTRESN),
    BL_DATE = if (any(BL_ELIGIBLE)) max(VSDTC[BL_ELIGIBLE]) else NA_character_,
    VSBLFL = if_else(BL_ELIGIBLE & VSDTC == BL_DATE, "Y", NA_character_)
  ) %>%
  ungroup() %>%
  select(-BL_ELIGIBLE, -BL_DATE)

# ==============================================================================
# Derive Body Mass Index
# ==============================================================================

bl_wide <- vs_sdtm %>%
  filter(VSBLFL == "Y", VSTESTCD %in% c("HEIGHT", "WEIGHT")) %>%
  select(USUBJID, VSTESTCD, VSSTRESN, VSDTC)

bmi <- bl_wide %>%
  pivot_wider(names_from = VSTESTCD, values_from = VSSTRESN) %>%
  left_join(
    bl_wide %>% filter(VSTESTCD == "WEIGHT") %>% select(USUBJID, VSDTC_WEIGHT = VSDTC),
    by = "USUBJID"
  ) %>%
  filter(!is.na(HEIGHT), !is.na(WEIGHT)) %>%
  transmute(
    USUBJID,
    VSTESTCD = "BMI",
    VSTEST = "Body Mass Index",
    VSORRES = as.character(WEIGHT / (HEIGHT / 100)),
    VSORRESU = "kg/m\u00b2",
    VSSTRESC = VSORRES,
    VSSTRESN = WEIGHT / (HEIGHT / 100),
    VSSTRESU = "kg/m\u00b2",
    VSPOS = NA_character_,
    VSLOC = NA_character_,
    VSSTAT = NA_character_,
    VSREASND = NA_character_,
    VSDRVFL = "Y",
    VSBLFL = "Y",
    VISITNUM = 3,
    VISIT = "BASELINE",
    VISITDY = 1,
    VSDTC = VSDTC_WEIGHT
  )

vs_sdtm <- bind_rows(vs_sdtm, bmi)

# ==============================================================================
# Derive Sequence Number
# ==============================================================================

vs_sdtm <- vs_sdtm %>%
  derive_var_obs_number(
    new_var = VSSEQ,
    by_vars = exprs(USUBJID),
    order = exprs(VSDTC, VISITNUM, VSTESTCD),
    check_type = "none"
  )

# ==============================================================================
# Derive Study Day
# ==============================================================================

vs_sdtm <- vs_sdtm %>%
  derive_vars_dt(new_vars_prefix = "VS", dtc = VSDTC) %>%
  derive_vars_dy(
    reference_date = RFSTDT,
    source_vars = exprs(VSDY = VSDT)
  ) %>%
  select(-RFSTDT, -VSDT)

# ==============================================================================
# Set Variable Order
# ==============================================================================

vs_sdtm_vars <- c(
  "STUDYID", "DOMAIN", "USUBJID", "VSSEQ", "VISITNUM", "VISIT",
  "VISITDY", "VSTESTCD", "VSTEST", "VSPOS", "VSORRES", "VSORRESU",
  "VSSTRESC", "VSSTRESN", "VSSTRESU", "VSLOC", "VSBLFL", "VSDRVFL",
  "VSSTAT", "VSREASND", "VSDTC", "VSDY"
)

vs_sdtm <- vs_sdtm %>%
  select(all_of(vs_sdtm_vars)) %>%
  arrange(USUBJID, VSSEQ)

# ==============================================================================
# Export
# ==============================================================================

message("Exporting vs.xpt...")

attr(vs_sdtm, "label") <- "Vital Signs"

xportr_write(
  vs_sdtm,
  path = file.path(path$sdtm, "vs.xpt")
)

message(paste("Created vs.xpt with", nrow(vs_sdtm), "records"))

# ==============================================================================
# QC Summary
# ==============================================================================

cat("\n=== VS Domain Summary ===\n")
cat(sprintf("Total records: %d\n", nrow(vs_sdtm)))
cat(sprintf("Unique subjects: %d\n", n_distinct(vs_sdtm$USUBJID)))
cat(sprintf("Subjects not matched to DM: %d\n", sum(is.na(vs_sdtm$USUBJID))))
cat("\nRecords by parameter:\n")
print(vs_sdtm %>% count(VSTESTCD, VSTEST, VSSTRESU) %>% as.data.frame())
cat("\nBaseline records by visit:\n")
print(vs_sdtm %>% filter(VSBLFL == "Y") %>% count(VISITNUM, VISIT) %>% as.data.frame())
cat("\nSummary of BMI:\n")
print(summary(vs_sdtm$VSSTRESN[vs_sdtm$VSTESTCD == "BMI"]))

message("\nvs.xpt created successfully!")
