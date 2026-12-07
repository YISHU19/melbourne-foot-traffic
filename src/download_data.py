"""Download the two City of Melbourne datasets used in this project into data/raw/.

Both are open data from data.melbourne.vic.gov.au (no login needed).
Run:  python src/download_data.py
"""
import json
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "data" / "raw"
BASE = "https://data.melbourne.vic.gov.au/api/explore/v2.1/catalog/datasets"

DATASETS = {
    "pedestrian-counting-system-monthly-counts-per-hour": "pedestrian_counts.csv",
    "pedestrian-counting-system-sensor-locations": "sensor_locations.csv",
}


def portal_row_count(dataset_id):
    """Row count the portal reports, used later to check the load."""
    url = f"{BASE}/{dataset_id}/records?limit=1"
    with urllib.request.urlopen(url, timeout=60) as r:
        return json.load(r)["total_count"]


def main():
    RAW.mkdir(parents=True, exist_ok=True)
    counts = {}
    for dataset_id, filename in DATASETS.items():
        counts[filename] = portal_row_count(dataset_id)
        target = RAW / filename
        print(f"downloading {filename} ({counts[filename]:,} rows on the portal)")
        urllib.request.urlretrieve(f"{BASE}/{dataset_id}/exports/csv?delimiter=%2C&lang=en", target)
        print(f"  saved {target.stat().st_size / 1e6:.1f} MB")
    (RAW / "portal_row_counts.json").write_text(json.dumps(counts, indent=2))


if __name__ == "__main__":
    main()
