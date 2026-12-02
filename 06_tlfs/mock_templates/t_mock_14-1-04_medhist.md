# MOCK SHELL: Table 14-1.04

## Summary of Pre-Existing Medical History

---

**Protocol:** CDISCPILOT01
**Population:** Intent-to-Treat

---

| System Organ Class / Preferred Term | Placebo | Xanomeline Low Dose | Xanomeline High Dose | Total |
|-------------------------------------|---------|---------------------|----------------------|-------|
| | (N=nnn) | (N=nnn) | (N=nnn) | (N=nnn) |
|---|---------|---------------------|----------------------|-------|
| **Subjects with at least one pre-existing condition** | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Subjects with no pre-existing condition | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| | | | | |
| **System Organ Class 1 (most frequent)** [1] | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Preferred Term 1 | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Preferred Term 2 | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| | | | | |
| **System Organ Class 2** | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Preferred Term 1 | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| | | | | |
| **System Organ Class n** | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |

---

**Notes:**
- N = number of subjects in the Intent-to-Treat population (`ITTFL` = Y)
- n (%) = number of subjects with the condition and percentage of subjects in the treatment group; a subject with multiple occurrences of a term is counted only once
- Only pre-existing conditions are summarized: medical history records in MH whose start date (`MHSTDTC`) is on or before the date of first exposure to study treatment (`TRTSDT`), or whose start date is missing; conditions first arising after the first dose are excluded
- System Organ Classes (`MHBODSYS`) and Preferred Terms (`MHDECOD`) are coded with MedDRA; uncoded verbatim terms (`MHTERM`) are displayed in an "UNCODED" class
- [1] System Organ Classes are ordered by frequency in the Total column (most frequent first); Preferred Terms within each System Organ Class are ordered by frequency in the Total column (most frequent first)
- Percentages use the number of subjects in the corresponding treatment group as the denominator

**Program:** tlf-medhist.R
**Source:** MH, ADSL

---

*Mock Shell Template - For specification purposes only*
