from __future__ import annotations

from typing import Dict

import psutil


class MemoryMonitor:
    @staticmethod
    def get_virtual_memory() -> Dict[str, float]:
        try:
            vm = psutil.virtual_memory()
            return {
                "total_mb": round(vm.total / (1024 ** 2), 2),
                "available_mb": round(vm.available / (1024 ** 2), 2),
                "percent": round(vm.percent, 2),
                "used_mb": round(vm.used / (1024 ** 2), 2),
                "free_mb": round(vm.free / (1024 ** 2), 2),
            }
        except Exception:
            return {}

    @staticmethod
    def get_swap_memory() -> Dict[str, float]:
        try:
            sm = psutil.swap_memory()
            return {
                "total_mb": round(sm.total / (1024 ** 2), 2),
                "used_mb": round(sm.used / (1024 ** 2), 2),
                "free_mb": round(sm.free / (1024 ** 2), 2),
                "percent": round(sm.percent, 2),
            }
        except Exception:
            return {}
