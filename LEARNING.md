# Learning notes and interview questions

## The project in plain English

Sensors on Melbourne's streets count people passing every hour. I loaded two years of those counts, checked
them for problems, reshaped them into a star schema, answered four questions in SQL, and wrote the same logic as
DAX measures so a Power BI report gives the same numbers.

## Ten questions to be ready for

1. **Why a star schema and not one flat table?**
   Filters on a sensor, weekday or period reach every measure without joins, labels and sort orders live in the
   dimensions, and the fact table stays narrow.

2. **Why not use the `id` column as the key?**
   68,326 ids repeat. Every sensor, date and hour combination is unique, so that is the key.

3. **What does "complete day" mean and why use it?**
   A sensor-day with all 24 hours recorded. A day with 6 recorded hours has a small total because the sensor was
   down, not because few people walked. Including partial days understated the daily average by about 24%.

4. **What are matched sensors?**
   Sensors with 180 or more complete days in both 12-month windows. Sensors installed or switched off part way
   through would otherwise create fake growth or decline. On 61 matched sensors the change is +1.2%.

5. **Why is your year-on-year number lower than the simple total?**
   The simple total is +3.8%, but more sensor-hours were recorded in the later year (+2.9%), so part of it is more
   measuring, not more walking.

6. **How do you know your DAX is right?**
   I wrote expected values from the SQL (`docs/data_model.md`). A measure that does not match its expected value
   is wrong. I had not run the DAX when I wrote it, so I say so.

7. **Why DuckDB for the SQL?**
   It reads CSVs directly, runs on a laptop with no server, and handles 1.6 million rows quickly. The SQL is
   standard apart from a few functions such as `FILTER`, `isodow` and `strftime`.

8. **What would you do about missing hours?**
   I treat them as not recorded, not as zero, because I cannot tell whether a sensor was down or nobody passed.
   Zero-count rows that exist (143) are kept as real quiet hours.

9. **What are the limits of this analysis?**
   Sensors sit on busy streets, two years cannot show a trend, and no weather, holidays or events are joined. I
   describe patterns and do not claim causes.

10. **What would you add next?**
    Public holidays, school holidays and weather to explain peaks and dips, and inbound against outbound direction
    at peak hours.

## Terms used

- **Grain:** what one row of a fact table means (here: one sensor, one day, one hour).
- **Star schema:** a fact table surrounded by dimension tables.
- **Measure (DAX):** a calculation that responds to the filters in a report.
- **Index (weekday index):** a value scaled so 100 is the average.
