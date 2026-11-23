# Data dictionary

## Source

HUPA-UCM diabetes dataset: 25 patients with type 1 diabetes, Hospital Universitario Principe de Asturias (Alcala de Henares) and Universidad Complutense de Madrid.

Reference: Hidalgo et al., *HUPA-UCM diabetes dataset*, Data in Brief 55 (2024) 110559, doi:10.1016/j.dib.2024.110559. Data: doi:10.17632/3hbcscwz44.1.

25 CSV files, separator `;`, one file per patient (`HUPA0001P.csv` -> `HUPA0001`). Collection period: 2018-06 .. 2022-05. Timestamps are local time, timezone is not specified. The 5-minute grid was produced by the dataset authors: glucose was recorded every 15 minutes and linearly interpolated, gaps in the other variables were set to zero.

## Columns

| Column | Meaning | Units | Comment |
|---|---|---|---|
| patient_id | patient identifier | — | derived from the file name |
| time | measurement timestamp | — | exactly 5-minute grid |
| glucose | continuous glucose monitor reading | mg/dL | recorded every 15 min, interpolated to 5 min |
| calories | calories burned in the interval | kcal per 5 min | expenditure, not food intake |
| heart_rate | heart rate | bpm | linearly interpolated |
| steps | step count in the interval | steps per 5 min | |
| basal_rate | basal insulin infused in the interval | U per 5 min | daily dose divided by 288 |
| bolus_volume_delivered | bolus insulin delivered in the interval | U | |
| carb_input | carbohydrate intake | servings, 1 serving = 10 g | grams were divided by 10 |

## Known issues

1. No missing values at all: the authors filled the gaps and interpolated glucose, heart rate and basal insulin.
2. 5.23% of glucose readings equal the previous one, a side effect of interpolation from a 15-minute sensor. The effective resolution is 15 minutes.
3. The minimum is exactly 40 mg/dL: that is the measuring floor of the FreeStyle Libre sensor, not an input error. 1,175 readings (0.38%) are clipped, and HUPA0002 and HUPA0018 are affected most.
4. `carb_input` units are documented but applied inconsistently: 90 events are above 20 servings, so part of the values look like grams.
5. Five patients have incomplete treatment data. Basal is absent for HUPA0011, HUPA0014, HUPA0015 and HUPA0018; bolus for HUPA0011, HUPA0015 and HUPA0018; carbohydrates for HUPA0015, HUPA0018 and HUPA0020. Patients on multiple daily injections entered insulin and meals manually.
6. `bolus_volume_delivered` contains 4 negative values (-3.0 and -1.0) in HUPA0017.

## Decisions

- Timestamps are kept as local time, no timezone conversion.
- Units are not converted in the loader; conversions are applied in the analysis and documented next to the metric.
- `carb_input` is used only after a per-patient unit check; events above 20 servings are treated as grams.
- Negative bolus rows are removed before any insulin aggregation.
