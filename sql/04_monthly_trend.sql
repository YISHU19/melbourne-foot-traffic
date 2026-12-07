-- 04 Monthly trend and seasonality, matched sensors only (180+ complete days in both windows).
-- Average people per sensor per complete day, so months of different length compare fairly.
-- The first and last months are partial (7 Dec 2024 start, 6 Dec 2026 end) and are labelled.

-- result: monthly_avg_daily
WITH per_period AS (
    SELECT location_id, period, count(*) AS complete_days
    FROM sensor_days_complete GROUP BY location_id, period
),
matched AS (
    SELECT location_id FROM per_period WHERE complete_days >= 180
    GROUP BY location_id HAVING count(*) = 2
)
SELECT d.year_month,
       count(DISTINCT sd.sensing_date) AS days_in_month,
       count(DISTINCT sd.location_id)  AS sensors,
       round(avg(sd.day_count))        AS avg_daily_count_per_sensor,
       round(100.0 * (avg(sd.day_count) / LAG(avg(sd.day_count), 12) OVER (ORDER BY d.year_month) - 1), 1) AS yoy_pct,
       CASE WHEN d.year_month IN ('2024-12', '2026-12') THEN 'partial month' ELSE '' END AS note
FROM sensor_days_complete sd
JOIN matched m ON m.location_id = sd.location_id
JOIN dim_date d ON d.date_key = sd.sensing_date
GROUP BY d.year_month
ORDER BY d.year_month;
