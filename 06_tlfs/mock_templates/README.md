# TLF Mock Shell Templates

## Overview

This directory contains mock shell templates for Tables, Listings, and Figures (TLFs) based on the CDISCPilot01 clinical trial. These mock shells define the expected structure, formatting, and content of each output before actual data is populated.

---

## Mock Shell Inventory

### Tables

Clean mock shells (used for code generation and documentation):

| TLF ID | File | Title | Population |
|--------|------|-------|------------|
| 14-1.01 | t_mock_14-1-01_screen.md | Screening Summary | All Screened |
| 14-1.02 | t_mock_14-1-02_deviation.md | Protocol Deviations | ITT |
| 14-1.03 | t_mock_14-1-03_demographic.md | Summary of Demographic and Baseline Characteristics | ITT |
| 14-1.04 | t_mock_14-1-04_medhist.md | Summary of Pre-Existing Medical History | ITT |
| 14-2.01 | t_mock_14-2-01_disposition.md | Subject Disposition | ITT |
| 14-2.02 | t_mock_14-2-02_conmed.md | Summary of Concomitant Medications | Safety |
| 14-2.03 | t_mock_14-2-03_exposure.md | Summary of Exposure and Treatment Compliance | Safety |
| 14-2.04 | t_mock_14-2-04_visit.md | Visit Compliance | ITT |
| 14-3.01 | t_mock_14-3-01_primary_endpoint.md | Primary Endpoint Analysis: ADAS-Cog Change from Baseline to Week 24 - LOCF | Efficacy |
| 14-3.02 | t_mock_14-3-02_cfb.md | ADAS-Cog (11) Total Score and Change from Baseline by Visit | Efficacy |
| 14-3.03 | t_mock_14-3-03_responder.md | Responder Analysis: ADAS-Cog (11) Improvement of at Least 4 Points at Week 24 - LOCF | Efficacy |
| 14-3.05 | t_mock_14-3-05_efficacy_ancova.md | ANCOVA of Change from Baseline at Week 20 | ITT |
| 14-4.01 | t_mock_14-4-01_ae_overview.md | Overview of Adverse Events | Safety |
| 14-4.02 | t_mock_14-4-02_ae_by_soc_pt.md | Adverse Events by System Organ Class and Preferred Term | Safety |
| 14-4.03 | t_mock_14-4-03_safety.md | Safety Summary | Safety |
| 14-4.04 | t_mock_14-4-04_severity.md | Treatment-Emergent Adverse Events by Maximum Severity | Safety |
| 14-6.01 | t_mock_14-6-01_lab_summary.md | Laboratory Hematology and Chemistry Values Over Time | Safety |
| 14-6.02 | t_mock_14-6-02_shift.md | Laboratory Shift Table: Reference Range Category from Baseline to Worst Post-Baseline Value | Safety |
| 14-6.03 | t_mock_14-6-03_ecg.md | Summary of ECG Parameters by Visit | Safety |

Debug mock shells (used for debug tasks; each contains intentional, seeded
specification defects and should not be used as a specification):

| TLF ID | File | Title | Population |
|--------|------|-------|------------|
| 14-1.04 | t_mock_14_1_04.md | Summary of Medical History | Safety |
| 14-2.01 | t_mock_14_2_01.md | Subject Disposition | Safety |
| 14-2.02 | t_mock_14_2_02.md | Summary of Concomitant Medications | Safety |
| 14-2.03 | t_mock_14_2_03.md | Summary of Exposure and Treatment Compliance | Safety |
| 14-3.01 | t_mock_14_3_01.md | Primary Endpoint Analysis: ADAS Cog (11) - Change from Baseline to Week 24 - LOCF | Efficacy |
| 14-3.02 | t_mock_14_3_02.md | ADAS-Cog (11) Total Score and Change from Baseline by Visit | Efficacy |
| 14-3.03 | t_mock_14_3_03.md | Responder Analysis: ADAS-Cog (11) Improvement at Week 24 - LOCF | Efficacy |
| 14-4.01 | t_mock_14_4_01.md | Overview of Adverse Events | Intent-to-Treat |
| 14-4.04 | t_mock_14_4_04.md | Treatment-Emergent Adverse Events by Severity | Safety |
| 14-5.02 | t_mock_14_5_02.md | Forest Plot of Subgroup Analysis (Odds Ratio of Responder at Week 24 - LOCF) | Efficacy |
| 14-6.01 | t_mock_14_6_01.md | Laboratory Values Over Time | Safety |
| 14-6.02 | t_mock_14_6_02.md | Laboratory Shift Table: Change from Baseline Categories from First to Last Post-Baseline Visit | Safety |

### Figures

| TLF ID | File | Title | Population |
|--------|------|-------|------------|
| 14-5.01 | f_mock_14-5-01_km_plot.md | Kaplan-Meier Plot for Time to First Dermatologic Event | Safety |
| 14-5.02 | f_mock_14-5-02_forest.md | Forest Plot of Treatment Difference in Responder Analysis by Subgroup | Efficacy |

---

## Naming Convention

Clean mock shells (code generation and documentation tasks):

- `t_mock_XX-X-XX_*.md` - Table mock shells
- `l_mock_XX-X-XX_*.md` - Listing mock shells
- `f_mock_XX-X-XX_*.md` - Figure mock shells

