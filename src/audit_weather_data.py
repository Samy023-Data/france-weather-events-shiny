#!/usr/bin/env python3
"""Audit qualité et statistiques descriptives sur data/weather_events_france.csv."""

from __future__ import annotations

import csv
from collections import Counter
from pathlib import Path

DEFAULT_CSV = Path(__file__).resolve().parent.parent / "data" / "weather_events_france.csv"


def audit_dataset(csv_path: Path = DEFAULT_CSV) -> dict:
    rows = list(csv.DictReader(csv_path.open("r", encoding="utf-8")))
    by_type = Counter(r["type_event"] for r in rows)
    by_dept = Counter(r["department"] for r in rows)
    injured = sum(int(r["no_injured"]) for r in rows)
    killed = sum(int(r["no_killed"]) for r in rows)
    dates = [r["date_event"] for r in rows]
    return {
        "total_events": len(rows),
        "date_min": min(dates),
        "date_max": max(dates),
        "departments_count": len(by_dept),
        "total_injured": injured,
        "total_killed": killed,
        "by_type": by_type.most_common(),
        "top_5_departments": by_dept.most_common(5),
    }


if __name__ == "__main__":
    res = audit_dataset()
    print(f"Événements météo France : {res['total_events']:,} ({res['date_min']} -> {res['date_max']})")
    print(f"Départements couverts   : {res['departments_count']} | Blessés : {res['total_injured']} | Décès : {res['total_killed']}")
    print("Par type :", res["by_type"])
    print("Top 5 départements :", res["top_5_departments"])
