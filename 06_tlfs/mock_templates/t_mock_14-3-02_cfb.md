# MOCK SHELL: Table 14-3.02

## ADAS-Cog (11) Total Score and Change from Baseline by Visit

---

**Protocol:** CDISCPILOT01
**Population:** Efficacy

---

| | Placebo | Xanomeline Low Dose | Xanomeline High Dose |
|---|---------|---------------------|----------------------|
| | (N=nnn) | (N=nnn) | (N=nnn) |
|---|---------|---------------------|----------------------|
| **BASELINE** | | | |
| n | nn | nn | nn |
| Mean (SD) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) | xxx.xx (xxx.xx) |
| Median (Min - Max) | xxx.xx (xxx; xxx) | xxx.xx (xxx; xxx) | xxx.xx (xxx; xxx) |
| | | | |
| **WEEK 8** | | | |
| n | nn | nn | nn |
| Mean (SE) | xxx.xx (x.xx) | xxx.xx (x.xx) | xxx.xx (x.xx) |
| Change from Baseline | | | |
| n | nn | nn | nn |
| Mean (SE) | xxx.xx (x.xx) | xxx.xx (x.xx) | xxx.xx (x.xx) |
| 95% CI of Mean Change [1] | (xxx.xx; xxx.xx) | (xxx.xx; xxx.xx) | (xxx.xx; xxx.xx) |
| p-value vs Placebo [2] | | x.xxx | x.xxx |
| | | | |
| **WEEK 16** | | | |
| n | nn | nn | nn |
| Mean (SE) | xxx.xx (x.xx) | xxx.xx (x.xx) | xxx.xx (x.xx) |
| Change from Baseline | | | |
| n | nn | nn | nn |
| Mean (SE) | xxx.xx (x.xx) | xxx.xx (x.xx) | xxx.xx (x.xx) |
| 95% CI of Mean Change [1] | (xxx.xx; xxx.xx) | (xxx.xx; xxx.xx) | (xxx.xx; xxx.xx) |
| p-value vs Placebo [2] | | x.xxx | x.xxx |
| | | | |
| **WEEK 24** | | | |
| n | nn | nn | nn |
| Mean (SE) | xxx.xx (x.xx) | xxx.xx (x.xx) | xxx.xx (x.xx) |
| Change from Baseline | | | |
| n | nn | nn | nn |
| Mean (SE) | xxx.xx (x.xx) | xxx.xx (x.xx) | xxx.xx (x.xx) |
| 95% CI of Mean Change [1] | (xxx.xx; xxx.xx) | (xxx.xx; xxx.xx) | (xxx.xx; xxx.xx) |
| p-value vs Placebo [2] | | x.xxx | x.xxx |

---

**Notes:**
- N = number of subjects in the Efficacy population (`EFFFL` = Y); n = number of subjects with an observed value at the visit
- Values are the ADAS-Cog (11) total score (`PARAMCD` = ACTOT); change from baseline is `CHG` = `AVAL` - `BASE`, where `BASE` is the baseline value (`AVISITN` = 0)
- The baseline visit is displayed as observed values only; change from baseline rows are not produced for the baseline visit
- Weeks 8, 16 and 24 use observed values (`AVISITN` = 8, 16, 24; `ANL01FL` = Y); the Week 24 analysis additionally includes the LOCF record (`DTYPE` = LOCF) for subjects without an observed Week 24 value
- SE = standard error of the mean, computed from the non-missing values at the visit (missing values excluded)
- [1] 95% confidence interval of the mean change based on the t distribution with n - 1 degrees of freedom
- [2] p-value from an analysis of covariance of change from baseline with treatment, pooled site group (`SITEGR1`) and baseline value (`BASE`) as covariates; comparison of the treatment group with Placebo

**Program:** tlf-cfb.R
**Source:** ADADAS, ADSL

---

*Mock Shell Template - For specification purposes only*
