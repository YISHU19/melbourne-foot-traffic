# Power BI build guide

You build the report yourself in Power BI Desktop; this guide says what to build and what each page should show.
Everything it needs is already prepared: four CSVs, the relationships, and the measures in `powerbi/measures.dax`.

## 1. Get the data in

1. Run `python run_all.py` (or `python src/setup_db.py` then `python src/build_star.py`) so `data/export/` holds
   `dim_date.csv`, `dim_hour.csv`, `dim_sensor.csv` and `fact_counts.csv`.
2. Power BI Desktop: **Home > Get data > Text/CSV**, load each file, choose **Transform Data** and check the types:
   - `dim_date[date_key]`: Date. `week_start`: Date. `is_weekend`: True/False.
   - `fact_counts[date_key]`: Date. `is_complete_day`: True/False. Counts: Whole number.
   - `dim_sensor[latitude]`, `[longitude]`: Decimal number.
3. **Close & Apply**, open **Model view** and follow `docs/data_model.md` (relationships, date table, sort
   columns, data categories). Check the three relationships are many-to-one, single direction.
4. Add a blank table called `_Measures` (Home > Enter data) and paste each measure from `powerbi/measures.dax`.
5. Check the values in the table at the end of `docs/data_model.md`. Put Total Pedestrians, Sensors Reporting and
   Matched Change % on a card each. If one is wrong, fix the DAX before building any visuals.

## 2. Pages

Use a plain theme with one accent colour, grey for everything else, and a title on every page that states the
answer, not the topic (for example "Foot traffic is flat year on year, but Sundays and the CBD edges differ").

### Page 1: Overview ("How busy is the city?")

| Visual | Fields | Notes |
|---|---|---|
| 4 cards | Total Pedestrians, Sensors Reporting, Avg Daily Count per Sensor, Matched Change % | Format Matched Change % as 0.0%. Subtitle on the card: "matched sensors only" |
| Line chart | Axis: dim_date[year_month]; Values: Avg Daily Count per Sensor | Mark the first and last month as partial in the subtitle |
| Clustered column | Axis: dim_sensor[sensor_description] (top 10 by value); Values: Avg Daily Count per Sensor | Filter: Top N = 10 by Avg Daily Count per Sensor |
| Slicers | dim_date[period], dim_date[is_weekend] | Sync across pages |

### Page 2: Where ("Which places are busiest?")

| Visual | Fields | Notes |
|---|---|---|
| Map (bubble) | Latitude/Longitude from dim_sensor; Size: Avg Daily Count per Sensor; Tooltip: sensor_description, Sensor Rank by Avg Daily | Use the standard Map visual; zoom to the CBD |
| Bar chart | dim_sensor[sensor_description] by Avg Daily Count per Sensor | Sort descending, top 15 |
| Table | sensor_description, Avg Daily Count per Sensor, Share of Total Pedestrians, Sensor Rank by Avg Daily | Conditional-format the average with data bars |
| Slicer | dim_date[period] | |

### Page 3: When and what changed ("What time do people walk, and where is it growing?")

| Visual | Fields | Notes |
|---|---|---|
| Line chart | Axis: dim_hour[hour_label]; Values: Weekday Avg per Sensor Hour, Weekend Avg per Sensor Hour | Two lines show the commuter shape against the weekend shape |
| Column chart | Axis: dim_date[weekday_name] (sorted Mon to Sun); Values: Weekday Index | Add a constant line at 100 |
| Matrix | Rows: dim_date[weekday_name]; Columns: dim_hour[daypart]; Values: Avg per Sensor Hour | Colour scale on values: a heatmap |
| Bar chart (movers) | dim_sensor[sensor_description] by Sensor Change % | Top N 8 and bottom N 8 (use two visuals, or a diverging bar). Blank for unmatched sensors |

## 3. Interaction and polish checklist

- Edit interactions so the period slicer does not filter the monthly trend line (the line shows both periods).
- Tooltips show the measure names, not column names. Hide unused columns.
- Format numbers with thousands separators; no more than two colours plus grey.
- Every page has one sentence under the title saying what to read from it.
- Use **View > Performance analyzer** once; the fact table has 1.6 million rows, so no visual should be slow.
- Save as `powerbi/melbourne_foot_traffic.pbix`. The .pbix is a binary file; commit it only if it is under about
  50 MB, and add a screenshot of each page to `images/` for the README.

## 4. Your part (do not skip)

- Write 3 to 5 findings in your own words in `INSIGHTS.md`, each tied to a number you can see in the report.
- Be ready to explain: why complete days only, why matched sensors, why the star schema, how `Is Matched Sensor`
  works. The answers are in `LEARNING.md`.
