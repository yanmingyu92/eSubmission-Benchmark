# MOCK SHELL: Table 14-4.04

## Treatment-Emergent Adverse Events by Maximum Severity

---

**Protocol:** CDISCPILOT01
**Population:** Safety

---

| Maximum Severity per Subject | Placebo | Xanomeline Low Dose | Xanomeline High Dose | Total |
|------------------------------|---------|---------------------|----------------------|-------|
| | (N=nnn) | (N=nnn) | (N=nnn) | (N=nnn) |
|---|---------|---------------------|----------------------|-------|
| **Any Treatment-Emergent Adverse Event** | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| MILD | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| MODERATE | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| SEVERE | nn (xx.x) | nn (xx.x) | nn (xx.x) | nn (xx.x) |

---

**Notes:**
- N = number of subjects in the Safety population (`SAFFL` = Y)
- n (%) = number of subjects and percentage of subjects in the treatment group
- Only Treatment-Emergent Adverse Events are included (`TRTEMFL` = Y)
- Each subject is counted once, in the row of the maximum (worst) intensity of their Treatment-Emergent Adverse Events (`AESEV`); a subject with events at several intensity levels is counted only in the most severe level
- Severity levels are ordered by increasing clinical severity: MILD, MODERATE, SEVERE
- The "Any Treatment-Emergent Adverse Event" row is the number of distinct subjects with at least one Treatment-Emergent Adverse Event; it equals the sum of the severity rows because each subject is counted exactly once
- Percentages use the number of subjects in the corresponding treatment group as the denominator

**Program:** tlf-ae-severity.R
**Source:** ADAE, ADSL

---

*Mock Shell Template - For specification purposes only*
