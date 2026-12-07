"""Load the downloaded CSVs into DuckDB, unchanged, and check the row counts.

Cleaning happens later in SQL so every decision stays visible.
Run:  python src/setup_db.py
"""
import json
from pathlib import Path

import duckdb

from run_sql import split_statements

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "data" / "raw"
DB = ROOT / "data" / "melbourne.duckdb"

FILES = {
    "pedestrian_counts_raw": "pedestrian_counts.csv",
    "sensor_locations_raw": "sensor_locations.csv",
}


def main():
    missing = [f for f in list(FILES.values()) + ["portal_row_counts.json"] if not (RAW / f).exists()]
    if missing:
        raise SystemExit("Missing in data/raw/: " + ", ".join(missing) + "\nRun: python src/download_data.py")

    expected = json.loads((RAW / "portal_row_counts.json").read_text())
    if DB.exists():
        DB.unlink()
    con = duckdb.connect(str(DB))

    for table, filename in FILES.items():
        path = (RAW / filename).as_posix()
        con.execute(f"CREATE TABLE {table} AS SELECT * FROM read_csv('{path}', header=true, sample_size=-1)")
        n = con.execute(f"SELECT count(*) FROM {table}").fetchone()[0]
        status = "ok" if n == expected[filename] else f"MISMATCH, portal says {expected[filename]:,}"
        print(f"{table:<24}{n:>12,} rows  {status}")
        if n != expected[filename]:
            raise SystemExit("Row count does not match the portal; the download may be partial.")

    print(con.execute("""
        SELECT min(sensing_date) AS first_day, max(sensing_date) AS last_day,
               count(DISTINCT location_id) AS sensors
        FROM pedestrian_counts_raw
    """).df().to_string(index=False))
    views_sql = (ROOT / "sql" / "setup_views.sql").read_text(encoding="utf-8")
    for _, stmt in split_statements(views_sql):
        con.execute(stmt)
    print("Created cleaning views")

    con.close()
    print(f"Built {DB.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
