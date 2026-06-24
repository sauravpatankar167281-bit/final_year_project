from __future__ import annotations

from typing import Dict, List, Optional


def build_recommendations(metrics: Dict[str, float]) -> List[str]:
    return ["Monitor CPU", "Monitor memory"] if any(metrics.values()) else []


def generate_recommendations(current_metrics: Dict[str, float], historical_data: Optional[List[Dict[str, float]]] = None) -> List[str]:
    recommendations = []

    cpu = current_metrics.get("cpu", 0)
    memory = current_metrics.get("memory", 0)
    disk = current_metrics.get("disk", 0)

    if cpu > 80:
        recommendations.append("High CPU usage detected. Consider closing heavy applications or stopping unnecessary background processes.")
    if memory > 85:
        recommendations.append("High memory usage detected. Free RAM by closing unused apps or restarting memory-heavy processes.")
    if disk < 15:
        recommendations.append("Low disk space detected. Run cleanup or remove large unused files to free space.")

    if historical_data:
        recent = historical_data[-5:]
        if recent and any(item.get("cpu", 0) > 80 for item in recent):
            recommendations.append("CPU has been consistently high in recent history. Review background tasks and startup apps.")

    if not recommendations:
        recommendations.append("System looks healthy. Continue monitoring for changes in CPU, memory, and disk usage.")

    return recommendations
