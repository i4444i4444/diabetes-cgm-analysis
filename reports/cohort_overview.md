# Cohort overview report

Dataset: HUPA-UCM diabetes dataset, 25 patients with type 1 diabetes.
Reference: Hidalgo et al., *HUPA-UCM diabetes dataset*, Data in Brief 55 (2024) 110559, doi:10.1016/j.dib.2024.110559.

Reproduce with `notebooks/03_cohort_overview.ipynb`; the per-patient table is written to `data/processed/cohort_metrics.csv`.

## Summary

| Item | Result |
|---|---|
| Patients | 25 |
| Readings | 309,392 |
| Observation span | 7.9 to 574 days, median 13.3 days |
| Pooled TIR (70-180 mg/dL) | 71.72% |
| Median patient TIR | 58.68% |
| Patients reaching TIR 70% | 8 of 25 |
| Patients below TIR 50% | 7 of 25 |
| Pooled mean glucose | 141.43 mg/dL |
| Median patient mean glucose | 159.11 mg/dL |
| Patients spending more than 5% below 70 mg/dL | 13 of 25 |
| Patients spending more than 1% below 54 mg/dL | 12 of 25 |
| Patients with CV above 36% | 15 of 25 |
| GMI range | 6.00 to 8.11, median 7.12 |

## Metrics and targets

| Metric | Definition | Clinical target |
|---|---|---|
| TBR2 | share of readings below 54 mg/dL | below 1% |
| TBR | share of readings below 70 mg/dL | below 4% |
| TIR | share of readings from 70 to 180 mg/dL | above 70% |
| TAR | share of readings above 180 mg/dL | below 25% |
| TAR2 | share of readings above 250 mg/dL | below 5% |
| CV | standard deviation divided by mean, in % | below 36% |
| GMI | 3.31 + 0.02392 x mean glucose | individual target |

Both bounds of TIR belong to the target range. TBR includes TBR2, and TAR includes TAR2, so the five range shares add up to 100%. Targets follow the international consensus on time in range (Battelino et al., *Diabetes Care* 2019).

GMI is an estimate of HbA1c computed from mean glucose, not a laboratory measurement.

## Pooled versus patient-level

The grid is exactly 5 minutes, and coverage is 100% for every patient, so a share of readings is also a share of time. Pooled metrics give every row the same weight; patient-level metrics give every patient the same weight.

| Metric | Pooled | Patient mean | Patient median | Min | Max |
|---|---|---|---|---|---|
| Mean glucose, mg/dL | 141.43 | 155.31 | 159.11 | 112.55 | 200.80 |
| Median glucose, mg/dL | 132.00 | 148.21 | 146.00 | 98.67 | 207.00 |
| Standard deviation, mg/dL | 57.09 | 61.36 | 61.33 | 35.45 | 84.74 |
| CV, % | 40.36 | 39.55 | 38.93 | 23.80 | 53.15 |
| TBR2, % | 1.50 | 2.57 | 0.92 | 0.00 | 12.92 |
| TBR, % | 6.59 | 7.44 | 6.36 | 0.00 | 23.86 |
| TIR, % | 71.72 | 60.70 | 58.68 | 35.70 | 88.79 |
| TAR, % | 21.70 | 31.86 | 33.09 | 5.72 | 61.91 |
| TAR2, % | 5.13 | 10.06 | 8.86 | 0.00 | 26.17 |
| GMI, % | 6.69 | 7.03 | 7.12 | 6.00 | 8.11 |

The pooled TIR is above the 70% target, while the median patient is below it. The reason is record length:

- HUPA0027 has 165,306 readings, 53.43% of the dataset, and TIR 79.46%.
- HUPA0026 has 40,605 readings (13.12%) and TIR 53.54%.
- HUPA0028 has 25,902 readings (8.37%) and TIR 88.79%.
- Together these three patients hold 74.93% of all rows.

A pooled value therefore describes an average recorded day, not a typical patient. Both views are reported below.

## Per patient

Sorted by TIR from the lowest to the highest.

