-- 02 When do people walk? Hour of day and day of week, last 12 months, all recorded sensor-hours.

-- result: hour_by_daytype
-- Average people per sensor-hour, weekday against weekend
SELECT c.hour_of_day,
       h.daypart,
       round(avg(c.pedestrian_count) FILTER (WHERE NOT d.is_weekend)) AS avg_weekday,
       round(avg(c.pedestrian_count) FILTER (WHERE d.is_weekend))     AS avg_weekend
FROM counts_clean c
JOIN dim_date d ON d.date_key = c.sensing_date
JOIN dim_hour h ON h.hour_of_day = c.hour_of_day
WHERE c.period = 'last 12 months'
GROUP BY c.hour_of_day, h.daypart
ORDER BY c.hour_of_day;

-- result: weekday_totals
-- Average people per complete sensor-day by day of week
SELECT d.weekday_number,
       d.weekday_name,
       round(avg(sd.day_count)) AS avg_daily_count,
       round(100.0 * avg(sd.day_count) / avg(avg(sd.day_count)) OVER (), 1) AS index_vs_average
FROM sensor_days_complete sd
JOIN dim_date d ON d.date_key = sd.sensing_date
WHERE sd.period = 'last 12 months'
GROUP BY d.weekday_number, d.weekday_name
ORDER BY d.weekday_number;

-- result: peak_hour_by_sensor_top10
-- For the 10 busiest sensors, the hour with the highest average count on weekdays
WITH sensor_hour AS (
    SELECT c.location_id, c.hour_of_day, avg(c.pedestrian_count) AS avg_count
    FROM counts_clean c
    JOIN dim_date d ON d.date_key = c.sensing_date
    WHERE c.period = 'last 12 months' AND NOT d.is_weekend
    GROUP BY c.location_id, c.hour_of_day
),
ranked AS (
    SELECT location_id, hour_of_day, avg_count,
           ROW_NUMBER() OVER (PARTITION BY location_id ORDER BY avg_count DESC) AS rn,
           SUM(avg_count) OVER (PARTITION BY location_id) AS sensor_total
    FROM sensor_hour
),
busiest AS (
    SELECT location_id FROM sensor_days_complete
    WHERE period = 'last 12 months'
    GROUP BY location_id HAVING count(*) >= 100
    ORDER BY avg(day_count) DESC LIMIT 10
)
SELECT s.sensor_description, r.hour_of_day AS peak_hour, round(r.avg_count) AS avg_count_at_peak,
       round(100.0 * r.avg_count / r.sensor_total, 1) AS peak_hour_share_of_day_pct
FROM ranked r
JOIN busiest b ON b.location_id = r.location_id
JOIN sensors_clean s ON s.location_id = r.location_id
WHERE r.rn = 1
ORDER BY avg_count_at_peak DESC;
