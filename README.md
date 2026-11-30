# Diabetes CGM Analysis

## Overview

This project explores continuous glucose monitoring (CGM) data and related physiological and behavioral measurements using Python. The goal is to validate the dataset, investigate glucose patterns, and load the prepared data into PostgreSQL.

The project is currently focused on data validation, exploratory data analysis (EDA), and a small SQL layer.

## Objectives

- Validate the raw CSV files and the combined dataset.
- Check data quality: missing values, duplicates, timestamps, and sensor limits.
- Describe glucose control across the cohort: time in range and variability.
- Analyze daily profiles, weekdays versus weekends, and post-meal rises.
- Investigate which recorded signals move with glucose.
- Load the data into PostgreSQL and query it with SQL.

## Dataset

The dataset consists of 25 CSV files containing time-series measurements.

Available variables include:

| Variable | Description |
|---|---|
| `time` | Timestamp of the observation |
| `glucose` | Glucose measurement |
| `calories` | Calories burned in the interval |
| `heart_rate` | Heart rate |
| `steps` | Step count in the interval |
| `basal_rate` | Basal insulin delivered in the interval |
| `bolus_volume_delivered` | Delivered bolus insulin |
| `carb_input` | Recorded carbohydrate intake |

The exact units and semantics of individual variables should be confirmed using the dataset documentation. See `data_dictionary.md` for the units used in this project.

## Project structure

```
data/
  raw/          original CSV files (not committed)
  processed/    patients.parquet and small result tables
notebooks/      steps 01-05, run in order
reports/        written summaries for steps 02-05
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

Run the notebooks from the `notebooks/` folder, in order. Each notebook reads `data/processed/patients.parquet`. Some notebooks also write result tables to `data/processed/`; the written summaries are in `reports/`.

| Step | Notebook | Question | Report |
|---|---|---|---|
| 1 | `01_data_exploration.ipynb` | What does the table look like, and what does one patient look like? | - |
| 2 | `02_data_quality.ipynb` | Can the data be used? Units, zeros, clipping, and missing treatment data. | `reports/data_quality.md` |
| 3 | `03_cohort_overview.ipynb` | How much time is in range, and how different are the patients? | `reports/cohort_overview.md` |
| 4 | `04_daily_profiles.ipynb` | When during the day does glucose change? | `reports/daily_profiles.md` |
| 5 | `05_glucose_drivers.ipynb` | Which recorded signals move with glucose? | `reports/glucose_drivers.md` |

## Key results

- **Step 1:** 309,392 rows and 25 patients on a complete 5-minute grid.
- **Step 2:** no duplicates or missing values; 1,175 readings (0.38%) sit at the 40 mg/dL sensor floor; `carb_input` mixes servings and grams.
- **Step 3:** pooled TIR is 71.72%, median patient TIR is 58.68%, and 8 of 25 patients reach the 70% target.
- **Step 4:** the pooled day peaks at 152.6 mg/dL at 19:00 and dips to 130.8 mg/dL at 14:00; weekday and weekend means differ by 1.2 mg/dL.
- **Step 5:** a meal raises glucose by about 14 mg/dL at 60 minutes; isolated corrections are followed by a 44 mg/dL fall over three hours; activity bouts are followed by -5.3 mg/dL versus -1.3 mg/dL in quiet windows.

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

   The main checks are:

   ```
   Rows: 309392
   Patients: 25
   Missing values: 0
   Duplicate patient+time rows: 0
   ```

4. Open a notebook from the `notebooks/` folder and run it from there, because the notebooks use paths relative to that folder.

5. From the project root, optional checks on the raw files and the prepared table:

   ```bash
   python scripts/validate_data.py
   python scripts/audit_quality.py
   ```

6. Optional SQL layer: follow `sql/README.md` to load the table and run the queries.

## Technologies

- Python
- pandas
- NumPy
- Matplotlib
- PyArrow (Parquet storage)
- Jupyter Notebook
- Git and GitHub
- PostgreSQL (minimal SQL layer)
- psycopg2 (PostgreSQL driver)

## Planned Work

- Extend the SQL layer with daily profiles and event studies.
- Develop machine learning models to explore glucose patterns and evaluate short-term glucose prediction.
- Evaluate model performance using appropriate validation methods and metrics.

## Responsible Data Handling

Raw data files are excluded from version control by default. Before publishing datasets or derived results, their license, privacy requirements, and potential for participant re-identification should be reviewed.

This project is for data analysis and educational purposes and is not intended to provide medical advice.
