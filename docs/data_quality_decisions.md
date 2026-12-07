# Data quality: what I found and what I did

Checks are in `sql/00_data_quality.sql`; results are in `outputs/00_data_quality__*.csv`. Cleaning is done in
SQL views (`sql/setup_views.sql`), so the raw tables are never changed.

| Finding | Evidence | Decision |
|---|---|---|
| `id` is not a key: 68,326 ids repeat, though every (sensor, date, hour) is unique | `row_counts_and_keys` | Key on `location_id, sensing_date, hourday`. Never use `id`. |
| Sensors 28 and 78 have no sensor name and no row in the sensor table (18,181 rows) | `nulls`, `orphan_sensors` | Drop them from the clean counts. They have no location to show, and both stopped reporting (Nov 2025 and Feb 2026), which would distort year-on-year totals. |
| 34 indoor sensors are listed but have no counts | `orphan_sensors`, `sensor_status` | Ignore. Analysis covers the 100 outdoor sensors that report. |
| Coverage varies a lot: sensors were installed through the two years, so some cover under 60% of days | `sensor_coverage` | Compare years only with sensors that have data in both windows (done in the analysis queries), never network totals. |
| Many sensor-days are partial: only 48,481 of 70,985 have all 24 hours | `partial_days` | Daily totals use complete sensor-days only. Hourly profiles use every recorded hour. |
| Three sensor names are shared by two locations each | `row_counts_and_keys` | Use `location_id` as the sensor key, never the name. |
| No negative counts, no hours outside 0-23, total always equals the two directions | `value_ranges` | Nothing to fix. 143 zero-count rows are kept as real quiet hours. |
| First and last months are partial (data starts 7 Dec 2024 and ends 6 Dec 2026) | `coverage_by_month` | Compare two 12-month windows of 7 Dec to 6 Dec (`period` column). |

## What I do not know

- Why an hour is missing. It could be a sensor fault or an hour with no recorded data. I treat missing hours as
  "not recorded", not as zero.
- Whether the portal corrects past counts. Numbers may differ if the data is downloaded again later.
