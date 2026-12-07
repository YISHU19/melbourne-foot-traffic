-- 00 Data quality checks on the raw tables.
-- Each block is one statement and returns a small table. Nothing here changes data.
-- Cleaning decisions are in sql/setup_views.sql and explained in the README.

-- result: row_counts_and_keys
-- 1. Row counts and key uniqueness. id is meant to be unique per sensor, day and hour.
SELECT 'pedestrian_counts_raw' AS tbl, count(*) AS n_rows, count(DISTINCT id) AS distinct_id,
       count(DISTINCT (location_id, sensing_date, hourday)) AS distinct_sensor_day_hour
FROM pedestrian_counts_raw
UNION ALL
SELECT 'sensor_locations_raw', count(*), count(DISTINCT location_id), count(DISTINCT sensor_name)
FROM sensor_locations_raw;

-- result: nulls
-- 2. Nulls in the columns the analysis uses
SELECT 'counts.pedestriancount' AS col, count(*) FILTER (WHERE pedestriancount IS NULL) AS n_null, count(*) AS n_rows FROM pedestrian_counts_raw
UNION ALL SELECT 'counts.direction_1', count(*) FILTER (WHERE direction_1 IS NULL), count(*) FROM pedestrian_counts_raw
UNION ALL SELECT 'counts.direction_2', count(*) FILTER (WHERE direction_2 IS NULL), count(*) FROM pedestrian_counts_raw
UNION ALL SELECT 'counts.sensor_name', count(*) FILTER (WHERE sensor_name IS NULL), count(*) FROM pedestrian_counts_raw
UNION ALL SELECT 'sensors.latitude', count(*) FILTER (WHERE latitude IS NULL), count(*) FROM sensor_locations_raw
UNION ALL SELECT 'sensors.installation_date', count(*) FILTER (WHERE installation_date IS NULL), count(*) FROM sensor_locations_raw
UNION ALL SELECT 'sensors.sensor_description', count(*) FILTER (WHERE sensor_description IS NULL), count(*) FROM sensor_locations_raw;

-- result: value_ranges
-- 3. Odd values: hour outside 0-23, negative counts, total not equal to the two directions
SELECT count(*) FILTER (WHERE hourday NOT BETWEEN 0 AND 23) AS bad_hour,
       count(*) FILTER (WHERE pedestriancount < 0 OR direction_1 < 0 OR direction_2 < 0) AS negative_counts,
       count(*) FILTER (WHERE pedestriancount <> direction_1 + direction_2) AS total_not_sum_of_directions,
       count(*) FILTER (WHERE pedestriancount = 0) AS zero_count_rows,
       max(pedestriancount) AS max_hourly_count,
       quantile_cont(pedestriancount, 0.99) AS p99_hourly_count
FROM pedestrian_counts_raw;

-- result: orphan_sensors
-- 4. Sensors in the counts that are missing from the sensor table, and the reverse
SELECT 'in counts, not in sensor table' AS check_name, count(DISTINCT c.location_id) AS n_sensors
FROM pedestrian_counts_raw c
LEFT JOIN sensor_locations_raw s ON c.location_id = s.location_id
WHERE s.location_id IS NULL
UNION ALL
SELECT 'in sensor table, never counted', count(*)
FROM sensor_locations_raw s
LEFT JOIN (SELECT DISTINCT location_id FROM pedestrian_counts_raw) c ON c.location_id = s.location_id
WHERE c.location_id IS NULL;

-- result: sensor_status
-- 5. Sensor status and type (A is active in this portal's coding)
SELECT status, location_type, count(*) AS n_sensors
FROM sensor_locations_raw
GROUP BY status, location_type
ORDER BY n_sensors DESC;

-- result: coverage_by_month
-- 6. Sensor-hours recorded per month. Each active sensor should give about 24 x days rows.
SELECT strftime(sensing_date, '%Y-%m') AS month,
       count(*) AS n_rows,
       count(DISTINCT location_id) AS sensors_reporting,
       count(DISTINCT sensing_date) AS days_present,
       sum(pedestriancount) AS total_count
FROM pedestrian_counts_raw
GROUP BY month
ORDER BY month;

-- result: sensor_coverage
-- 7. Per sensor: first and last day seen, days with data, and share of the 730 possible days
SELECT location_id,
       any_value(sensor_name) AS sensor_name,
       min(sensing_date) AS first_day,
       max(sensing_date) AS last_day,
       count(DISTINCT sensing_date) AS days_with_data,
       round(100.0 * count(DISTINCT sensing_date) / 730, 1) AS pct_of_possible_days
FROM pedestrian_counts_raw
GROUP BY location_id
ORDER BY pct_of_possible_days;

-- result: partial_days
-- 8. Sensor-days with fewer than 24 hours recorded (a sensor was down part of the day)
SELECT hours_recorded, count(*) AS n_sensor_days
FROM (
    SELECT location_id, sensing_date, count(DISTINCT hourday) AS hours_recorded
    FROM pedestrian_counts_raw
    GROUP BY location_id, sensing_date
)
GROUP BY hours_recorded
ORDER BY hours_recorded;
