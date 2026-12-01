# MOCK SHELL: Table 14-2.01

## Subject Disposition

---

**Protocol:** CDISCPILOT01
**Population:** Intent-to-Treat

---

| Disposition | Placebo | Xanomeline Low Dose | Xanomeline High Dose | Total |
|-------------|---------|---------------------|----------------------|-------|
| | (N=nnn) | (N=nnn) | (N=nnn) | (N=nnn) |
|---|---------|---------------------|----------------------|-------|
| **Status at end of study** | | | | |
| Completed | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Discontinued | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Ongoing | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| | | | | |
| **Reason for discontinuation** [1] | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Reason 1 (most frequent `DCSREAS`) | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Reason 2 | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Reason 3 | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Other | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| | | | | |
| **Completion of study visits** | | | | |
| Completed Week 24 | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |

---

**Notes:**
- N = number of subjects in the Intent-to-Treat population (`ITTFL` = Y)
- n (%) = number of subjects in the category and percentage of subjects in the treatment group
- Status at end of study is taken from `EOSSTT` (COMPLETED or DISCONTINUED); subjects without an end-of-study status are shown as Ongoing
- `DISCONFL` = Y identifies subjects who discontinued study treatment
- [1] Reasons are the standardized disposition reasons (`DCSREAS`, derived from `DCDECOD` in DS), ordered by frequency in the Total column (most frequent first); reasons with the same standardized term are combined
- Percentages use the number of subjects in the corresponding treatment group as the denominator; the Total column uses the total population count

**Program:** tlf-disposition.R
**Source:** ADSL, DS

---

*Mock Shell Template - For specification purposes only*
