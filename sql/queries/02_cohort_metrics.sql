-- Per-patient glucose metrics, sorted from the worst TIR to the best.

SELECT
    patient_id,
    COUNT(*) AS readings,
    ROUND(AVG(glucose)::numeric, 2) AS mean_glucose,
    ROUND(STDDEV_SAMP(glucose)::numeric, 2) AS sd_glucose,
    ROUND((STDDEV_SAMP(glucose) / AVG(glucose) * 100)::numeric, 2) AS cv_pct,
    ROUND((100.0 * COUNT(*) FILTER (WHERE glucose < 54) / COUNT(*))::numeric, 2) AS tbr2_pct,
    ROUND((100.0 * COUNT(*) FILTER (WHERE glucose < 70) / COUNT(*))::numeric, 2) AS tbr_pct,
    ROUND((100.0 * COUNT(*) FILTER (WHERE glucose BETWEEN 70 AND 180) / COUNT(*))::numeric, 2) AS tir_pct,
    ROUND((100.0 * COUNT(*) FILTER (WHERE glucose > 180) / COUNT(*))::numeric, 2) AS tar_pct,
    ROUND((100.0 * COUNT(*) FILTER (WHERE glucose > 250) / COUNT(*))::numeric, 2) AS tar2_pct,
    ROUND((3.31 + 0.02392 * AVG(glucose))::numeric, 2) AS gmi_pct
FROM measurements
GROUP BY patient_id
ORDER BY tir_pct;
