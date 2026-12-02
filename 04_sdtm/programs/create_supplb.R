# Program: create_supplb.R
# Purpose: Create SDTM SUPPLB (Supplemental Qualifiers for LB) domain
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

lb <- haven::read_xpt(file.path(path$sdtm, "lb.xpt"))

# ==============================================================================
# Supplemental Qualifier Definitions
# ==============================================================================

supplb_qnam_lookup <- tibble::tribble(
  ~QNAM,       ~QLABEL,
  "ENDPOINT",  "ENDPOINT VALUE FLAG",
  "LBTMSHI",   "LAB RESULT/UPPER LIMIT OF NORMAL"
)

# ==============================================================================
# Derive Supplemental Qualifiers
# ==============================================================================

message("Deriving supplemental qualifiers...")

# LBTMSHI: ratio of the standard lab result to the upper limit of normal
supplb_lbtmshi <- lb %>%
  filter(!is.na(LBSTRESN), !is.na(LBSTNRHI), LBSTNRHI > 0) %>%
  transmute(
    STUDYID, USUBJID, LBSEQ,
    QNAM = "LBTMSHI",
    QVAL = as.character(round(LBSTRESN / LBSTNRHI, 2))
  )

# ENDPOINT: last post-baseline chemistry result per subject and lab test
supplb_endpoint <- lb %>%
  filter(LBCAT == "CHEMISTRY", VISITNUM > 3, !is.na(LBSTRESN)) %>%
  group_by(USUBJID, LBTESTCD) %>%
  filter(LBDTC == max(LBDTC, na.rm = TRUE)) %>%
  ungroup() %>%
  transmute(
    STUDYID, USUBJID, LBSEQ,
    QNAM = "ENDPOINT",
    QVAL = "Y"
  )

supplb <- bind_rows(supplb_lbtmshi, supplb_endpoint) %>%
  inner_join(supplb_qnam_lookup, by = "QNAM") %>%
  mutate(
    RDOMAIN = "LB",
    IDVAR = "LBSEQ",
    IDVARVAL = as.character(LBSEQ),
    QORIG = "DERIVED",
    QEVAL = "CLINICAL STUDY SPONSOR"
  ) %>%
  transmute(
    STUDYID, RDOMAIN, USUBJID, IDVAR, IDVARVAL,
    QNAM, QLABEL, QVAL, QORIG, QEVAL
  ) %>%
  arrange(USUBJID, QNAM, IDVARVAL)

# ==============================================================================
# Export
# ==============================================================================

message("Exporting supplb.xpt...")

attr(supplb, "label") <- "Supplemental Qualifiers for LB"

xportr_write(
  supplb,
  path = file.path(path$sdtm, "supplb.xpt")
)

message(paste("Created supplb.xpt with", nrow(supplb), "records"))

# ==============================================================================
# QC Summary
# ==============================================================================

cat("\n=== SUPPLB Domain Summary ===\n")
cat(sprintf("Total records: %d\n", nrow(supplb)))
cat(sprintf("Unique subjects: %d\n", n_distinct(supplb$USUBJID)))
cat("\nRecords by qualifier:\n")
print(supplb %>% count(QNAM, QLABEL))

message("\nsupplb.xpt created successfully!")
