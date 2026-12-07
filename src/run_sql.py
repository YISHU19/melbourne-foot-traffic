"""Small helper to run a .sql file against the DuckDB database.

A statement can be named with a comment line just above it:
    -- result: by_state
Unnamed statements are called part1, part2, ...
"""
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parent.parent
DB = ROOT / "data" / "melbourne.duckdb"


def connect():
    return duckdb.connect(str(DB), read_only=True)


def split_statements(sql_text):
    """Return a list of (name, statement).

    A statement ends at a line that finishes with a semicolon. Comment lines are
    dropped first, so semicolons inside comments are safe.
    """
    statements = []
    name = None
    body = []
    for line in sql_text.splitlines():
        stripped = line.strip()
        if stripped.startswith("--"):
            if stripped.startswith("-- result:"):
                name = stripped.split(":", 1)[1].strip()
            continue
        body.append(line)
        if stripped.endswith(";"):
            statements.append((name or f"part{len(statements) + 1}", "\n".join(body).strip().rstrip(";")))
            name, body = None, []
    return statements


def run_file(path):
    """Run every statement in a file and return {name: DataFrame}."""
    con = connect()
    sql_text = Path(path).read_text(encoding="utf-8-sig")
    results = {name: con.execute(stmt).df() for name, stmt in split_statements(sql_text)}
    con.close()
    return results


if __name__ == "__main__":
    import sys

    import pandas as pd

    pd.set_option("display.width", 220)
    pd.set_option("display.max_rows", 80)
    pd.set_option("display.max_columns", 30)
    for name, df in run_file(sys.argv[1]).items():
        print(f"--- {name} ({len(df)} rows) ---")
        print(df.head(int(sys.argv[2]) if len(sys.argv) > 2 else 30).to_string(index=False))

