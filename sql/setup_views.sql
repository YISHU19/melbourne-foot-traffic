-- Cleaning layer. Raw tables stay untouched; the analysis queries read these views.
-- Every choice comes from sql/00_data_quality.sql and is explained in docs/data_quality_decisions.md.

-- Decision: key a reading by (location_id, sensing_date, hourday). The id column repeats
-- (68,326 ids appear more than once), so it is never used as a key.
-- Decision: sensors 28 and 78 have no row in the sensor table and no sensor name, so they have no
-- location to map or name to show. They are dropped from the clean counts (18,181 rows).
CREATE VIEW counts_clean AS
SELECT c.location_id,
       c.sensing_date,
       c.hourday AS hour_of_day,
       c.direction_1,
       c.direction_2,
       c.pedestriancount AS pedestrian_count,
       CASE WHEN c.sensing_date >= DATE '2025-12-07' THEN 'last 12 months'
            ELSE 'previous 12 months' END AS period
FROM pedestrian_counts_raw c
JOIN sensor_locations_raw s ON c.location_id = s.location_id;

CREATE VIEW sensors_clean AS
SELECT location_id,
       sensor_name,
       sensor_description,
       installation_date,
       location_type,
       direction_1 AS direction_1_label,
       direction_2 AS direction_2_label,
       latitude,
       longitude
FROM sensor_locations_raw;

-- Decision: a day total is only meaningful when the sensor recorded all 24 hours.
-- Only 48,481 of 70,985 sensor-days are complete; the rest are partial (sensor down).
CREATE VIEW sensor_days AS
SELECT location_id,
       sensing_date,
       period,
       count(DISTINCT hour_of_day) AS hours_recorded,
       sum(pedestrian_count) AS day_count
FROM counts_clean
GROUP BY location_id, sensing_date, period;

CREATE VIEW sensor_days_complete AS
SELECT * FROM sensor_days WHERE hours_recorded = 24;
