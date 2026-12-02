# MOCK SHELL: Table 14-4.03

## Safety Summary

---

**Protocol:** CDISCPILOT01
**Population:** Safety

---

| Safety Category | Placebo | Xanomeline Low Dose | Xanomeline High Dose | Total |
|-----------------|---------|---------------------|----------------------|-------|
| | (N=nnn) | (N=nnn) | (N=nnn) | (N=nnn) |
|---|---------|---------------------|----------------------|-------|
| **Number of subjects with at least one:** | | | | |
| Adverse Event | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Treatment-Emergent Adverse Event | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Serious Adverse Event | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Treatment-Emergent Serious Adverse Event | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Adverse Event with severe intensity | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Related Adverse Event | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Adverse Event leading to discontinuation | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Adverse Event with fatal outcome | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Death | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| | | | | |
| **Treatment-Emergent Adverse Events by System Organ Class** [1] | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| System Organ Class 1 (most frequent) | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| System Organ Class 2 | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| System Organ Class 3 | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| | | | | |
| **Laboratory abnormalities (post-baseline)** [2] | | | | |
| Any Hematology or Chemistry value HIGH | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Any Hematology or Chemistry value LOW | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |

---

**Notes:**
- N = number of subjects in the Safety population (`SAFFL` = Y)
- n (%) = number of subjects with the event and percentage of subjects in the treatment group; a subject with multiple occurrences of an event is counted only once
- Treatment-Emergent Adverse Events are events with `TRTEMFL` = Y (starting on or after the date of first exposure to study treatment)
- Serious Adverse Events are events with `AESER` = Y; severe intensity is `AESEV` = SEVERE; related events are those with `AEREL` indicating a possible or probable relationship to study drug
- Adverse events leading to discontinuation are identified by `DSRAEFL` = Y in ADSL; events with fatal outcome are those with `AESDTH` = Y, and death is identified by `DTHFL` = Y in ADSL
- [1] Treatment-Emergent Adverse Events by System Organ Class (`AEBODSYS`), ordered by frequency in the Total column (most frequent first); MedDRA Version X.X
- [2] Subjects with at least one post-baseline chemistry or hematology result with a reference range indicator (`ANRIND`) of HIGH or LOW in ADLBC

**Program:** tlf-safety-summary.R
**Source:** ADAE, ADLBC, ADSL

---

*Mock Shell Template - For specification purposes only*
