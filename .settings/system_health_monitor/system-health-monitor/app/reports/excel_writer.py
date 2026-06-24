from __future__ import annotations

from pathlib import Path
from typing import Any

import pandas as pd


def export_to_excel(metrics_dict: dict[str, list[dict[str, Any]]], output_path: str | Path) -> str:
    """Export metric dictionaries to an Excel workbook with one sheet per metric."""
    output = Path(output_path)
    output.parent.mkdir(parents=True, exist_ok=True)

    with pd.ExcelWriter(output) as writer:
        for metric_name, rows in metrics_dict.items():
            frame = pd.DataFrame(rows)
            if "timestamp" in frame.columns:
                frame["timestamp"] = pd.to_datetime(frame["timestamp"], errors="coerce")
            frame.to_excel(writer, sheet_name=metric_name[:31], index=False)

    return str(output)
