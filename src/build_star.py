"""Build the star schema in DuckDB, check it, and export CSVs for Power BI to data/export/.

Run:  python src/build_star.py   (after python src/setup_db.py)
"""
from pathlib import Path

import duckdb

from run_sql import DB, ROOT, split_statements

EXPORT = ROOT / "data" / "export"
TABLES = ["dim_date", "dim_hour", "dim_sensor", "fact_counts"]


def main():
    con = duckdb.connect(str(DB))
    for t in TABLES:
        con.execute(f"DROP TABLE IF EXISTS {t}")
    for _, stmt in split_statements((ROOT / "sql" / "star_schema.sql").read_text(encoding="utf-8")):
        con.execute(stmt)

    # checks: nothing lost, no broken keys, grain is unique
    fact_total = con.execute("SELECT sum(pedestrian_count) FROM fact_counts").fetchone()[0]
    clean_total = con.execute("SELECT sum(pedestrian_count) FROM counts_clean").fetchone()[0]
    assert fact_total == clean_total, (fact_total, clean_total)
    for col, dim, key in [("sensor_key", "dim_sensor", "sensor_key"), ("date_key", "dim_date", "date_key"),
                          ("hour_of_day", "dim_hour", "hour_of_day")]:
        orphans = con.execute(f"SELECT count(*) FROM fact_counts f LEFT JOIN {dim} d ON f.{col} = d.{key} "
                              f"WHERE d.{key} IS NULL").fetchone()[0]
        assert orphans == 0, (col, orphans)
    dupes = con.execute("SELECT count(*) FROM (SELECT 1 FROM fact_counts GROUP BY sensor_key, date_key, hour_of_day "
                        "HAVING count(*) > 1)").fetchone()[0]
    assert dupes == 0, dupes

    EXPORT.mkdir(parents=True, exist_ok=True)
    for t in TABLES:
        n = con.execute(f"SELECT count(*) FROM {t}").fetchone()[0]
        path = (EXPORT / f"{t}.csv").as_posix()
        con.execute(f"COPY {t} TO '{path}' (HEADER, DELIMITER ',')")
        print(f"{t:<14}{n:>10,} rows -> data/export/{t}.csv")
    print(f"checks passed: totals match ({fact_total:,.0f}), no orphan keys, grain unique")
    con.close()


if __name__ == "__main__":
    main()
