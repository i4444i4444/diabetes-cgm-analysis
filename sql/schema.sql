-- Minimal schema for the CGM analysis.
-- The loader drops and recreates this table on every run.

DROP TABLE IF EXISTS measurements;

CREATE TABLE measurements (
    patient_id TEXT NOT NULL,
    time TIMESTAMP NOT NULL,
    glucose DOUBLE PRECISION,
    calories DOUBLE PRECISION,
    heart_rate DOUBLE PRECISION,
    steps DOUBLE PRECISION,
    basal_rate DOUBLE PRECISION,
    bolus_volume_delivered DOUBLE PRECISION,
    carb_input DOUBLE PRECISION,
    PRIMARY KEY (patient_id, time)
);

COMMENT ON TABLE measurements IS
    '5-minute CGM, insulin, meal, and activity data, one row per patient and timestamp.';