| Patient | Days | Mean, mg/dL | CV, % | TBR2, % | TBR, % | TIR, % | TAR, % | GMI, % |
|---|---|---|---|---|---|---|---|---|
| HUPA0017 | 12.5 | 200.80 | 34.59 | 0.61 | 2.39 | 35.70 | 61.91 | 8.11 |
| HUPA0009 | 13.2 | 193.74 | 23.80 | 0.00 | 0.00 | 41.45 | 58.55 | 7.94 |
| HUPA0014 | 13.3 | 188.06 | 38.53 | 1.41 | 4.05 | 44.06 | 51.89 | 7.81 |
| HUPA0020 | 9.9 | 194.28 | 40.55 | 0.31 | 3.56 | 44.76 | 51.68 | 7.96 |
| HUPA0004 | 11.1 | 180.38 | 46.03 | 4.71 | 9.70 | 44.82 | 45.48 | 7.62 |
| HUPA0007 | 13.4 | 173.15 | 45.43 | 3.99 | 8.94 | 45.86 | 45.19 | 7.45 |
| HUPA0024 | 10.1 | 166.94 | 39.86 | 2.17 | 7.79 | 48.38 | 43.83 | 7.30 |
| HUPA0018 | 13.5 | 143.68 | 48.91 | 10.94 | 17.59 | 51.35 | 31.07 | 6.75 |
| HUPA0016 | 13.3 | 150.21 | 53.15 | 6.02 | 15.15 | 51.76 | 33.09 | 6.90 |
| HUPA0026 | 141.0 | 162.99 | 42.13 | 3.09 | 7.71 | 53.54 | 38.75 | 7.21 |
| HUPA0006 | 7.9 | 165.20 | 51.29 | 1.53 | 8.65 | 56.03 | 35.33 | 7.26 |
| HUPA0001 | 14.2 | 181.44 | 38.93 | 0.27 | 1.44 | 56.49 | 42.07 | 7.65 |
| HUPA0015 | 13.2 | 163.52 | 41.61 | 1.03 | 4.17 | 58.68 | 37.16 | 7.22 |
| HUPA0002 | 11.0 | 113.47 | 52.12 | 12.92 | 23.86 | 61.49 | 14.65 | 6.02 |
| HUPA0019 | 12.9 | 162.93 | 37.16 | 0.05 | 2.69 | 62.38 | 34.92 | 7.21 |
| HUPA0011 | 13.3 | 159.11 | 35.88 | 0.13 | 2.68 | 65.07 | 32.25 | 7.12 |
| HUPA0003 | 13.1 | 143.27 | 42.80 | 0.48 | 7.03 | 67.67 | 25.31 | 6.74 |
| HUPA0005 | 13.4 | 147.70 | 33.71 | 0.49 | 2.95 | 71.82 | 25.22 | 6.84 |
| HUPA0010 | 10.3 | 135.89 | 42.39 | 0.81 | 8.33 | 74.83 | 16.83 | 6.56 |
| HUPA0021 | 8.1 | 137.33 | 33.48 | 0.30 | 4.74 | 74.99 | 20.27 | 6.59 |
| HUPA0022 | 14.0 | 112.55 | 35.90 | 5.92 | 15.39 | 78.90 | 5.72 | 6.00 |
| HUPA0023 | 13.6 | 133.05 | 32.46 | 0.92 | 4.31 | 79.25 | 16.43 | 6.49 |
| HUPA0027 | 574.0 | 130.83 | 35.36 | 0.64 | 6.36 | 79.46 | 14.17 | 6.44 |
| HUPA0025 | 13.9 | 113.85 | 35.18 | 4.92 | 13.38 | 79.91 | 6.71 | 6.03 |
| HUPA0028 | 89.9 | 128.44 | 27.60 | 0.63 | 3.08 | 88.79 | 8.13 | 6.38 |

## Clinical flags

- 8 of 25 patients reach TIR 70%; 17 do not, and 7 are below 50%.
- 13 of 25 patients spend more than 5% of time below 70 mg/dL; 12 spend more than 1% below 54 mg/dL.
- 15 of 25 patients have CV above 36%.
- 17 of 25 patients spend more than 25% of time above 180 mg/dL.
- 4 patients have no basal records, 3 have no bolus records, and 3 have no carbohydrate records.

## Findings

1. The cohort is heterogeneous. TIR spans 35.70 to 88.79%, mean glucose 112.55 to 200.80 mg/dL, and CV 23.80 to 53.15%.
2. The median patient is not at target: median TIR is 58.68%, and only 8 of 25 patients reach 70%.
3. Pooled TIR (71.72%) looks better than the median patient because HUPA0027 alone supplies 53.43% of all rows. Pooled and patient-level results must be reported together.
4. Hypoglycemia is frequent: 24 of 25 patients have readings below 70 mg/dL, and 13 spend more than 5% of time there. The worst cases are HUPA0002 (23.86% below 70, 12.92% below 54) and HUPA0018 (17.59% and 10.94%).
5. High TIR does not exclude hypoglycemia: HUPA0025 has TIR 79.91% and 13.38% below 70; HUPA0022 has TIR 78.90% and 15.39% below 70.
6. Low CV does not mean good control: HUPA0009 has the lowest CV (23.80%) but TIR 41.45% and mean 193.74 mg/dL. The glucose is stable at a high level.
7. Record length is very uneven. The correlation between the number of readings and TIR is 0.29, which is weak and should not be read as a causal effect.

## Limitations

- Glucose is interpolated from a 15-minute sensor to a 5-minute grid, so consecutive rows are not independent. Inferential statistics and machine learning need block-aware validation.
- The sensor floor is 40 mg/dL, which underestimates time below range for patients with many clipped values, especially HUPA0002 and HUPA0018.
- The dataset has 25 patients and no clinical metadata in this table: age, diabetes duration, HbA1c, and therapy type are not available here.
- GMI is derived from mean glucose, not measured in a laboratory.
- Metrics are shares of readings. They are valid time shares because coverage is complete, but they do not show when the excursions happen.

## Files

| File | Content |
|---|---|
| `notebooks/03_cohort_overview.ipynb` | definitions, calculations, four figures, interpretation |
| `data/processed/cohort_metrics.csv` | per-patient metrics table |
| `reports/cohort_overview.md` | this report |
| `reports/figures/10_time_in_ranges_by_patient.png` | stacked time-in-ranges chart, Russian labels |
| `reports/figures/11_mean_glucose_by_patient.png` | mean glucose and standard deviation, Russian labels |
| `reports/figures/12_cv_by_patient.png` | coefficient of variation, Russian labels |
| `reports/figures/13_readings_vs_tir.png` | record length versus TIR, Russian labels |
