from __future__ import annotations

import logging
from typing import Dict

import psutil

logger = logging.getLogger(__name__)


class SensorsMonitor:
    @staticmethod
    def get_temperatures() -> Dict[str, float]:
        try:
            temps = psutil.sensors_temperatures()
            if not temps:
                logger.warning("Temperature sensors are not available on this system.")
                return {}
            result = {}
            for name, entries in temps.items():
                if entries:
                    result[name] = round(entries[0].current, 2)
            return result
        except Exception:
            logger.warning("Temperature sensors are unsupported or unavailable.")
            return {}

    @staticmethod
    def get_fan_speeds() -> Dict[str, float]:
        try:
            fans = psutil.sensors_fans()
            if not fans:
                logger.warning("Fan sensors are not available on this system.")
                return {}
            result = {}
            for name, entries in fans.items():
                if entries:
                    result[name] = round(entries[0].current, 2)
            return result
        except Exception:
            logger.warning("Fan sensors are unsupported or unavailable.")
            return {}
