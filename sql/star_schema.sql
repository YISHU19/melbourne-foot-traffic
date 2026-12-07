-- Star schema for Power BI. One fact table and three dimensions, built from the clean views.
-- Grain of fact_counts: one row per sensor per day per hour.

CREATE TABLE dim_date AS
WITH days AS (
    SELECT unnest(generate_series(DATE '2024-12-07', DATE '2026-12-06', INTERVAL 1 DAY))::DATE AS date_key
)
SELECT date_key,
       year(date_key)                           AS year,
       month(date_key)                          AS month_number,
       strftime(date_key, '%b')                 AS month_name,
       strftime(date_key, '%Y-%m')              AS year_month,
       day(date_key)                            AS day_of_month,
       isodow(date_key)                         AS weekday_number,   -- 1 = Monday
       strftime(date_key, '%a')                 AS weekday_name,
       isodow(date_key) >= 6                    AS is_weekend,
       date_trunc('week', date_key)::DATE       AS week_start,
       CASE WHEN date_key >= DATE '2025-12-07' THEN 'last 12 months'
            ELSE 'previous 12 months' END       AS period
FROM days;

CREATE TABLE dim_hour AS
SELECT h AS hour_of_day,
       printf('%02d:00', h) AS hour_label,
       CASE WHEN h BETWEEN 6  AND 9  THEN 'Morning peak'
            WHEN h BETWEEN 10 AND 15 THEN 'Daytime'
            WHEN h BETWEEN 16 AND 19 THEN 'Evening peak'
            WHEN h BETWEEN 20 AND 23 THEN 'Night'
            ELSE 'Overnight' END AS daypart,
       CASE WHEN h BETWEEN 6 AND 9 THEN 1 WHEN h BETWEEN 10 AND 15 THEN 2
            WHEN h BETWEEN 16 AND 19 THEN 3 WHEN h BETWEEN 20 AND 23 THEN 4 ELSE 5 END AS daypart_order
FROM (SELECT unnest(range(0, 24)) AS h);

-- Only sensors that appear in the clean counts, so the model has no unused members.
CREATE TABLE dim_sensor AS
SELECT s.location_id AS sensor_key,
       s.sensor_name,
       s.sensor_description,
       s.installation_date,
       s.latitude,
       s.longitude,
       s.direction_1_label,
       s.direction_2_label
FROM sensors_clean s
WHERE s.location_id IN (SELECT DISTINCT location_id FROM counts_clean);

CREATE TABLE fact_counts AS
SELECT c.location_id AS sensor_key,
       c.sensing_date AS date_key,
       c.hour_of_day,
       c.direction_1,
       c.direction_2,
       c.pedestrian_count,
       d.hours_recorded = 24 AS is_complete_day
FROM counts_clean c
JOIN sensor_days d
  ON d.location_id = c.location_id AND d.sensing_date = c.sensing_date;
