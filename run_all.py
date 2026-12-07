"""Rebuild everything: download data if missing, load DuckDB, build the star schema, run the SQL, run the notebook.

Usage:  python run_all.py
Power BI itself is built by hand from data/export/ (see POWERBI_BUILD_GUIDE.md).
"""
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT / "src"))


def step(title):
    print(f"\n== {title}")


def main():
    step("1. Download the open data (skipped if already in data/raw/)")
    raw = ROOT / "data" / "raw"
    if (raw / "pedestrian_counts.csv").exists() and (raw / "portal_row_counts.json").exists():
        print("already downloaded")
    else:
        import download_data
        download_data.main()

    step("2. Load the CSVs into DuckDB and create the cleaning views")
    import setup_db
    setup_db.main()

    step("3. Build the star schema and export CSVs for Power BI")
    import build_star
    build_star.main()

    step("4. Run the SQL files and export results to outputs/")
    import run_queries
    run_queries.main()

    step("5. Re-run the exploration notebook")
    result = subprocess.run(
        [sys.executable, "-m", "nbconvert", "--to", "notebook", "--execute",
         "--inplace", "notebooks/01_exploration.ipynb"],
        cwd=ROOT, capture_output=True, text=True,
    )
    if result.returncode != 0:
        raise SystemExit(f"Notebook failed (exit {result.returncode}):\n" + (result.stderr + result.stdout)[-2000:])
    print("notebooks/01_exploration.ipynb executed")

    print("\nDone. Results are in outputs/, Power BI files in data/export/.")


if __name__ == "__main__":
    main()
