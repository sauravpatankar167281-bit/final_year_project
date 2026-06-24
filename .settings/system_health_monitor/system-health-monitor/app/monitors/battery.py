from __future__ import annotations

from typing import Optional

import psutil


class BatteryMonitor:
    @staticmethod
    def get_battery_status() -> Optional[dict]:
        try:
            battery = psutil.sensors_battery()
            if battery is None:
                return None
            return {
                "percent": round(battery.percent, 2),
                "is_charging": bool(battery.power_plugged),
                "time_remaining_seconds": battery.secsleft if battery.secsleft >= 0 else None,
                "power_plugged": bool(battery.power_plugged),
            }
        except Exception:
            return None
