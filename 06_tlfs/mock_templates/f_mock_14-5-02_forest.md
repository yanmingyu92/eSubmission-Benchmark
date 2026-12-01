# MOCK SHELL: Figure 14-5.02

## Forest Plot of Treatment Difference in Responder Analysis by Subgroup

---

**Protocol:** CDISCPILOT01
**Population:** Efficacy

---

```
+------------------------------------------------------------------------------+
|  Figure 14-5.02: Odds Ratio (Active vs Placebo) of ADAS-Cog Responder        |
|  at Week 24 (LOCF) by Subgroup - Efficacy Population                          |
+------------------------------------------------------------------------------+
|                                     Placebo   Active    Odds Ratio   95% CI   |
|  Subgroup               N   n    (%)   N   n    (%)     (95% CI)    [1]      |
|  ----------------------------- Favoring Placebo | Favoring Active ---------  |
|  Overall                nn  nn (xx.x) nn  nn (xx.x)   x.xx (x.xx; x.xx)     |
|                                                                              |
|  Age Group [2]                                                               |
|    <65                   nn  nn (xx.x) nn  nn (xx.x)   x.xx (x.xx; x.xx)     |
|    65-80                 nn  nn (xx.x) nn  nn (xx.x)   x.xx (x.xx; x.xx)     |
|    >80                   nn  nn (xx.x) nn  nn (xx.x)   x.xx (x.xx; x.xx)     |
|    Interaction p-value                                          x.xxx        |
|                                                                              |
|  Sex                                                                         |
|    Male                  nn  nn (xx.x) nn  nn (xx.x)   x.xx (x.xx; x.xx)     |
|    Female                nn  nn (xx.x) nn  nn (xx.x)   x.xx (x.xx; x.xx)     |
|    Interaction p-value                                          x.xxx        |
|                                                                              |
|  Race                                                                        |
|    White                  nn  nn (xx.x) nn  nn (xx.x)   x.xx (x.xx; x.xx)     |
|    Non-White              nn  nn (xx.x) nn  nn (xx.x)   x.xx (x.xx; x.xx)     |
|    Interaction p-value                                          x.xxx        |
|                                                                              |
|  Baseline ADAS-Cog (11) Total Score                                          |
|    < Median               nn  nn (xx.x) nn  nn (xx.x)   x.xx (x.xx; x.xx)     |
|    >= Median              nn  nn (xx.x) nn  nn (xx.x)   x.xx (x.xx; x.xx)     |
|    Interaction p-value                                          x.xxx        |
+------------------------------------------------------------------------------+
|              |---------------|------------------|---------------|            |
|             0.05            0.5                1              2            |
|                     Odds Ratio (logarithmic scale)                          |
+------------------------------------------------------------------------------+
```

---

## Figure Elements

| Element | Description |
|---------|-------------|
| Subgroups | Age Group (`AGEGR1`: <65, 65-80, >80), Sex (`SEX`: Male, Female), Race (`RACE`: White, Non-White), Baseline ADAS-Cog (11) total score split at the Efficacy population median of `BASE` |
| Response definition | Responder = subject with an improvement of at least 4 points from baseline in ADAS-Cog (11) total score (`PARAMCD` = ACTOT) at Week 24 (LOCF): `CHG` <= -4 |
| N / n (%) | N = subjects in the subgroup within the Efficacy population; n (%) = responders |
| Odds ratio | Odds of response for the active treatment group (each of Xanomeline Low Dose and Xanomeline High Dose, plotted separately) versus Placebo |
| 95% CI | Exact (Clopper-Pearson) confidence limits for the response rates; odds ratio 95% CI from a logistic regression model of response on treatment within the subgroup |
| Interaction p-value | Likelihood ratio test for the treatment by subgroup interaction term in a logistic regression model (`responder ~ treatment * subgroup`) |
| X-axis | Odds ratio on a logarithmic scale; reference line at 1 |
| Symbols | Square for point estimate, horizontal line for 95% CI; size proportional to subgroup N |

---

**Footnotes:**

[1] Odds ratio > 1 favors active treatment (higher response rate). The analysis uses the Week 24 LOCF record (`DTYPE` = LOCF where the observed value is missing) and subjects with `EFFFL` = Y and `ANL01FL` = Y.

[2] Subgroup labels are descriptive display labels, not variable names.

**Abbreviations:**
- ADAS-Cog = Alzheimer's Disease Assessment Scale - Cognitive Subscale
- CI = Confidence Interval
- LOCF = Last Observation Carried Forward

**Program:** tlf-forest.R
**Source:** ADADAS, ADSL

---

*Mock Shell Template - For specification purposes only*
