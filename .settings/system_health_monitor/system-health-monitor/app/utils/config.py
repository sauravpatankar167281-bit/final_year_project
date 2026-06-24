from __future__ import annotations

from functools import lru_cache
from pathlib import Path
from typing import Any

import yaml


@lru_cache(maxsize=1)
def load_config(config_path: str = "config/settings.yaml", alerts_path: str = "config/alerts.yaml") -> dict[str, Any]:
    config = {}
    for path in (config_path, alerts_path):
        file_path = Path(path)
        if file_path.exists():
            with file_path.open("r", encoding="utf-8") as handle:
                config.update(yaml.safe_load(handle) or {})
    return config


def get_config(key: str, default: Any = None) -> Any:
    current = load_config()
    value = current
    for part in key.split("."):
        if isinstance(value, dict) and part in value:
            value = value[part]
        else:
            return default
    return value
