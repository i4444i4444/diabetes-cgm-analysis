"""Print a quality summary of the prepared dataset.

Run this script from the project root:

    python scripts/audit_quality.py

It reads data/processed/patients.parquet and writes two tables:
data/processed/column_quality.csv and data/processed/patient_quality.csv.
"""

from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parent.parent
PROCESSED = ROOT / "data" / "processed"

SIGNALS = [
    "glucose",
    "calories",
    "heart_rate",
    "steps",
    "basal_rate",
    "bolus_volume_delivered",
    "carb_input",
]


def load():
    return pd.read_parquet(PROCESSED / "patients.parquet")


def glucose_quality(data):
    """Count readings at the sensor limits and outside the clinical ranges."""
    g = data["glucose"]
    return {
        "readings": len(g),
        "min": g.min(),
        "max": g.max(),
        "pct_at_40": round((g == 40).mean() * 100, 2),
        "pct_below_54": round((g < 54).mean() * 100, 2),
        "pct_below_70": round((g < 70).mean() * 100, 2),
        "pct_above_180": round((g > 180).mean() * 100, 2),
        "pct_above_250": round((g > 250).mean() * 100, 2),
        "pct_above_400": round((g > 400).mean() * 100, 2),
        "pct_repeated_previous": round((g.diff() == 0).mean() * 100, 2),
    }


def column_quality(data):
    """Describe each signal: zero share, number of events, and range."""
    rows = []
    for column in SIGNALS:
        values = data[column]
        nonzero = values[values > 0]
        rows.append({
            "column": column,
            "pct_zero": round((values == 0).mean() * 100, 2),
            "nonzero_count": len(nonzero),
            "nonzero_median": round(nonzero.median(), 3) if len(nonzero) else None,
            "min": values.min(),
            "max": values.max(),
        })
    return pd.DataFrame(rows)


def patient_quality(data):
    """Describe each patient: record length, coverage, and treatment events."""
    rows = []
    for patient_id, group in data.groupby("patient_id"):
        days = (group["time"].max() - group["time"].min()).total_seconds() / 86400
        rows.append({
            "patient_id": patient_id,
            "days": round(days, 1),
            "readings": len(group),
            "expected_readings": int(round(days * 288)),
            "coverage_pct": round(len(group) / (days * 288) * 100, 1),
            "pct_glucose_at_40": round((group["glucose"] == 40).mean() * 100, 2),
            "basal_events": int((group["basal_rate"] > 0).sum()),
            "bolus_events": int((group["bolus_volume_delivered"] > 0).sum()),
            "carb_events": int((group["carb_input"] > 0).sum()),
        })
    return pd.DataFrame(rows).set_index("patient_id")


def main():
    data = load()

    glucose = pd.Series(glucose_quality(data))
    columns = column_quality(data)
    patients = patient_quality(data)

    print("Glucose quality")
    print(glucose.to_string())

    print("\nColumn quality")
    print(columns.to_string(index=False))

    print("\nPatient quality")
    print(patients.to_string())

    columns.to_csv(PROCESSED / "column_quality.csv", index=False, lineterminator="\n")
    patients.to_csv(PROCESSED / "patient_quality.csv", lineterminator="\n")


if __name__ == "__main__":
    main()
