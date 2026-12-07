"""Run every numbered .sql file and save each result as a CSV in outputs/."""
from pathlib import Path

from run_sql import ROOT, run_file

SQL_DIR = ROOT / "sql"
OUT_DIR = ROOT / "outputs"


def main():
    OUT_DIR.mkdir(exist_ok=True)
    # numbered files only: setup_views.sql is not a question
    for path in sorted(SQL_DIR.glob("[0-9][0-9]_*.sql")):
        for name, df in run_file(path).items():
            out = OUT_DIR / f"{path.stem}__{name}.csv"
            df.to_csv(out, index=False)
            print(f"{out.name:<50}{len(df):>6} rows")


if __name__ == "__main__":
    main()