Where XX-X-XX corresponds to the TLF identifier.

Debug mock shells (debug tasks) use the underscore form `t_mock_XX_X_XX.md`
(TLF identifier with underscores, no descriptive suffix). The same TLF
identifier can therefore exist as a clean shell (`t_mock_14-2-01_disposition.md`)
and as a debug shell (`t_mock_14_2_01.md`); the two naming conventions are kept
as-is because benchmark tasks reference both paths. Consolidating to a single
convention is a follow-up.

---

## Data Sources

| TLF ID | Source Datasets | Notes |
|--------|-----------------|-------|
| 14-1.01 | DM, DS, ADSL | Screening and screen failure reasons |
| 14-1.02 | DS, ADSL | Protocol deviations (DSDECOD = PROTOCOL VIOLATION) |
| 14-1.03 | ADSL | Demographics and baseline characteristics |
| 14-1.04 | MH, ADSL | Pre-existing conditions with MedDRA coding |
| 14-2.01 | ADSL, DS | Disposition status and reasons |
| 14-2.02 | CM, ADSL | Concomitant medications by ATC class |
| 14-2.03 | ADSL, EX | Exposure, compliance and dose intensity |
| 14-2.04 | SV, ADSL | Visit records versus planned windows |
| 14-3.01 | ADADAS, ADSL | Primary efficacy endpoint |
| 14-3.02 | ADADAS, ADSL | Change from baseline by visit |
| 14-3.03 | ADADAS, ADSL | Responder analysis (>= 4-point improvement) |
| 14-3.05 | ADLBC, ADSL | Secondary efficacy (lab data) |
| 14-4.01 | ADAE, ADSL | Safety overview |
| 14-4.02 | ADAE, ADSL | Safety detail |
| 14-4.03 | ADAE, ADLBC, ADSL | Safety summary incl. lab abnormalities |
| 14-4.04 | ADAE, ADSL | Maximum severity per subject |
| 14-5.01 | ADTTE, ADSL | Time-to-event analysis |
| 14-5.02 | ADADAS, ADSL | Responder subgroup analysis |
| 14-6.01 | ADLBC, ADSL | Lab summary over time |
| 14-6.02 | ADLBC, ADSL | Reference range shift table |
| 14-6.03 | ADEC, ADSL | ECG parameters (ADEC not included in this package) |

---

## Program References

| TLF ID | Program | Language |
|--------|---------|----------|
| 14-1.01 | tlf-screen.R | R (to be created) |
| 14-1.02 | tlf-protocol-dev.R | R (to be created) |
| 14-1.03 | tlf-demographic.R | R |
| 14-1.04 | tlf-medhist.R | R (to be created) |
| 14-2.01 | tlf-disposition.R | R (to be created) |
| 14-2.02 | tlf-conmed.R | R (to be created) |
| 14-2.03 | tlf-exposure.R | R (to be created) |
| 14-2.04 | tlf-visit-compliance.R | R (to be created) |
| 14-3.01 | tlf-primary.R | R |
| 14-3.02 | tlf-cfb.R | R (to be created) |
| 14-3.03 | tlf-responder.R | R (to be created) |
| 14-3.05 | tlf-efficacy.R | R |
| 14-4.01 | tlf-ae-overview.R | R (to be created) |
| 14-4.02 | tlf-ae-soc-pt.R | R (to be created) |
| 14-4.03 | tlf-safety-summary.R | R (to be created) |
| 14-4.04 | tlf-ae-severity.R | R (to be created) |
| 14-5.01 | tlf-kmplot.R | R |
| 14-5.02 | tlf-forest.R | R (to be created) |
| 14-6.01 | tlf-lab-summary.R | R (to be created) |
| 14-6.02 | tlf-shift.R | R (to be created) |
| 14-6.03 | tlf-ecg.R | R (to be created) |

---

## Formatting Standards

### Numeric Display

| Statistic | Format | Example |
|-----------|--------|---------|
| N, n | Integer | 86 |
| Percentage | xx.x | 14.3 |
| Mean | xxx.xx | 75.21 |
| SD | xxx.xx | 8.59 |
| Mean (SD) | xxx.xx (xxx.xx) | 75.21 (8.59) |
| Median | xxx.xx | 76.00 |
| Min - Max | xxx.xx - xxx.xx | 52.00 - 89.00 |
| p-value | x.xxx or <0.001 | 0.045 |
| 95% CI | (xx.xx; xx.xx) | (1.23; 4.56) |

### Statistical Methods

| Analysis | Method |
|----------|--------|
| Continuous variables | Mean, SD, Median, Min, Max |
| Categorical variables | Frequency, Percentage |
| Primary endpoint | ANCOVA with baseline as covariate |
| Time-to-event | Kaplan-Meier, Log-rank test |

---

## Usage

1. Use these mock shells as templates for TLF development
2. Replace placeholder values (nn, xxx.xx, etc.) with actual data
3. Ensure all footnotes and annotations are included
4. Verify data sources match specification
5. Underscore-named shells (`t_mock_XX_X_XX.md`) are debug fixtures with seeded
   defects; use the hyphenated shell with the same TLF ID as the specification

---

*Generated for eSubmission Benchmark Package*
