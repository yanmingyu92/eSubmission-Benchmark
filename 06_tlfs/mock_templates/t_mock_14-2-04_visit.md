# MOCK SHELL: Table 14-2.04

## Visit Compliance

---

**Protocol:** CDISCPILOT01
**Population:** Intent-to-Treat

---

| Visit | Placebo | Xanomeline Low Dose | Xanomeline High Dose | Total |
|-------|---------|---------------------|----------------------|-------|
| | (N=nnn) | (N=nnn) | (N=nnn) | (N=nnn) |
|---|---------|---------------------|----------------------|-------|
| **SCREENING 1** (Day -7) [1] | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| **SCREENING 2** (Day -1) | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| **BASELINE** (Day 1) | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| **WEEK 2** (Day 14) | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| **WEEK 4** (Day 28) | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| **WEEK 6** (Day 42) | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| **WEEK 8** (Day 56) | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| **WEEK 12** (Day 84) | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| **WEEK 16** (Day 112) | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| **WEEK 20** (Day 140) | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| **WEEK 24** (Day 168) | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| **WEEK 26** (Day 182) | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| | | | | |
| **Completed Week 24 visit** [2] | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| **Discontinued before Week 24** | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| **Visit outside the planned window** [3] | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |

---

**Notes:**
- N = number of subjects in the Intent-to-Treat population (`ITTFL` = Y)
- n (%) = number of subjects with a visit record and percentage of subjects in the treatment group
- Visit records are taken from SV: a subject is counted at a visit if a record with the planned `VISITNUM`/`VISIT` and a visit start date (`SVSTDTC`) within the analysis window exists; unscheduled visits are not counted
- [1] Day in parentheses is the planned study day of the visit (`VISITDY`)
- [2] Subjects completing the Week 24 visit (`COMP24FL` = Y)
- Discontinued before Week 24 = subjects with `EOSSTT` = DISCONTINUED and a discontinuation reason (`DCSREAS`) recorded before the Week 24 window
- [3] Subjects with at least one scheduled visit date more than the allowed window from the planned day (window: +/- 3 days for Weeks 2 to 8; +/- 7 days for Weeks 12 to 26); the study day of the visit is `SVSTDTC` relative to `TRTSDT`

**Program:** tlf-visit-compliance.R
**Source:** SV, ADSL

---

*Mock Shell Template - For specification purposes only*
