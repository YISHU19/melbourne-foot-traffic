# Plan: Melbourne foot traffic (Power BI)

Question: where and when do people walk in the Melbourne CBD, and how far has foot traffic recovered since
2020? Data: City of Melbourne Pedestrian Counting System (open data, hourly sensor counts) plus sensor locations.

Status key: [x] done, [ ] to do

## Steps
- [x] 1. Plan, .gitignore, pinned requirements
- [ ] 2. Download the open data and load it into DuckDB, with row-count checks against the portal
- [ ] 3. Data quality checks in SQL (nulls, duplicates, sensor gaps, odd counts) and the decisions they lead to
- [ ] 4. Star schema in SQL (fact_counts, dim_sensor, dim_date, dim_hour) and CSV exports for Power BI
- [ ] 5. Business questions in SQL: busiest sensors, hour and weekday profile, recovery since 2019, with results
- [ ] 6. DAX measures and the data model (relationships, date table) written down
- [ ] 7. Power BI build guide: three report pages, visuals and filters (I build the report myself)
- [ ] 8. Exploration notebook (with two dead ends) and run_all.py tested from a clean state
- [ ] 9. README, INSIGHTS, LEARNING (interview questions), limitations
- [ ] 10. Check everything, ask before pushing to YISHU19

## Rules for me
- Commit when a step's work has run and been checked, at its real time. No backdating.
- Raw data and the database are never committed.
