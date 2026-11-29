# Diabetes CGM Analysis

## Overview

This project explores continuous glucose monitoring (CGM) data and related physiological and behavioral measurements using Python. The goal is to validate the dataset, investigate glucose patterns, and prepare the data for further analysis and storage in PostgreSQL.

The project is currently focused on data validation and exploratory data analysis (EDA).

## Objectives

- Validate the structure and quality of CSV files.
- Check missing values, duplicate records, and timestamp validity.
- Analyze time intervals between consecutive measurements.
- Explore glucose dynamics and distributions.
- Calculate descriptive statistics and compare glucose ranges.
- Summarise time in range and glucose variability across the cohort.
- Analyze daily glucose profiles, weekdays versus weekends, and post-meal rises.
- Investigate relationships between glucose, insulin delivery, carbohydrate intake, and physical activity.
- Prepare the dataset for PostgreSQL integration.

## Dataset

The dataset consists of 25 CSV files containing time-series measurements.

Available variables include:

| Variable | Description |
|---|---|
| `time` | Timestamp of the observation |
| `glucose` | Glucose measurement |
| `calories` | Calories-related measurement |
| `heart_rate` | Heart rate |
| `steps` | Step count |
| `basal_rate` | Basal insulin delivery |
| `bolus_volume_delivered` | Delivered bolus insulin |
| `carb_input` | Recorded carbohydrate intake |

The exact units and semantics of individual variables should be confirmed using the dataset documentation.

## Project structure

```
data/
  raw/          original CSV files (not committed)
  processed/    patients.parquet and small result tables
notebooks/      steps 01-05, run in order
reports/        written summaries of each step
scripts/        raw-data validation and quality audit
src/            builder for the combined parquet table
sql/            schema, loader, and SQL queries
```

## Data Validation

The validation script checks:

- Number of records and columns
- Column names and data types
- Missing values
- Duplicate rows and timestamps
- Invalid timestamps
- Descriptive statistics
- Time intervals between consecutive observations

### Initial Validation Results

The initial validation covered all 25 CSV files and reported:

- **Total records:** 309,392
- **Missing values:** 0
- **Duplicate rows:** 0
- **Invalid timestamps:** 0

These results describe structural checks and do not guarantee that every measurement is valid or clinically plausible.

## Notebook guide

Run the notebooks from the `notebooks/` folder, in order. Each notebook reads `data/processed/patients.parquet` and writes a report in `reports/`.

| Step | Notebook | Question | Report |
|---|---|---|---|
| 1 | `01_data_exploration.ipynb` | What does the table look like, and what does one patient look like? | - |
| 2 | `02_data_quality.ipynb` | Can the data be used? Units, zeros, clipping, and missing treatment data. | `reports/data_quality.md` |
| 3 | `03_cohort_overview.ipynb` | How much time is in range, and how different are the patients? | `reports/cohort_overview.md` |
| 4 | `04_daily_profiles.ipynb` | When during the day does glucose change? | `reports/daily_profiles.md` |
| 5 | `05_glucose_drivers.ipynb` | Which recorded signals move with glucose? | `reports/glucose_drivers.md` |

## Step 1: Data exploration

The notebook `01_data_exploration.ipynb` includes:

- Loading the unified dataset and verifying its size and patient count
- Glucose measurements over time for one participant
- A glucose distribution histogram
- Descriptive statistics: mean, median, standard deviation, minimum, and maximum
- Percentages of measurements within selected glucose ranges

Further analysis extends these results to all participants.

## Step 2: Data quality

`notebooks/02_data_quality.ipynb` checks whether the data can be used:

- Structure: duplicates and gaps in the 5-minute grid
- Glucose: clipping at the 40 mg/dL sensor floor and repeated values
- Every column: zero share, number of events, and range
- Units: carbohydrates and basal insulin

Key results: the grid is complete and has no duplicates; 1,175 readings (0.38%) sit at the sensor floor; `carb_input` mixes servings and grams; four patients have no basal data. The full report is `reports/data_quality.md`.

## Step 3: Cohort overview

`notebooks/03_cohort_overview.ipynb` describes all 25 patients:

- Definitions of TBR2, TBR, TIR, TAR, TAR2, CV, and GMI
- A per-patient table written to `data/processed/cohort_metrics.csv`
- Pooled and patient-level metrics, reported separately because HUPA0027 supplies 53.43% of all rows
- A stacked time-in-ranges chart, mean glucose with standard deviation, coefficient of variation, and record length per patient
- Clinical flags and limitations

Key results: pooled TIR is 71.72%, median patient TIR is 58.68%, 8 of 25 patients reach the 70% target, and 13 of 25 spend more than 5% of time below 70 mg/dL. The full report is `reports/cohort_overview.md`.

## Step 4: Daily profiles

`notebooks/04_daily_profiles.ipynb` looks at when glucose changes during the day:

- Pooled hour-of-day profile: morning rise, midday dip, and evening peak
- Hour-of-day profiles for individual patients
- Weekday versus weekend comparison
- Post-meal rise aligned to carbohydrate events
- No consistent nocturnal dip

Key results: the pooled day peaks at 152.6 mg/dL at 19:00 and dips to 130.8 mg/dL at 14:00; weekday and weekend means differ by only 1.2 mg/dL; a typical meal raises glucose 15.4 mg/dL, peaking at 60 minutes. The full report is `reports/daily_profiles.md`.

## Step 5: Glucose drivers

`notebooks/05_glucose_drivers.ipynb` looks at which recorded signals move with glucose:

- Contemporaneous correlations for insulin, carbohydrates, activity, and heart rate
- Glucose response to meals of different logged sizes
- Isolated correction boluses versus meal boluses
- Activity bouts versus quiet windows

Key results: a meal raises glucose by about 14 mg/dL at 60 minutes, but the logged meal size does not predict the rise; isolated corrections are followed by a 44 mg/dL fall over three hours; activity bouts are followed by a -5.3 mg/dL change over an hour against -1.3 mg/dL in quiet windows. The full report is `reports/glucose_drivers.md`.

## SQL

`sql/` contains a minimal PostgreSQL layer: one `measurements` table, a loader for `data/processed/patients.parquet`, and five queries that reproduce the core checks from notebooks 02-04. See `sql/README.md` for setup, query descriptions, and expected results.

## How to Run

1. Install the dependencies:

   ```bash
   pip install -r requirements.txt
   ```

2. Place the raw CSV files into `data/raw/`.

3. Build the unified dataset. This writes `data/processed/patients.parquet` and `data/processed/coverage.csv`:

   ```bash
   python src/data.py
   ```

   Expected output:

   ```
   Rows: 309392
   Patients: 25
   Missing values: 0
   Duplicate patient+time rows: 0
   ```

4. Open a notebook from the `notebooks/` folder and run it from there, because the notebooks use paths relative to that folder.

## Technologies

- Python
- pandas
- Matplotlib
- PyArrow (Parquet storage)
- Jupyter Notebook
- Git and GitHub
- PostgreSQL (minimal SQL layer)

## Planned Work

- Extend the SQL layer with daily profiles and event studies.
- Develop machine learning models to explore glucose patterns and evaluate short-term glucose prediction.
- Evaluate model performance using appropriate validation methods and metrics.
- Document analytical findings and limitations.

## Responsible Data Handling

Raw data files are excluded from version control by default. Before publishing datasets or derived results, their license, privacy requirements, and potential for participant re-identification should be reviewed.

This project is for data analysis and educational purposes and is not intended to provide medical advice.
