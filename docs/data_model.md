# Data model

Star schema built by `sql/star_schema.sql` and exported to `data/export/*.csv` by `python src/build_star.py`.

```
dim_date (730 rows)         dim_hour (24 rows)          dim_sensor (100 rows)
  date_key  PK                hour_of_day PK              sensor_key PK
  year, month_number,         hour_label, daypart,         sensor_name, sensor_description,
  month_name, year_month,     daypart_order                installation_date, latitude, longitude,
  weekday_number,                                          direction_1_label, direction_2_label
  weekday_name, is_weekend,
  week_start, period
        \                          |                          /
         \                         |                         /
                  fact_counts (1,615,288 rows)
                    sensor_key FK, date_key FK, hour_of_day FK
                    direction_1, direction_2, pedestrian_count, is_complete_day
```

Grain of `fact_counts`: one row per sensor per day per hour.

## Relationships (all many-to-one, single direction, dimension filters fact)

| From (many) | To (one) |
|---|---|
| fact_counts[date_key] | dim_date[date_key] |
| fact_counts[sensor_key] | dim_sensor[sensor_key] |
| fact_counts[hour_of_day] | dim_hour[hour_of_day] |

## Settings to apply in Power BI

- Mark `dim_date` as the date table on `date_key`. Set `date_key` type to Date.
- Sort `month_name` by `month_number`, `weekday_name` by `weekday_number`, `hour_label` by `hour_of_day`,
  `daypart` by `daypart_order`.
- Set latitude and longitude data categories (Latitude, Longitude) on `dim_sensor`.
- Hide the key columns and `pedestrian_count` in the report view so people use the measures.
- Keep the measures in one table called `_Measures` (see `powerbi/measures.dax`).

## Why a star schema and not the raw table

- Filters on one dimension (a sensor, a weekday, a period) reach every measure without writing joins.
- `is_complete_day` stays on the fact table so every average can say which days it uses.
- Dimensions hold the labels and sort orders, so the fact table stays narrow (7 columns, about 52 MB as CSV).

## Check values (from the SQL, to confirm the DAX gives the same answers)

| Measure | Filter | Expected |
|---|---|---|
| Total Pedestrians | none | 639,112,828 |
| Sensors Reporting | none | 100 |
| Hourly Readings | none | 1,615,288 |
| Complete Day Share | none | 68.3% (48,481 of 70,985 sensor-days) |
| Avg Daily Count per Sensor | none | 11,813 |
| Avg Daily Last 12M / Previous 12M | none | 11,860 / 11,766 (Naive Change about +0.8%) |
| Matched Sensors | none | 61 |
| Matched Change % | none | +1.2% (735,955 to 744,580 summed daily averages) |
| Avg Daily Count per Sensor | sensor Town Hall (West), last 12 months | 37,531 (359 complete days) |
| Weekday Index | Sunday | 85.2 |
| Peak Hour | sensor Flinders La-Swanston St (West), weekdays | 17 |

I have not run the DAX myself (no Power BI Desktop in this build environment), so these numbers are the test: if a
measure does not return its expected value, the DAX needs fixing, not the number.
