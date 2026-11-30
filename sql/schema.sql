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
