# MOCK SHELL: Table 14-6.02

## Laboratory Shift Table: Reference Range Category from Baseline to Worst Post-Baseline Value

---

**Protocol:** CDISCPILOT01
**Population:** Safety

---

| Lab Test / Baseline Reference Range Category | Placebo | Xanomeline Low Dose | Xanomeline High Dose |
|-----------------------------------------------|---------|---------------------|----------------------|
| | (N=nnn) | (N=nnn) | (N=nnn) |
|---|---------|---------------------|----------------------|
| **Hemoglobin (g/L)** | | | |
| **LOW** | n=nn | n=nn | n=nn |
| LOW | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| NORMAL | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| HIGH | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| **NORMAL** | n=nn | n=nn | n=nn |
| LOW | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| NORMAL | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| HIGH | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| **HIGH** | n=nn | n=nn | n=nn |
| LOW | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| NORMAL | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| HIGH | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| | | | |
| **Alanine Aminotransferase (U/L)** | | | |
| **LOW** | n=nn | n=nn | n=nn |
| LOW | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| NORMAL | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| HIGH | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| **NORMAL** | n=nn | n=nn | n=nn |
| LOW | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| NORMAL | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| HIGH | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| **HIGH** | n=nn | n=nn | n=nn |
| LOW | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| NORMAL | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| HIGH | nn (xx.x) | nn (xx.x) |

---

**Notes:**
- N = number of subjects in the Safety population (`SAFFL` = Y); n = number of subjects in the baseline category of the treatment group
- Rows are the baseline reference range category (`BNRIND`: LOW, NORMAL, HIGH); columns within each row are the post-baseline reference range category (`ANRIND`: LOW, NORMAL, HIGH)
- The post-baseline value for each subject is the worst-case post-baseline visit: the visit with the most extreme reference range category (HIGH preferred over LOW, then NORMAL); when several visits share the worst category, the latest visit is used
- Subjects without a baseline category are excluded from the shift rows and summarized in a footnote (n = nn with missing baseline category)
- Shift categories are defined solely by the reference range indicator (LOW: `AVAL` < `ANRLO`; NORMAL: `ANRLO` <= `AVAL` <= `ANRHI`; HIGH: `AVAL` > `ANRHI`)
- Lab tests are grouped by lab category (`PARCAT1`) and displayed by parameter (`PARAMCD`, `PARAM`)
- (%) = percentage of subjects within the baseline category of the treatment group (row percentages); the denominator is the number of subjects in that row

**Program:** tlf-shift.R
**Source:** ADLBC, ADSL

---

*Mock Shell Template - For specification purposes only*
