-- Weekday versus weekend mean glucose.

SELECT
    CASE
        WHEN EXTRACT(ISODOW FROM time) >= 6 THEN 'weekend'
        ELSE 'weekday'
    END AS day_type,
    COUNT(*) AS readings,
    ROUND(AVG(glucose)::numeric, 1) AS mean_glucose
FROM measurements
GROUP BY day_type
ORDER BY day_type;
