# MOCK SHELL: Table 14-2.02

## Summary of Concomitant Medications

---

**Protocol:** CDISCPILOT01
**Population:** Safety

---

| ATC Class / Medication | Placebo | Xanomeline Low Dose | Xanomeline High Dose | Total |
|------------------------|---------|---------------------|----------------------|-------|
| | (N=nnn) | (N=nnn) | (N=nnn) | (N=nnn) |
|---|---------|---------------------|----------------------|-------|
| **Subjects with at least one concomitant medication** | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| | | | | |
| **ATC Class 1 (full name)** [1] | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Medication 1 (most frequent `CMDECOD`) | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Medication 2 | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| | | | | |
| **ATC Class 2 (full name)** | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Medication 1 | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| | | | | |
| **ATC Class n (full name)** | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |

---

**Notes:**
- N = number of subjects in the Safety population (`SAFFL` = Y)
- n (%) = number of subjects receiving the medication and percentage of subjects in the treatment group; a subject receiving the same medication more than once is counted only once
- Concomitant medications are records in CM that were ongoing or started on or after the date of first exposure to study treatment (`TRTSDT`): `CMENDTC` on or after `TRTSDT` or missing, and `CMSTDTC` on or before the date of last exposure (`TRTEDT`) or missing
- Route filter: only medications administered by a systemic route are included (`CMROUTE` such as ORAL, INTRAVENOUS, INTRAMUSCULAR, SUBCUTANEOUS, SUBLINGUAL, RESPIRATORY (INHALATION)); topical products (`CMROUTE` such as TOPICAL, TRANSDERMAL, OPHTHALMIC, OTIC, NASAL, VAGINAL, RECTAL) are excluded
- Medications are grouped by the anatomical main group of the WHO Anatomical Therapeutic Chemical (ATC) classification (`CMCLAS`); classes are displayed by their full descriptive names (for example, NERVOUS SYSTEM, ALIMENTARY TRACT AND METABOLISM) rather than ATC codes
- [1] ATC classes are ordered by frequency in the Total column (most frequent first); medications (dictionary-derived preferred name `CMDECOD`) within each class are ordered by frequency in the Total column (most frequent first)
- Percentages use the number of subjects in the corresponding treatment group as the denominator

**Program:** tlf-conmed.R
**Source:** CM, ADSL

---

*Mock Shell Template - For specification purposes only*
