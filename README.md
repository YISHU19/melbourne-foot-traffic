# Melbourne foot traffic: where and when people walk in the CBD

A Power BI project backed by SQL (DuckDB). It uses the City of Melbourne's pedestrian sensors to answer two
questions: **which places and times are busiest**, and **is the city busier than a year ago**.

## The data

- Source: City of Melbourne open data, "Pedestrian Counting System (counts per hour)" and "Pedestrian Counting
  System - Sensor Locations" [1]. Free to download, no login.
- 1,633,469 hourly readings from 7 Dec 2024 to 6 Dec 2026, and 134 sensor locations. The portal serves a rolling
  two years, so this project compares the last 12 months (from 7 Dec 2025) with the 12 months before.
- Raw data is not in git. `python src/download_data.py` fetches it, and the portal may revise past counts, so a
  later download can differ slightly.
- Check the portal's licence terms before reusing the data; I have not verified them here.

## What is in the repo

```
data/raw/                downloaded CSVs (not in git)
data/export/             CSVs for Power BI built by src/build_star.py (not in git)
sql/
  00_data_quality.sql    keys, nulls, orphans, coverage, odd values
  setup_views.sql        cleaning views used by everything else
  star_schema.sql        fact_counts + dim_date, dim_hour, dim_sensor
  01_busiest_sensors.sql 02_time_patterns.sql 03_year_on_year.sql 04_monthly_trend.sql
src/                     download_data.py, setup_db.py, build_star.py, run_sql.py, run_queries.py
powerbi/measures.dax     the DAX measures
notebooks/               01_exploration.ipynb (includes two dead ends)
outputs/                 one CSV per query result
docs/                    data_quality_decisions.md, data_model.md
POWERBI_BUILD_GUIDE.md   how to build the three report pages
INSIGHTS.md              findings written from the report
LEARNING.md              plain-English notes and interview questions
run_all.py               rebuilds everything from the raw download
```

## Method

1. **Load and check.** Row counts are checked against the portal's own count.
2. **Data quality.** Eight checks in `sql/00_data_quality.sql`. Each problem and the decision it led to is in
   [docs/data_quality_decisions.md](docs/data_quality_decisions.md). The main ones: the `id` column is not unique,
   two sensors have no location, and only 68% of sensor-days have all 24 hours.
3. **Star schema.** One fact table (sensor, date, hour) and three dimensions, with integrity checks
   ([docs/data_model.md](docs/data_model.md)).
4. **Analysis in SQL.** Averages use complete sensor-days. Year-on-year change uses only sensors with 180 or more
   complete days in both years ("matched sensors").
5. **Power BI.** DAX measures in [powerbi/measures.dax](powerbi/measures.dax) mirror the SQL, and expected values are
   listed so each measure can be checked. The build steps are in [POWERBI_BUILD_GUIDE.md](POWERBI_BUILD_GUIDE.md).

## Key findings

These come from `outputs/`. They describe the sensors, not the whole city.

- **Busiest places.** Town Hall (West) averages 37,531 people on a complete day, then Flinders La-Swanston St (West)
  at 36,396 and QV2 Apartments, 300 Swanston Street at 30,383 (`outputs/01_busiest_sensors__top15_last_12_months.csv`).
- **Weekdays have two peaks, weekends one long afternoon.** Most of the ten busiest sensors peak at 5pm on
  weekdays; weekday counts also rise at 8am. Friday is the busiest day and Sunday the quietest at 85% of the
  average (`outputs/02_time_patterns__*.csv`).
- **The city is roughly flat year on year.** On the 61 matched sensors the summed daily average rose 1.2%, with 28
  sensors up and 33 down. A naive total shows +3.8%, but part of that is more sensor-hours being recorded
  (`outputs/03_year_on_year__matched_sensors.csv`, notebook dead end 1).
- **Movers.** Building 80 RMIT rose 27.6% and Grattan St-Swanston St (West) fell 21.6%
  (`outputs/03_year_on_year__biggest_movers.csv`). I have not investigated why.

## Limitations

- Sensors sit where people already walk, so results describe monitored spots, not all of Melbourne.
- Counts are people passing a sensor, not unique people, and I cannot tell why an hour is missing.
- Only 68% of sensor-days are complete, and sensors were installed through the two years, so coverage is uneven.
  Matching sensors reduces this but does not remove it.
- Two years is too short to separate a trend from normal variation, and no weather, event or public holiday data
  is joined, so I do not explain causes.
- The DAX has not been run in this repo's build environment. The expected values in `docs/data_model.md` are the check.
- Correlation is not causation for every difference described above.

## What I would do next

- Join public holiday, school holiday and event dates, and weather, to explain the peaks and the dips.
- Use the sensors' direction labels to look at inbound against outbound flows at peak hours.
- Compare with public transport patronage (PTV) to see which stations feed which streets.

## Run it

```
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
python run_all.py
```

`run_all.py` downloads the data (if missing), builds the database and star schema, runs every SQL file and the
notebook. Then follow the build guide to load `data/export/` into Power BI Desktop. Notebook execution also needs
`pip install nbconvert nbformat ipykernel`.

## To do before this is finished

- [ ] Build the report in Power BI Desktop and add a screenshot of each page to `images/`.
- [ ] Write 3 to 5 findings in your own words in `INSIGHTS.md`.
- [ ] Add one chart of your own choice to the notebook and explain in a sentence what it shows.

## Reference

[1] City of Melbourne, "Pedestrian Counting System (counts per hour)," City of Melbourne Open Data Portal.
[Online]. Available: https://data.melbourne.vic.gov.au/explore/dataset/pedestrian-counting-system-monthly-counts-per-hour/.
Accessed: Dec. 7, 2026.
