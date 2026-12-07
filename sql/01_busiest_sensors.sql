-- 01 Where do most people walk? Busiest sensors over the last 12 months.
-- Average people per complete day (all 24 hours recorded), so a sensor with a few long outages is not penalised.
-- Needs at least 100 complete days so a newly installed sensor does not rank on a handful of days.

-- result: top15_last_12_months
WITH last_year AS (
    SELECT location_id, count(*) AS complete_days, avg(day_count) AS avg_daily_count, sum(day_count) AS total_count
    FROM sensor_days_complete
    WHERE period = 'last 12 months'
    GROUP BY location_id
    HAVING count(*) >= 100
)
SELECT RANK() OVER (ORDER BY avg_daily_count DESC) AS busy_rank,
       s.sensor_description,
       s.sensor_name,
       l.complete_days,
       round(l.avg_daily_count)                                     AS avg_daily_count,
       round(100.0 * l.avg_daily_count / sum(l.avg_daily_count) OVER (), 1) AS pct_of_all_sensor_averages
FROM last_year l
JOIN sensors_clean s ON s.location_id = l.location_id
ORDER BY busy_rank
LIMIT 15;
