# Data quality report

Dataset: HUPA-UCM diabetes dataset, 25 patients with type 1 diabetes.
Reference: Hidalgo et al., *HUPA-UCM diabetes dataset*, Data in Brief 55 (2024) 110559, doi:10.1016/j.dib.2024.110559.
Reproduce with `scripts/audit_quality.py`; the explained version is `notebooks/02_data_quality.ipynb`.

## Summary

| Check | Result | Status |
|---|---|---|
| Total readings | 309,392 | ok |
| Patients | 25 | ok |
| Observed period | 2018-06 .. 2022-05 | ok |
| Duplicate (patient, time) pairs | 0 | ok |
| Grid interval | exactly 5 minutes, no gaps | ok |
| Missing values | 0 | explained: gaps were filled by the dataset authors |
| Coverage per patient | 100% for all 25 | ok |
| Readings equal to the previous one | 5.23% | explained: interpolation from a 15-minute sensor |
| Glucose exactly 40 mg/dL | 1,175 readings (0.38%) | explained: sensor floor |
| Glucose above 400 mg/dL | 107 readings (0.03%) | caveat |
| Negative bolus volumes | 4 rows (HUPA0017) | error, rows removed |

## Units

| Column | Definition in the paper | Units |
|---|---|---|
| `glucose` | blood glucose value | mg/dL |
| `calories` | calories burned in the time interval | kcal per 5 min |
| `heart_rate` | heart frequency | bpm |
| `steps` | steps taken in the time interval | steps per 5 min |
| `basal_rate` | basal insulin infusions in the time interval | U per 5 min |
| `bolus_volume_delivered` | insulin bolus injections in the time interval | U |
| `carb_input` | servings of carbohydrates, 1 serving = 10 g | servings |

## Columns

| Column | Zero share | Non-zero events | Median | Min | Max | Usable for analysis |
|---|---|---|---|---|---|---|
| glucose | 0.00% | 309,392 | 132.0 | 40.0 | 444.0 | yes, with the clipping caveat |
| calories | 2.33% | 302,192 | 6.295 | 0.0 | 106.35 | yes, as activity, not intake |
| heart_rate | 0.00% | 309,392 | 75.419 | 32.4 | 195.6 | yes |
| steps | 70.90% | 90,042 | 54.0 | 0.0 | 842.0 | yes |
| basal_rate | 37.32% | 193,941 | 0.066 | 0.0 | 0.25 | yes, for 21 patients with pump data |
| bolus_volume_delivered | 98.84% | 3,591 | 4.0 | -3.0 | 19.8 | yes, after removing 4 negative rows |
| carb_input | 99.14% | 2,646 | 3.5 | 0.0 | 130.0 | only after a per-patient unit check |

Median is computed over non-zero values only.

## Per patient

Coverage is 100% everywhere, so there are no holes in the time series.

Clipping at the sensor floor is not evenly distributed:

| Patient | Share of readings at 40 mg/dL |
|---|---|
| HUPA0002 | 5.82% |
| HUPA0018 | 4.16% |
| HUPA0022 | 2.61% |
| HUPA0025 | 1.85% |
| HUPA0026 | 1.23% |

Treatment data is missing for five patients:

- no basal records: HUPA0011, HUPA0014, HUPA0015, HUPA0018
- no bolus records: HUPA0011, HUPA0015, HUPA0018
- no carbohydrate records: HUPA0015, HUPA0018, HUPA0020

These are the patients on multiple daily injections, who entered insulin and meals manually in a mobile application.

## Unit checks

`carb_input` is bimodal. The median event is 3.5 servings (35 g) and the 90th percentile is 7 servings, but 90 events (3.4%) exceed 20 servings, with a maximum of 130. Under the documented unit, the median daily intake of HUPA0022 would be 2785 g per day, which is impossible; read as grams, 278.5 g per day is ordinary. Part of the values appear to be recorded in grams without division by 10.

`basal_rate` is consistent with the documented conversion to 5-minute intervals: the median rate times 288 gives 6.0 to 38.4 U per day, which is a plausible basal dose range.

## Decisions

- Clipped values at 40 mg/dL are kept as recorded. They reflect the sensor floor, not a data entry error, but they bias the minimum and the time below range.
- `carb_input` is used only after a per-patient unit check; events above 20 servings are treated as grams.
- Negative bolus rows in HUPA0017 are removed before any insulin aggregation.
- `calories` is used as a physical activity signal only; it is expenditure, not food intake.
- Patients without treatment data are excluded from insulin and meal analyses, not from glucose analyses.

## Limitations

- Glucose has an effective resolution of 15 minutes and is linearly interpolated in between, so consecutive 5-minute readings are not independent samples.
- Carbohydrates are self-reported; the paper names estimation error as a limitation.
- The Fitbit device and the CGM were sampled at different rates, so activity and glucose are not perfectly time-aligned.
