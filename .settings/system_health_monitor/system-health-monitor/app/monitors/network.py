from __future__ import annotations

import threading
import time
from typing import Dict, Optional

import psutil

try:
    import speedtest
except Exception:
    speedtest = None


class NetworkMonitor:
    @staticmethod
    def get_io_counters() -> Dict[str, float]:
        try:
            io = psutil.net_io_counters()
            return {
                "bytes_sent": io.bytes_sent,
                "bytes_recv": io.bytes_recv,
                "packets_sent": io.packets_sent,
                "packets_recv": io.packets_recv,
            }
        except Exception:
            return {}

    @staticmethod
    def get_io_counters_per_interface() -> Dict[str, Dict[str, float]]:
        try:
            return dict(psutil.net_io_counters(pernic=True).items())
        except Exception:
            return {}

    @staticmethod
    def get_network_speed() -> Optional[Dict[str, float]]:
        if speedtest is None:
            return None

        result = {"download_mbps": None, "upload_mbps": None}

        def _run() -> None:
            try:
                st = speedtest.Speedtest()
                st.get_best_server()
                result["download_mbps"] = round(st.download() / 1024 / 1024, 2)
                result["upload_mbps"] = round(st.upload() / 1024 / 1024, 2)
            except Exception:
                result["download_mbps"] = None
                result["upload_mbps"] = None

        thread = threading.Thread(target=_run, daemon=True)
        thread.start()
        thread.join(timeout=30)
        return result

    @staticmethod
    def get_current_bandwidth() -> Dict[str, float]:
        try:
            start = psutil.net_io_counters()
            time.sleep(1)
            end = psutil.net_io_counters()
            download_mbps = round((end.bytes_recv - start.bytes_recv) / 1024 / 1024, 2)
            upload_mbps = round((end.bytes_sent - start.bytes_sent) / 1024 / 1024, 2)
            return {"download_mbps": download_mbps, "upload_mbps": upload_mbps}
        except Exception:
            return {"download_mbps": 0.0, "upload_mbps": 0.0}
