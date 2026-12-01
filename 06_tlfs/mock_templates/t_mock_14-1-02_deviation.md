# MOCK SHELL: Table 14-1.02

## Protocol Deviations

---

**Protocol:** CDISCPILOT01
**Population:** Intent-to-Treat

---

| Deviation Category | Placebo | Xanomeline Low Dose | Xanomeline High Dose | Total |
|--------------------|---------|---------------------|----------------------|-------|
| | (N=nnn) | (N=nnn) | (N=nnn) | (N=nnn) |
|---|---------|---------------------|----------------------|-------|
| **Subjects with at least one protocol deviation** | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| | | | | |
| **Deviation reason** [1] | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Reason 1 (most frequent `DSTERM`) | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Reason 2 | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Reason 3 | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Other | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| | | | | |
| **Standardized disposition term** | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| PROTOCOL VIOLATION | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| PROTOCOL ENTRY CRITERIA NOT MET | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |

---

**Notes:**
- N = number of subjects in the Intent-to-Treat population (`ITTFL` = Y)
- n (%) = number of subjects with the deviation and percentage of subjects in the treatment group; a subject with multiple deviations is counted once in each applicable row
- Protocol deviations are disposition records in DS with `DSDECOD` equal to PROTOCOL VIOLATION or PROTOCOL ENTRY CRITERIA NOT MET
- Deviations that led to discontinuation carry `DSCAT` = DISPOSITION EVENT; all other deviation records carry `DSCAT` = OTHER EVENT
- [1] Rows are the verbatim terms (`DSTERM`) recorded in DS, ordered by frequency in the Total column (most frequent first)
- Percentages use the number of subjects in the corresponding treatment group as the denominator

**Program:** tlf-protocol-dev.R
**Source:** DS, ADSL

---

*Mock Shell Template - For specification purposes only*
