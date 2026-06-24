from __future__ import annotations

import time
from typing import Dict, Optional

import psutil


def get_current_bandwidth(interval: float = 1.0, interface: Optional[str] = None) -> Dict[str, float]:
    try:
        start = psutil.net_io_counters(pernic=True)
        time.sleep(interval)
        end = psutil.net_io_counters(pernic=True)

        if interface is not None:
            start_stats = start.get(interface, None)
            end_stats = end.get(interface, None)
            if start_stats is None or end_stats is None:
                return {"bytes_sent_per_sec": 0.0, "bytes_recv_per_sec": 0.0}
            return {
                "bytes_sent_per_sec": round((end_stats.bytes_sent - start_stats.bytes_sent) / interval, 2),
                "bytes_recv_per_sec": round((end_stats.bytes_recv - start_stats.bytes_recv) / interval, 2),
            }

        sent = sum(max(0, end_stats.bytes_sent - start_stats.bytes_sent) for start_stats, end_stats in zip(start.values(), end.values()))
        recv = sum(max(0, end_stats.bytes_recv - start_stats.bytes_recv) for start_stats, end_stats in zip(start.values(), end.values()))
        return {
            "bytes_sent_per_sec": round(sent / interval, 2),
            "bytes_recv_per_sec": round(recv / interval, 2),
        }
    except Exception:
        return {"bytes_sent_per_sec": 0.0, "bytes_recv_per_sec": 0.0}
