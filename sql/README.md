# SQL layer (minimal)

This folder loads the prepared parquet table into PostgreSQL and reproduces the
core checks from notebooks 02-04. It is intentionally small: one table, one
loader, and five queries.

## Files

| File | Purpose |
|---|---|
| `schema.sql` | Creates the `measurements` table |
| `load.py` | Reads `data/processed/patients.parquet` and copies it into PostgreSQL |
| `queries/01_data_quality.sql` | Size, duplicates, glucose limits, zero shares |
| `queries/02_cohort_metrics.sql` | TIR, TBR, TAR, CV, and GMI per patient |
| `queries/03_pooled_metrics.sql` | Pooled metrics and median patient TIR |
| `queries/04_hourly_profile.sql` | Mean glucose by hour of day |
| `queries/05_weekday_weekend.sql` | Weekday versus weekend mean glucose |

## SQL patterns used

- `COUNT(*) FILTER (WHERE ...)` counts only the rows that match a condition.
- `ROUND(value::numeric, 2)` casts to `numeric` because PostgreSQL needs that
  type for the two-argument form of `round`.
- `PERCENTILE_CONT(0.5)` computes the median.
- `COPY ... FROM STDIN` is the fastest way to load many rows into a table.

## 1. Start PostgreSQL

Use an existing server, or start one with Docker:

```bash
docker run --name cgm-postgres -e POSTGRES_PASSWORD=postgres -e POSTGRES_DB=cgm -p 5432:5432 -d postgres:16
```

If you use a local PostgreSQL installation, create the database once:

```bash
createdb -U postgres cgm
```

## 2. Set the connection string

PowerShell:

```powershell
$env:DATABASE_URL = "postgresql://postgres:postgres@localhost:5432/cgm"
```

bash:

```bash
export DATABASE_URL="postgresql://postgres:postgres@localhost:5432/cgm"
```

The format is `postgresql://user:password@host:port/database`.

## 3. Load the data

From the project root:

```bash
python sql/load.py
```

Expected output:

```text
Reading ...\data\processed\patients.parquet ...
Loaded 309,392 rows into measurements.
```

The loader drops and recreates `measurements` on every run, so do not keep other
data in that table.

## 4. Run the queries

PowerShell:

```powershell
psql $env:DATABASE_URL -f sql/queries/02_cohort_metrics.sql
```

bash:

```bash
psql "$DATABASE_URL" -f sql/queries/02_cohort_metrics.sql
```

Run all five files the same way.

## Expected results

These should match the notebooks:

| Check | Expected |
|---|---|
| Rows | 309,392 |
| Patients | 25 |
| Duplicate patient+time pairs | 0 |
| Readings at 40 mg/dL | 1,175 (0.38%) |
| Pooled TIR | 71.72% |
| Median patient TIR | 58.68% |
| Pooled mean glucose | 141.43 mg/dL |
| Lowest pooled hour | 14:00, 130.8 mg/dL |
| Highest pooled hour | 19:00, 152.6 mg/dL |
| Weekday vs weekend | 141.1 vs 142.3 mg/dL |

If a number differs, first check that `patients.parquet` is the current version.

## Notes

- `time` is local time without a timezone, as in the source data.
- The primary key is `(patient_id, time)`, which also gives the index used by
  the per-patient queries.
- This is the minimal SQL stage. Daily profiles and the event studies from
  notebook 05 can be added later as separate query files.
