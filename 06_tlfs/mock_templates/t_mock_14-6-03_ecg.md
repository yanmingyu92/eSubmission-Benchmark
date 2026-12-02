# MOCK SHELL: Table 14-6.03

## Summary of ECG Parameters by Visit

---

**Protocol:** CDISCPILOT01
**Population:** Safety

---

| ECG Parameter / Visit | Placebo | Xanomeline Low Dose | Xanomeline High Dose |
|-----------------------|---------|---------------------|----------------------|
| | (N=nnn) | (N=nnn) | (N=nnn) |
|---|---------|---------------------|----------------------|
| **RR interval (ms)** | | | |
| Baseline | | | |
| n | nn | nn | nn |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| Week 24 | | | |
| n | nn | nn | nn |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| Change from Baseline | | | |
| n | nn | nn | nn |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| | | | |
| **PR interval (ms)** | | | |
| Baseline | | | |
| n | nn | nn | nn |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| Week 24 | | | |
| n | nn | nn | nn |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| Change from Baseline | | | |
| n | nn | nn | nn |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| | | | |
| **QRS duration (ms)** | | | |
| Baseline | | | |
| n | nn | nn | nn |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| Week 24 | | | |
| n | nn | nn | nn |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| Change from Baseline | | | |
| n | nn | nn | nn |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| | | | |
| **QT interval (ms)** | | | |
| Baseline | | | |
| n | nn | nn | nn |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| Week 24 | | | |
| n | nn | nn | nn |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| Change from Baseline | | | |
| n | nn | nn | nn |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| | | | |
| **QTcB - Bazett corrected QT (ms)** | | | |
| Baseline | | | |
| n | nn | nn | nn |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| Week 24 | | | |
| n | nn | nn | nn |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| Change from Baseline | | | |
| n | nn | nn | nn |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| | | | |
| **QTcF - Fridericia corrected QT (ms)** | | | |
| Baseline | | | |
| n | nn | nn | nn |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| Week 24 | | | |
| n | nn | nn | nn |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| Change from Baseline | | | |
| n | nn | nn | nn |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| | | | |
| **Subjects with post-baseline QTcF > 450 ms or change from baseline > 60 ms** | nn (xx.x) | nn (xx.x) | nn (xx.x) |

---

**Notes:**
- N = number of subjects in the Safety population (`SAFFL` = Y); n = number of subjects with a non-missing value at the visit
- ECG parameters are displayed by parameter (`PARAMCD`, `PARAM`): RR interval, PR interval, QRS duration, QT interval, QT corrected by Bazett (QTcB) and QT corrected by Fridericia (QTcF)
- Visits displayed: Baseline (`AVISITN` = 0) and Week 24 (`AVISITN` = 24); the same structure is repeated for each analysis visit in the protocol schedule of assessments
- Mean (SD) are computed from the analysis value (`AVAL`) at the visit; change from baseline is `CHG` = `AVAL` - `BASE` (baseline value `BASE` at `AVISITN` = 0)
- Missing values are excluded from the summaries
- Clinically notable QTc: a subject is counted once if any post-baseline QTcF value is above 450 ms or the change from baseline is above 60 ms

**Program:** tlf-ecg.R
**Source:** ADEC, ADSL

---

*Mock Shell Template - For specification purposes only*
