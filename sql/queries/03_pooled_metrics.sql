-- Pooled metrics: every 5-minute row has the same weight.

SELECT
    COUNT(*) AS readings,
    COUNT(DISTINCT patient_id) AS patients,
    ROUND(AVG(glucose)::numeric, 2) AS mean_glucose,
    ROUND(STDDEV_SAMP(glucose)::numeric, 2) AS sd_glucose,
    ROUND((STDDEV_SAMP(glucose) / AVG(glucose) * 100)::numeric, 2) AS cv_pct,
    ROUND((100.0 * COUNT(*) FILTER (WHERE glucose < 54) / COUNT(*))::numeric, 2) AS tbr2_pct,
    ROUND((100.0 * COUNT(*) FILTER (WHERE glucose < 70) / COUNT(*))::numeric, 2) AS tbr_pct,
    ROUND((100.0 * COUNT(*) FILTER (WHERE glucose BETWEEN 70 AND 180) / COUNT(*))::numeric, 2) AS tir_pct,
    ROUND((100.0 * COUNT(*) FILTER (WHERE glucose > 180) / COUNT(*))::numeric, 2) AS tar_pct,
    ROUND((100.0 * COUNT(*) FILTER (WHERE glucose > 250) / COUNT(*))::numeric, 2) AS tar2_pct,
    ROUND((3.31 + 0.02392 * AVG(glucose))::numeric, 2) AS gmi_pct
FROM measurements;

-- Median patient TIR: every patient has the same weight.

SELECT
    ROUND(
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY tir_pct)::numeric,
        2
    ) AS median_patient_tir
FROM (
    SELECT
        patient_id,
        100.0 * COUNT(*) FILTER (WHERE glucose BETWEEN 70 AND 180) / COUNT(*) AS tir_pct
    FROM measurements
    GROUP BY patient_id
) AS per_patient;
