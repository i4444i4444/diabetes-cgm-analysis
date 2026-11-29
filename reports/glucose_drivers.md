# Glucose drivers report

Dataset: HUPA-UCM diabetes dataset, 25 patients with type 1 diabetes.
Reference: Hidalgo et al., *HUPA-UCM diabetes dataset*, Data in Brief 55 (2024) 110559, doi:10.1016/j.dib.2024.110559.

Reproduce with `notebooks/05_glucose_drivers.ipynb`; tables are written to `data/processed/meal_response.csv`, `bolus_response.csv`, and `activity_response.csv`.

## Summary

| Question | Answer |
|---|---|
| Strongest contemporaneous correlation | heart rate, median r = 0.074 |
| Weakest contemporaneous correlation | basal insulin, median r = -0.009 |
| Median rise 60 minutes after a meal | 14.0 mg/dL |
| Correlation between logged grams and the rise | -0.119 |
| Bolus events | 3,591: 1,766 with a meal, 1,825 isolated |
| Isolated correction, 3-hour change | -43.8 mg/dL |
| Meal bolus, 3-hour change | +2.3 mg/dL |
| Activity bouts | 12,010 |
| 60-minute change after a bout vs quiet | -5.3 vs -1.3 mg/dL |
| Patients falling more after activity | 17 of 25 |

## Contemporaneous correlation

Pearson correlation between glucose and each driver on the same 5-minute row, per patient:

- Median r ranges from -0.009 (basal) to 0.074 (heart rate).
- Bolus 0.025, carbohydrates -0.007, steps 0.017, calories 0.034.
- The driver columns are zero-inflated: bolus is zero in 98.84% of rows, carbohydrates in 99.14%, steps in 70.90%, basal in 37.32%.

Zero inflation and delayed physiological effects pull all correlations towards zero, so event studies are more informative.

## Meals

`carb_input` is documented as 10 g servings; values above 20 are treated as grams, following the data dictionary. There are 2,646 carbohydrate events with a median logged amount of 30 g.

| Logged amount | Events | Mean glucose at meal | Rise at 60 min |
|---|---|---|---|
| <20 g | 611 | 110.6 | 18.9 |
| 20-40 g | 746 | 113.3 | 22.5 |
| 40-60 g | 772 | 126.7 | 11.3 |
| 60-80 g | 344 | 129.9 | 7.3 |
| >80 g | 173 | 147.9 | 6.9 |

The rise does not grow with the logged meal size; it shrinks. The median rise at 60 minutes is 14.0 mg/dL and the correlation between logged grams and the rise is -0.119.

This is evidence that `carb_input` is an unreliable measure of meal size, not that large meals raise glucose less:

- The units are inconsistent: some entries are servings, some look like grams.
- Large meals may be more likely to be covered by a bolus; snacks are often unbolused.
- Large meals are logged when glucose is already high: the >80 g group starts at 147.9 mg/dL against 110.6 mg/dL in the <20 g group.

The meal itself still raises glucose by about 14 mg/dL at 60 minutes.

## Bolus insulin

Every bolus is classified by whether a carbohydrate event was recorded within 30 minutes.

- 1,766 of 3,591 boluses are meal boluses; 1,825 are isolated corrections.
- Isolated corrections start at 186.3 mg/dL and fall by 43.8 mg/dL over three hours.
- Meal boluses start at 136.8 mg/dL, rise by 10.1 mg/dL in the first hour, and end 2.3 mg/dL above the starting level: the meal and the insulin roughly cancel out.

Corrections are given because glucose is high, so part of the fall is regression to the mean. Bolus and meal entries are made together, so their effects cannot be separated.

## Physical activity

A bout starts when a 5-minute row has at least 100 steps, roughly 20 steps per minute, and the previous row has fewer than 100 steps. Quiet windows are rows with zero steps.

- 29,878 activity rows become 12,010 bouts.
- The median 60-minute change is -5.3 mg/dL after a bout and -1.3 mg/dL in quiet windows.
- 17 of 25 patients fall more after activity.
- Bouts start at a higher glucose (152.8 mg/dL), so they are not a random sample of the day.
- A short pause splits a walk into two bouts.

## Conclusions

1. Simple correlations are weak, because the driver columns are mostly zero and the effects are delayed.
2. A meal raises glucose by about 14 mg/dL at 60 minutes, but the logged meal size does not predict the rise.
3. Isolated correction boluses are followed by a 44 mg/dL fall over three hours; meal boluses keep glucose roughly flat.
4. Activity bouts are followed by a small fall: -5.3 mg/dL over an hour against -1.3 mg/dL in quiet windows.
5. Event studies answer the question more clearly than a single correlation number.

## Limitations

- The data are observational. None of these comparisons identifies a causal effect.
- `carb_input` mixes servings and grams, and some meals are not logged.
- Bolus and carbohydrate entries are made together, so their effects cannot be separated.
- Zero-inflated columns attenuate correlations.
- Glucose is interpolated from a 15-minute sensor, and event windows overlap.
- Five patients have incomplete treatment data, and the cohort has only 25 patients.

## Files

| File | Content |
|---|---|
| `notebooks/05_glucose_drivers.ipynb` | calculations, four charts, interpretation |
| `data/processed/meal_response.csv` | mean glucose after a meal by logged size |
| `data/processed/bolus_response.csv` | mean glucose after isolated and meal boluses |
| `data/processed/activity_response.csv` | per-patient 60-minute change, bout versus quiet |
| `reports/glucose_drivers.md` | this report |
