from __future__ import annotations

from datetime import datetime
from pathlib import Path
from typing import Any

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from reportlab.lib import colors
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import getSampleStyleSheet
from reportlab.lib.units import inch
from reportlab.platypus import SimpleDocTemplate, Spacer, Table, TableStyle, Paragraph, Image


def generate_pdf_report(report_data: dict[str, Any], output_path: str | Path) -> str:
    """Generate a simple multi-page PDF report from summary statistics."""
    output = Path(output_path)
    output.parent.mkdir(parents=True, exist_ok=True)

    doc = SimpleDocTemplate(str(output), pagesize=A4)
    styles = getSampleStyleSheet()
    story = [Paragraph("System Health Report", styles["Title"]), Spacer(1, 0.2 * inch)]
    story.append(Paragraph(f"Generated: {datetime.utcnow().isoformat(timespec='seconds')}", styles["BodyText"]))
    story.append(Spacer(1, 0.2 * inch))

    summary_rows = [["Metric", "Average", "Max", "Min"]]
    for metric_name, values in (report_data.get("metrics") or {}).items():
        summary_rows.append([
            metric_name,
            f"{float(values.get('avg', 0.0)):.2f}",
            f"{float(values.get('max', 0.0)):.2f}",
            f"{float(values.get('min', 0.0)):.2f}",
        ])

    table = Table(summary_rows, repeatRows=1)
    table.setStyle(
        TableStyle([
            ("BACKGROUND", (0, 0), (-1, 0), colors.lightgrey),
            ("GRID", (0, 0), (-1, -1), 0.5, colors.grey),
            ("ALIGN", (1, 1), (-1, -1), "RIGHT"),
            ("FONTNAME", (0, 0), (-1, 0), "Helvetica-Bold"),
        ])
    )
    story.append(table)
    story.append(Spacer(1, 0.3 * inch))

    chart_paths = report_data.get("chart_paths") or []
    if chart_paths:
        for chart_path in chart_paths:
            if Path(chart_path).exists():
                story.append(Paragraph(Path(chart_path).name, styles["Heading2"]))
                story.append(Image(str(chart_path), width=5.8 * inch, height=3 * inch))
                story.append(Spacer(1, 0.2 * inch))

    doc.build(story)
    return str(output)
