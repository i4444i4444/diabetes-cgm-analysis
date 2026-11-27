# Daily profiles report

Dataset: HUPA-UCM diabetes dataset, 25 patients with type 1 diabetes.
Reference: Hidalgo et al., *HUPA-UCM diabetes dataset*, Data in Brief 55 (2024) 110559, doi:10.1016/j.dib.2024.110559.

Reproduce with `notebooks/04_daily_profiles.ipynb`; tables are written to `data/processed/hourly_profile.csv` and `data/processed/weekday_weekend.csv`.

## Summary

| Question | Answer |
|---|---|
| Lowest hour of the pooled day | 14:00, 130.8 mg/dL |
| Highest hour of the pooled day | 19:00, 152.6 mg/dL |
| Night (00:00-05:00) mean | 139.1 mg/dL |
| Day (06:00-23:00) mean | 142.2 mg/dL |
| Weekday vs weekend pooled | 141.1 vs 142.3 mg/dL |
| Patients higher on weekend | 13 of 25, median difference 0.7 mg/dL |
| Mean post-meal rise | 15.4 mg/dL, peak at 60 minutes |
| Consistent nocturnal dip | no: minimum hour ranges 00:00 to 23:00 |

## Hour-of-day profile

The pooled mean glucose for each hour shows:

- Morning rise from about 135 mg/dL at 07:00 to 148 mg/dL at 11:00 (dawn phenomenon).
- Midday dip to the lowest point of the day, 130.8 mg/dL at 14:00.
- Evening peak at 19:00-22:00, reaching 152.6 mg/dL at 19:00.
- The night (00:00-05:00) stays around 137-142 mg/dL and is not the lowest part of the day.

The per-patient heatmap shows this shape is an average of very different individual patterns.

## Weekday versus weekend

No strong cohort-level weekday effect:

- Pooled means differ by 1.2 mg/dL (141.1 weekdays, 142.3 weekends).
- 13 of 25 patients are higher on weekends, and the median difference is 0.7 mg/dL.
- Individual differences are far larger: HUPA0004 is 46.3 mg/dL lower on weekends, HUPA0016 is 45.0 mg/dL higher. With only a few weekend days per patient, these are noisy.

## Post-meal rise

Aligned to 2,646 carbohydrate events, glucose rises from a baseline of about 121.0 mg/dL to a peak 15.4 mg/dL higher at 60 minutes, then holds around 135-136 mg/dL for the next two hours.

The baseline of 121 mg/dL is below the cohort mean of 141 mg/dL, as expected: people tend to eat when glucose is lower.

## Nocturnal dip

There is no consistent nocturnal dip:

- The hour of the minimum mean glucose is scattered from 00:00 to 23:00 across patients.
- The pooled night mean (139.1 mg/dL) is only 3.1 mg/dL below the day mean (142.2 mg/dL).
- The lowest point of the pooled day is at 14:00, in the afternoon.

The more consistent features are the morning rise and the evening peak.

## Conclusions

1. The pooled day has a morning rise, a midday dip around 14:00, and an evening peak around 19:00-22:00.
2. There is no reliable nocturnal dip in this cohort.
3. Weekday and weekend means are nearly identical at the cohort level.
4. A typical meal raises glucose by about 15 mg/dL, peaking at 60 minutes.
5. Individual daily patterns are heterogeneous, matching the heterogeneity in the cohort overview.

## Limitations

- Glucose is interpolated from a 15-minute sensor, so the hourly profile and the meal curve are smoother than the raw signal.
- The meal curve averages every carbohydrate event regardless of size, insulin, or activity.
- Most patients have 8-14 days, so weekday and day-of-week patterns are noisy for them.
- Timestamps are local time with no timezone; "hour of day" is the patient's local clock.

## Files

| File | Content |
|---|---|
| `notebooks/04_daily_profiles.ipynb` | calculations, five figures, interpretation |
| `data/processed/hourly_profile.csv` | pooled hourly mean, median, std, count |
| `data/processed/weekday_weekend.csv` | per-patient weekday and weekend means |
| `reports/daily_profiles.md` | this report |
| `reports/figures/14_hourly_profile.png` | pooled hour-of-day profile |
| `reports/figures/15_hour_by_patient.png` | hour by patient heatmap |
| `reports/figures/16_hupa0027_hour_by_weekday.png` | HUPA0027 hour by day-of-week heatmap |
| `reports/figures/17_weekday_weekend.png` | weekday versus weekend scatter |
| `reports/figures/18_post_meal_glucose.png` | glucose after a carbohydrate event |