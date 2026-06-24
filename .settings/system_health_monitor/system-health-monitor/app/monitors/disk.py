from __future__ import annotations

from typing import Dict, List

import psutil


class DiskMonitor:
    @staticmethod
    def get_disk_usage(path: str = "/") -> Dict[str, float]:
        try:
            du = psutil.disk_usage(path)
            return {
                "total_gb": round(du.total / (1024 ** 3), 2),
                "used_gb": round(du.used / (1024 ** 3), 2),
                "free_gb": round(du.free / (1024 ** 3), 2),
                "percent": round(du.percent, 2),
            }
        except Exception:
            return {}

    @staticmethod
    def get_disk_io() -> Dict[str, float]:
        try:
            io = psutil.disk_io_counters()
            if io is None:
                return {}
            return {
                "read_bytes": io.read_bytes,
                "write_bytes": io.write_bytes,
                "read_count": io.read_count,
                "write_count": io.write_count,
            }
        except Exception:
            return {}

    @staticmethod
    def get_partitions() -> List[Dict[str, str]]:
        try:
            partitions = []
            for part in psutil.disk_partitions(all=False):
                try:
                    usage = psutil.disk_usage(part.mountpoint)
                    partitions.append(
                        {
                            "device": part.device,
                            "mountpoint": part.mountpoint,
                            "fstype": part.fstype,
                            "opts": part.opts,
                            "used_gb": round(usage.used / (1024 ** 3), 2),
                        }
                    )
                except PermissionError:
                    partitions.append(
                        {
                            "device": part.device,
                            "mountpoint": part.mountpoint,
                            "fstype": part.fstype,
                            "opts": part.opts,
                            "used_gb": None,
                        }
                    )
            return partitions
        except Exception:
            return []
