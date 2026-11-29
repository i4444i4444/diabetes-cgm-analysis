-- Pooled mean glucose by hour of day.

SELECT
    EXTRACT(HOUR FROM time)::int AS hour,
    COUNT(*) AS readings,
    ROUND(AVG(glucose)::numeric, 1) AS mean_glucose,
    ROUND(STDDEV_SAMP(glucose)::numeric, 1) AS sd_glucose
FROM measurements
GROUP BY hour
ORDER BY hour;
