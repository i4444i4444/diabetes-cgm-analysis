"""Load data/processed/patients.parquet into PostgreSQL.

Run from the project root:

    python sql/load.py

Set DATABASE_URL first. Examples:

    PowerShell:
        $env:DATABASE_URL = "postgresql://postgres:postgres@localhost:5432/cgm"

    bash:
        export DATABASE_URL="postgresql://postgres:postgres@localhost:5432/cgm"

The script drops and recreates the `measurements` table, then copies all rows.
"""

import argparse
import io
import os
from pathlib import Path

import pandas as pd
import psycopg2

ROOT = Path(__file__).resolve().parent.parent
SCHEMA = Path(__file__).resolve().parent / "schema.sql"
DEFAULT_PARQUET = ROOT / "data" / "processed" / "patients.parquet"

COLUMNS = [
    "patient_id",
    "time",
    "glucose",
    "calories",
    "heart_rate",
    "steps",
    "basal_rate",
    "bolus_volume_delivered",
    "carb_input",
]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--database-url",
        default=os.environ.get("DATABASE_URL"),
        help="PostgreSQL connection string. Defaults to the DATABASE_URL variable.",
    )
    parser.add_argument(
        "--parquet",
        type=Path,
        default=DEFAULT_PARQUET,
        help="Input parquet file.",
    )
    args = parser.parse_args()

    if not args.database_url:
        raise SystemExit(
            "DATABASE_URL is not set. Pass --database-url or set the variable."
        )

    print(f"Reading {args.parquet} ...")
    data = pd.read_parquet(args.parquet)[COLUMNS]

    schema_sql = SCHEMA.read_text(encoding="utf-8")

    with psycopg2.connect(args.database_url) as connection:
        with connection.cursor() as cursor:
            # schema.sql contains simple statements separated by semicolons.
            for statement in schema_sql.split(";"):
                if statement.strip():
                    cursor.execute(statement)

            buffer = io.StringIO()
            data.to_csv(
                buffer,
                index=False,
                header=False,
                na_rep="",
                lineterminator="\n",
            )
            buffer.seek(0)

            cursor.copy_expert(
                """
                COPY measurements (
                    patient_id, time, glucose, calories, heart_rate, steps,
                    basal_rate, bolus_volume_delivered, carb_input
                )
                FROM STDIN WITH (FORMAT csv)
                """,
                buffer,
            )

    print(f"Loaded {len(data):,} rows into measurements.")


if __name__ == "__main__":
    main()
