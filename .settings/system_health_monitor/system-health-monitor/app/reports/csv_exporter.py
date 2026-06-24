from __future__ import annotations

import csv
from datetime import datetime
from pathlib import Path
from typing import Any

from app.database.db_manager import DBManager


def export_to_csv(metric_name: str, start_time: str | datetime, end_time: str | datetime, filepath: str | Path) -> str:
    """Export metric history from the database to a CSV file."""
    start_dt = start_time if isinstance(start_time, datetime) else datetime.fromisoformat(str(start_time))
    end_dt = end_time if isinstance(end_time, datetime) else datetime.fromisoformat(str(end_time))

    db = DBManager("system_health_monitor.db")
    try:
        rows = db.get_metrics(metric_name, start_time=start_dt, end_time=end_dt)
    finally:
        db.close()

    output_path = Path(filepath)
    output_path.parent.mkdir(parents=True, exist_ok=True)

    with output_path.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.writer(handle)
        writer.writerow(["id", "timestamp", "value", "extra"])
        for row in rows:
            writer.writerow([row.get("id"), row.get("timestamp"), row.get("value"), row.get("extra")])

    return str(output_path)
