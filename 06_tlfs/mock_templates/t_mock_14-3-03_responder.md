# MOCK SHELL: Table 14-3.03

## Responder Analysis: ADAS-Cog (11) Improvement of at Least 4 Points at Week 24 - LOCF

---

**Protocol:** CDISCPILOT01
**Population:** Efficacy

---

| | Placebo | Xanomeline Low Dose | Xanomeline High Dose |
|---|---------|---------------------|----------------------|
| | (N=nnn) | (N=nnn) | (N=nnn) |
|---|---------|---------------------|----------------------|
| **Week 24 (LOCF)** | | | |
| n | nn | nn | nn |
| Responders | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| Non-responders | nn (xx.x) | nn (xx.x) | nn (xx.x) |
| | | | |
| **Treatment comparison vs Placebo** [1] | | | |
| Difference in response rate | | xx.xx | xx.xx |
| 95% CI of difference [2] | | (xx.xx; xx.xx) | (xx.xx; xx.xx) |
| p-value (CMH) [3] | | x.xxx | x.xxx |

---

**Notes:**
- N = number of subjects in the Efficacy population (`EFFFL` = Y) with an analysis value at Week 24; n = number of subjects in the category
- Responder = subject with an improvement of at least 4 points from baseline in ADAS-Cog (11) total score (`PARAMCD` = ACTOT) at Week 24 (LOCF): change from baseline `CHG` <= -4; non-responder = subject with an improvement of less than 4 points (including no change or worsening)
- The Week 24 value is the observed value (`AVISITN` = 24; `ANL01FL` = Y) or the LOCF record (`DTYPE` = LOCF) when the observed value is missing
- Subjects without a Week 24 analysis value (missing response) are excluded from the responder counts and from the denominators
- (%) = percentage of subjects with a response among subjects with an analysis value in the treatment group
- [1] Comparisons are Xanomeline Low Dose versus Placebo and Xanomeline High Dose versus Placebo; the difference is the response rate of the treatment group minus the response rate of Placebo
- [2] 95% confidence interval of the difference in response rates (exact method)
- [3] Cochran-Mantel-Haenszel test of association between treatment and response, stratified by pooled site group (`SITEGR1`)

**Abbreviations:**
- ADAS-Cog = Alzheimer's Disease Assessment Scale - Cognitive Subscale
- CMH = Cochran-Mantel-Haenszel
- LOCF = Last Observation Carried Forward
- CI = Confidence Interval

**Program:** tlf-responder.R
**Source:** ADADAS, ADSL

---

*Mock Shell Template - For specification purposes only*
