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
- Prepare the dataset for PostgreSQL integration.
- Investigate relationships between glucose, insulin delivery, carbohydrate intake, and physical activity.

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

## Exploratory Data Analysis

The notebook `01_data_exploration.ipynb` currently includes:

- Glucose measurements over time for one participant
- Glucose distribution histograms with different bin counts
- Descriptive statistics: mean, median, standard deviation, minimum, and maximum
- Percentages of measurements within selected glucose ranges
- Loading the unified dataset and verifying its size and patient count

Further analysis extends these results to all participants.

## Cohort Analysis

`notebooks/03_cohort_overview.ipynb` describes all 25 patients:

- Definitions of TBR2, TBR, TIR, TAR, TAR2, CV, and GMI
- A per-patient table written to `data/processed/cohort_metrics.csv`
- Pooled and patient-level metrics, reported separately because HUPA0027 supplies 53.43% of all rows
- A stacked time-in-ranges chart, mean glucose with standard deviation, coefficient of variation, and record length versus TIR
- Clinical flags and limitations

Key results: pooled TIR is 71.72%, median patient TIR is 58.68%, 8 of 25 patients reach the 70% target, and 13 of 25 spend more than 5% of time below 70 mg/dL. The full report is `reports/cohort_overview.md`; figures with Russian labels are in `reports/figures/`.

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
- PostgreSQL (planned)

## Planned Work

- Analyze daily glucose profiles and hour-of-day patterns.
- Investigate relationships between glucose, insulin delivery, carbohydrate intake, and physical activity.
- Design a PostgreSQL database and implement data loading.
- Develop machine learning models to explore glucose patterns and evaluate short-term glucose prediction.
- Evaluate model performance using appropriate validation methods and metrics.
- Document analytical findings and limitations.

## Responsible Data Handling

Raw data files are excluded from version control by default. Before publishing datasets or derived results, their license, privacy requirements, and potential for participant re-identification should be reviewed.

This project is for data analysis and educational purposes and is not intended to provide medical advice.
