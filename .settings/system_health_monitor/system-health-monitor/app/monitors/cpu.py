from __future__ import annotations

from typing import Dict, List

import psutil


class CPUMonitor:
    @staticmethod
    def get_usage_per_core() -> List[float]:
        try:
            return [round(x, 2) for x in psutil.cpu_percent(percpu=True, interval=0.5)]
        except Exception:
            return []

    @staticmethod
    def get_overall_usage() -> float:
        try:
            return round(psutil.cpu_percent(interval=0.5), 2)
        except Exception:
            return 0.0

    @staticmethod
    def get_frequency() -> Dict[str, float]:
        try:
            freq = psutil.cpu_freq()
            if freq is None:
                return {}
            return {
                "current": round(freq.current, 2),
                "min": round(freq.min, 2),
                "max": round(freq.max, 2),
            }
        except Exception:
            return {}

    @staticmethod
    def get_load_avg() -> Dict[str, float]:
        try:
            load_avg = psutil.getloadavg()
            return {
                "1min": round(load_avg[0], 2),
                "5min": round(load_avg[1], 2),
                "15min": round(load_avg[2], 2),
            }
        except Exception:
            return {}
