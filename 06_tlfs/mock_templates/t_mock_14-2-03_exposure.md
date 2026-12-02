# MOCK SHELL: Table 14-2.03

## Summary of Exposure and Treatment Compliance

---

**Protocol:** CDISCPILOT01
**Population:** Safety

---

| Exposure Measure | Placebo | Xanomeline Low Dose | Xanomeline High Dose | Total |
|------------------|---------|---------------------|----------------------|-------|
| | (N=nnn) | (N=nnn) | (N=nnn) | (N=nnn) |
|---|---------|---------------------|----------------------|-------|
| **Number of subjects treated** | nnn | nnn | nnn | nnn |
| | | | | |
| **Treatment duration (days)** [1] | | | | |
| n | nn | nn | nn | nn |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| Median (Min - Max) | xxx.xx (xxx; xxx) | xxx.xx (xxx; xxx) | xxx.xx (xxx; xxx) | xxx.xx (xxx; xxx) |
| | | | | |
| **Number of doses administered** [2] | | | | |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| | | | | |
| **Dose compliance (%)** [3] | | | | |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| Median (Min - Max) | xxx.xx (xxx; xxx) | xxx.xx (xxx; xxx) | xxx.xx (xxx; xxx) | xxx.xx (xxx; xxx) |
| | | | | |
| **Average daily dose (mg/day)** | | | | |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| | | | | |
| **Dose intensity (%)** [4] | | | | |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |

---

**Notes:**
- N = number of subjects in the Safety population (`SAFFL` = Y); a treated subject has at least one exposure record in EX
- [1] Treatment duration = date of last exposure minus date of first exposure plus one day (`TRTEDT` - `TRTSDT` + 1; equivalent to `TRTDURD`), so that a single-day treatment has a duration of 1 day
- [2] Number of doses actually administered, derived from the exposure records in EX (`EXDOSE` with `EXSTDTC`/`EXENDTC`)
- [3] Dose compliance = (number of doses actually administered / number of doses planned over the treatment duration) x 100
- [4] Dose intensity = (total dose actually administered / planned daily dose x treatment duration in days) x 100; the total dose is `CUMDOSE` and the average daily dose is `CUMDOSE` / `TRTDURD`
- SD = standard deviation; Min = minimum; Max = maximum
- Subjects with a single exposure record are included in all summaries

**Program:** tlf-exposure.R
**Source:** ADSL, EX

---

*Mock Shell Template - For specification purposes only*
