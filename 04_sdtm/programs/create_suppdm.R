# Program: create_suppdm.R
# Purpose: Create SDTM SUPPDM (Supplemental Qualifiers for DM) domain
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

dm <- haven::read_xpt(file.path(path$sdtm, "dm.xpt"))
ex <- haven::read_xpt(file.path(path$sdtm, "ex.xpt"))
qs <- haven::read_xpt(file.path(path$sdtm, "qs.xpt"))

# ==============================================================================
# Supplemental Qualifier Definitions
# ==============================================================================

suppdm_qnam_lookup <- tibble::tribble(
  ~QNAM,       ~QLABEL,
  "COMPLT16",  "Completers of Week 16 Population Flag",
  "COMPLT24",  "Completers of Week 24 Population Flag",
  "COMPLT8",   "Completers of Week 8 Population Flag",
  "EFFICACY",  "Efficacy Population Flag",
  "ITT",       "Intent to Treat Population Flag",
  "SAFETY",    "Safety Population Flag"
)

adas_category <- "ALZHEIMER'S DISEASE ASSESSMENT SCALE"

# ==============================================================================
# Derive Analysis Population Flags
# ==============================================================================

message("Deriving population flags...")

adas_visits <- qs %>%
  filter(QSCAT == adas_category, QSTESTCD == "ACTOT", !is.na(QSSTRESN)) %>%
  distinct(USUBJID, VISITNUM)

pop_flags <- dm %>%
  select(STUDYID, USUBJID, ARMCD) %>%
  mutate(ITT = ARMCD != "Scrnfail") %>%
  left_join(ex %>% distinct(USUBJID, EX_FLAG = TRUE), by = "USUBJID") %>%
  left_join(
    adas_visits %>%
      group_by(USUBJID) %>%
      summarise(
        ADAS_BL = any(VISITNUM == 3),
        ADAS_POST = any(VISITNUM > 3),
        COMPLT8 = any(VISITNUM == 8),
        COMPLT16 = any(VISITNUM == 10),
        COMPLT24 = any(VISITNUM == 12),
        .groups = "drop"
      ),
    by = "USUBJID"
  ) %>%
  replace_na(list(EX_FLAG = FALSE, ADAS_BL = FALSE, ADAS_POST = FALSE)) %>%
  mutate(
    SAFETY = EX_FLAG,
    EFFICACY = ITT & ADAS_BL & ADAS_POST
  ) %>%
  select(-EX_FLAG, -ADAS_BL, -ADAS_POST, -ARMCD)

# ==============================================================================
# Reshape to Supplemental Qualifier Structure
# ==============================================================================

message("Mapping supplemental qualifiers...")

suppdm <- pop_flags %>%
  pivot_longer(
    cols = any_of(suppdm_qnam_lookup$QNAM),
    names_to = "QNAM",
    values_to = "QVAL",
    values_drop_na = TRUE
  ) %>%
  filter(QVAL) %>%
  mutate(
    QVAL = "Y",
    RDOMAIN = "DM",
    IDVAR = NA_character_,
    IDVARVAL = NA_character_,
    QORIG = "DERIVED",
    QEVAL = "CLINICAL STUDY SPONSOR"
  ) %>%
  left_join(suppdm_qnam_lookup, by = "QNAM") %>%
  transmute(
    STUDYID, RDOMAIN, USUBJID, IDVAR, IDVARVAL,
    QNAM, QLABEL, QVAL, QORIG, QEVAL
  ) %>%
  arrange(USUBJID, QNAM)

# ==============================================================================
# Export
# ==============================================================================

message("Exporting suppdm.xpt...")

attr(suppdm, "label") <- "Supplemental Qualifiers for DM"

xportr_write(
  suppdm,
  path = file.path(path$sdtm, "suppdm.xpt")
)

message(paste("Created suppdm.xpt with", nrow(suppdm), "records"))

# ==============================================================================
# QC Summary
# ==============================================================================

cat("\n=== SUPPDM Domain Summary ===\n")
cat(sprintf("Total records: %d\n", nrow(suppdm)))
cat(sprintf("Unique subjects: %d\n", n_distinct(suppdm$USUBJID)))
cat("\nSubjects by qualifier:\n")
print(suppdm %>% count(QNAM, QLABEL))

message("\nsuppdm.xpt created successfully!")
