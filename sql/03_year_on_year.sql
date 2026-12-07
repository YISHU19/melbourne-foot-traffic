-- 03 Is the city busier than a year ago?
-- Only sensors with at least 180 complete days in BOTH 12-month windows are compared, so a sensor that
-- was installed or switched off part way through cannot create a false rise or fall.

-- result: matched_sensors
WITH per_period AS (
    SELECT location_id, period, count(*) AS complete_days, avg(day_count) AS avg_daily_count
    FROM sensor_days_complete
    GROUP BY location_id, period
),
matched AS (
    SELECT location_id,
           max(avg_daily_count) FILTER (WHERE period = 'previous 12 months') AS prev_avg,
           max(avg_daily_count) FILTER (WHERE period = 'last 12 months')     AS last_avg
    FROM per_period
    WHERE complete_days >= 180
    GROUP BY location_id
    HAVING count(*) = 2
)
SELECT count(*)                                              AS matched_sensors,
       round(sum(prev_avg))                                  AS prev_total_avg_daily,
       round(sum(last_avg))                                  AS last_total_avg_daily,
       round(100.0 * (sum(last_avg) - sum(prev_avg)) / sum(prev_avg), 1) AS network_change_pct,
       count(*) FILTER (WHERE last_avg > prev_avg)           AS sensors_up,
       count(*) FILTER (WHERE last_avg < prev_avg)           AS sensors_down
FROM matched;

-- result: biggest_movers
WITH per_period AS (
    SELECT location_id, period, count(*) AS complete_days, avg(day_count) AS avg_daily_count
    FROM sensor_days_complete
    GROUP BY location_id, period
),
matched AS (
    SELECT location_id,
           max(avg_daily_count) FILTER (WHERE period = 'previous 12 months') AS prev_avg,
           max(avg_daily_count) FILTER (WHERE period = 'last 12 months')     AS last_avg
    FROM per_period
    WHERE complete_days >= 180
    GROUP BY location_id
    HAVING count(*) = 2
),
changes AS (
    SELECT s.sensor_description, round(prev_avg) AS prev_avg_daily, round(last_avg) AS last_avg_daily,
           round(100.0 * (last_avg - prev_avg) / prev_avg, 1) AS change_pct,
           round(last_avg - prev_avg) AS change_people_per_day
    FROM matched m JOIN sensors_clean s ON s.location_id = m.location_id
    WHERE prev_avg >= 500     -- ignore very quiet sensors where a small change is a big percentage
)
(SELECT 'rise' AS direction, * FROM changes ORDER BY change_pct DESC LIMIT 8)
UNION ALL
(SELECT 'fall' AS direction, * FROM changes ORDER BY change_pct ASC LIMIT 8);
