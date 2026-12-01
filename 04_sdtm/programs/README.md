# SDTM Mapping Programs

## Overview

This directory contains R programs for creating SDTM datasets from raw data using the admiral package ecosystem.

---

## Program Inventory

| Program | Creates | Source | Status |
|---------|---------|--------|--------|
| create_dm.R | dm.xpt | dm_raw | Template |
| create_ae.R | ae.xpt | ae_raw | Template |
| create_vs.R | vs.xpt | vs_raw | Template |
| create_ex.R | ex.xpt | ec_raw | Template |
| create_ds.R | ds.xpt | ds_raw | Template |
| create_lb.R | lb.xpt | lb_raw | Template |
| create_mh.R | mh.xpt | mh_raw | Template |
| create_cm.R | cm.xpt | cm_raw | Template |
| create_qs.R | qs.xpt | qs_raw | Template |
| create_sc.R | sc.xpt | sc_raw | Template |
| create_sv.R | sv.xpt | vs_raw (visit dates) | Template |
| create_suppae.R | suppae.xpt | ae.xpt, dm.xpt | Template |
| create_suppdm.R | suppdm.xpt | dm.xpt, ex.xpt, qs.xpt | Template |
| create_supplb.R | supplb.xpt | lb.xpt | Template |
| create_ae_v2.R | ae.xpt | ae_raw | Debug fixture |
| create_dm_v2.R | dm.xpt | dm_raw | Debug fixture |
| create_lb_v2.R | lb.xpt | lb_raw | Debug fixture |
| create_vs_v2.R | vs.xpt | vs_raw | Debug fixture |

Programs with the `_v2` suffix are debug fixtures for benchmark tasks: each
builds the same domain as its counterpart but contains intentional, seeded
defects that produce a wrong (non-conforming) dataset without failing. They are
not part of the production execution order.

### Raw data expectations

- `dm_raw`, `ae_raw`, `ds_raw`, `ec_raw`, `vs_raw` are the pharmaverseraw
  exports; `lb_raw`, `mh_raw`, `cm_raw`, `qs_raw` are produced by
  `03_raw_data/create_missing_raw_data.R` (see `03_raw_data/raw_data_documentation.md`).
- `lb_raw` is expected to carry the reference range limits `IT.LBLLO` / `IT.LBULO`
  documented in `raw_data_documentation.md`; `mh_raw` may carry `IT.MHENDAT`.
- `create_sc.R` expects `sc_raw.rda` (STUDY, PATNUM, IT.EDLEVEL, COL_DT), which is
  not yet produced by any script in this repository.
- Supplemental qualifier programs derive from the parent SDTM datasets under
  `04_sdtm/datasets` rather than from raw data.
- Subject identifiers (`USUBJID`) and the treatment start date (`RFSTDTC`) are
  taken from `dm.xpt` by joining on site and subject number parsed from `PATNUM`.

---

## Dependencies

```r
# Core packages
library(admiral)      # SDTM/ADaM derivations
library(admiraldev)   # Development utilities
library(haven)        # XPT read/write
library(xportr)       # XPT export with CDISC compliance
library(dplyr)        # Data manipulation
library(tidyr)        # Data reshaping
library(lubridate)    # Date handling
library(stringr)      # String operations
```

---

## Execution Order

1. Trial Design domains (TA, TE, TI, TS, TV)
2. Subject-level domain (DM)
3. Subject visits (SV), Elements (SE)
4. Findings domains (VS, LB, QS)
5. Interventions domains (EX, CM, AE)
6. Events domains (MH, DS)
7. Supplemental domains (SUPPDM, SUPPAE, etc.)

---

## Notes

- These programs follow admiral package conventions
- Raw data should be in pharmaverseraw format
- Output follows SDTM IG v3.1.2

---

*SDTM Programs for eSubmission Benchmark Package*
