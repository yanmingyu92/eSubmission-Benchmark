# MOCK SHELL: Table 14-1.01

## Screening Summary

---

**Protocol:** CDISCPILOT01
**Population:** All Screened Subjects

---

| | Screened | Randomized | Screen Failure |
|---|----------|------------|----------------|
| | (N=nnn) | (N=nnn) | (N=nnn) |
|---|----------|------------|----------------|
| **Subjects screened** | nnn | | |
| Subjects randomized | | nnn | |
| Subjects not randomized (screen failure) | | | nnn |
| | | | |
| **Reason for screen failure** [1] | | | n (%) |
| Reason 1 (most frequent `DSTERM`) | | | nn (xx.x) |
| Reason 2 | | | nn (xx.x) |
| Reason 3 | | | nn (xx.x) |
| Other | | | nn (xx.x) |
| | | | |
| **Randomized subjects by planned treatment** | | | |
| Placebo | | nnn | |
| Xanomeline Low Dose | | nnn | |
| Xanomeline High Dose | | nnn | |
| | | | |
| **Entry criteria** [2] | | | n (%) |
| Protocol entry criteria not met | | | nn (xx.x) |

---

**Notes:**
- N = number of subjects in the column (all subjects with a demographics record)
- Screened = subjects with a record in DM
- Randomized = subjects whose planned arm is not Screen Failure (`ARMCD` not equal to Scrnfail; `ITTFL` = Y)
- Screen failure = subjects with a disposition record of SCREEN FAILURE in DS (`DSDECOD` = SCREEN FAILURE)
- n (%) = number of screen-failed subjects with the reason and percentage of screen-failed subjects
- [1] Reasons are the verbatim terms (`DSTERM`) recorded in DS for the screen failure event, ordered by frequency in the Screen Failure column; terms with the same standardized disposition term (`DSDECOD`) are grouped
- [2] Subjects with `DSDECOD` = PROTOCOL VIOLATION and a term of PROTOCOL ENTRY CRITERIA NOT MET

**Program:** tlf-screen.R
**Source:** DM, DS, ADSL

---

*Mock Shell Template - For specification purposes only*
