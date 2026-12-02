# MOCK SHELL: Table 14-6.01

## Laboratory Hematology and Chemistry Values Over Time

---

**Protocol:** CDISCPILOT01
**Population:** Safety

---

| Lab Test / Visit | Placebo | Xanomeline Low Dose | Xanomeline High Dose |
|------------------|---------|---------------------|----------------------|
| | (N=nnn) | (N=nnn) | (N=nnn) |
|---|---------|---------------------|----------------------|
| **HEMATOLOGY** | | | |
| **Hemoglobin (g/L)** | | | |
| Baseline | | | |
| n | nn | nn | nn |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| Median (Min - Max) | xxx.xx (xxx; xxx) | xxx.xx (xxx; xxx) | xxx.xx (xxx; xxx) |
| Week 24 | | | |
| n | nn | nn | nn |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| Median (Min - Max) | xxx.xx (xxx; xxx) | xxx.xx (xxx; xxx) | xxx.xx (xxx; xxx) |
| Shift from baseline (reference range category) [1] | | | |
| LOW / NORMAL / HIGH | nn / nn / nn | nn / nn / nn | nn / nn / nn |
| | | | |
| **Hematocrit (%)** | | | |
| Baseline | | | |
| n | nn | nn | nn |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| Week 24 | | | |
| n | nn | nn | nn |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| Shift from baseline (reference range category) [1] | | | |
| LOW / NORMAL / HIGH | nn / nn / nn | nn / nn / nn | nn / nn / nn |
| | | | |
| **CHEMISTRY** | | | |
| **Alanine Aminotransferase (U/L)** | | | |
| Baseline | | | |
| n | nn | nn | nn |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| Week 24 | | | |
| n | nn | nn | nn |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| Shift from baseline (reference range category) [1] | | | |
| LOW / NORMAL / HIGH | nn / nn / nn | nn / nn / nn | nn / nn / nn |
| | | | |
| **Subjects with any post-baseline value outside the reference range** [2] | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| HIGH | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| LOW | nn (xx.x) | nn (xx.x) | nn (xx.x) |

---

**Notes:**
- N = number of subjects in the Safety population (`SAFFL` = Y); n = number of subjects with a non-missing value at the visit
- Lab tests are grouped by lab category (`PARCAT1`: HEMATOLOGY, CHEMISTRY) and displayed by parameter (`PARAMCD`, `PARAM`); all hematology and chemistry parameters in ADLBC are displayed in this structure
- Visits displayed: Baseline (`AVISITN` = 0) and Week 24 (`AVISITN` = 24); the same structure is repeated for each analysis visit in the protocol schedule of assessments
- Mean (SD) and Median (Min - Max) are computed from `AVAL` at the visit; missing values are excluded
- [1] Shift from baseline is based on the reference range indicator categories: the baseline category (`BNRIND`) and the post-baseline category (`ANRIND`), each LOW, NORMAL or HIGH; the row reports the number of distinct subjects in each post-baseline category (`ANRIND`) at the visit
- [2] n (%) = number of distinct subjects with at least one post-baseline value with `ANRIND` equal to HIGH or LOW, and percentage of subjects in the treatment group; a subject is counted once per category regardless of the number of abnormal records

**Program:** tlf-lab-summary.R
**Source:** ADLBC, ADSL

---

*Mock Shell Template - For specification purposes only*
