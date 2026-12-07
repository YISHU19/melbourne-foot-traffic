# Plan: Melbourne foot traffic (Power BI)

Question: where and when do people walk in the Melbourne CBD, and how does the last 12 months compare with the
12 months before? Data: City of Melbourne Pedestrian Counting System (open data, hourly sensor counts) plus
sensor locations.

Change after step 2: the portal only serves a rolling two years (7 Dec 2024 to 6 Dec 2026), not the history back
to 2009, so a "recovery since 2020" question is not possible with this file. The question is now year on year.

Status key: [x] done, [ ] to do

## Steps
- [x] 1. Plan, .gitignore, pinned requirements
- [x] 2. Download the open data and load it into DuckDB, with row-count checks against the portal
- [x] 3. Data quality checks in SQL (nulls, duplicates, sensor gaps, odd counts) and the decisions they lead to
- [x] 4. Star schema in SQL (fact_counts, dim_sensor, dim_date, dim_hour) and CSV exports for Power BI
- [ ] 5. Business questions in SQL: busiest sensors, hour and weekday profile, year-on-year change, with results
- [ ] 6. DAX measures and the data model (relationships, date table) written down
- [ ] 7. Power BI build guide: three report pages, visuals and filters (I build the report myself)
- [ ] 8. Exploration notebook (with two dead ends) and run_all.py tested from a clean state
- [ ] 9. README, INSIGHTS, LEARNING (interview questions), limitations
- [ ] 10. Check everything, ask before pushing to YISHU19

## Rules for me
- Commit when a step's work has run and been checked, at its real time. No backdating.
- Raw data and the database are never committed.
