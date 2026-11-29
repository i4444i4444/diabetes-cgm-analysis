-- Size, time coverage, duplicates, glucose limits, and zero shares.

SELECT
    COUNT(*) AS rows,
    COUNT(DISTINCT patient_id) AS patients,
    MIN(time) AS first_time,
    MAX(time) AS last_time
FROM measurements;

SELECT COUNT(*) AS duplicate_pairs
FROM (
    SELECT patient_id, time
    FROM measurements
    GROUP BY patient_id, time
    HAVING COUNT(*) > 1
) AS duplicates;

SELECT
    MIN(glucose) AS min_glucose,
    MAX(glucose) AS max_glucose,
    COUNT(*) FILTER (WHERE glucose = 40) AS readings_at_40,
    ROUND(100.0 * COUNT(*) FILTER (WHERE glucose = 40) / COUNT(*), 2) AS pct_at_40,
    COUNT(*) FILTER (WHERE glucose > 400) AS readings_above_400
FROM measurements;

SELECT 'glucose' AS column_name,
       ROUND(100.0 * COUNT(*) FILTER (WHERE glucose = 0) / COUNT(*), 2) AS zero_pct
FROM measurements
UNION ALL
SELECT 'calories',
       ROUND(100.0 * COUNT(*) FILTER (WHERE calories = 0) / COUNT(*), 2)
FROM measurements
UNION ALL
SELECT 'heart_rate',
       ROUND(100.0 * COUNT(*) FILTER (WHERE heart_rate = 0) / COUNT(*), 2)
FROM measurements
UNION ALL
SELECT 'steps',
       ROUND(100.0 * COUNT(*) FILTER (WHERE steps = 0) / COUNT(*), 2)
FROM measurements
UNION ALL
SELECT 'basal_rate',
       ROUND(100.0 * COUNT(*) FILTER (WHERE basal_rate = 0) / COUNT(*), 2)
FROM measurements
UNION ALL
SELECT 'bolus_volume_delivered',
       ROUND(100.0 * COUNT(*) FILTER (WHERE bolus_volume_delivered = 0) / COUNT(*), 2)
FROM measurements
UNION ALL
SELECT 'carb_input',
       ROUND(100.0 * COUNT(*) FILTER (WHERE carb_input = 0) / COUNT(*), 2)
FROM measurements
ORDER BY column_name;
