from __future__ import annotations

import ctypes
import threading
import time
from datetime import datetime, timezone
from functools import wraps
from typing import Any, Callable, TypeVar

F = TypeVar("F", bound=Callable[..., Any])


def format_bytes(value: int) -> str:
    units = ["B", "KB", "MB", "GB", "TB"]
    size = float(value)
    for unit in units:
        if size < 1024 or unit == units[-1]:
            return f"{size:.2f} {unit}" if unit != "B" else f"{int(size)} {unit}"
        size /= 1024
    return f"{size:.2f} TB"


def get_timestamp() -> str:
    return datetime.now(timezone.utc).isoformat(timespec="seconds")


def is_admin() -> bool:
    try:
        return ctypes.windll.shell32.IsUserAnAdmin() != 0 if hasattr(ctypes, "windll") else os.geteuid() == 0
    except Exception:
        return False


def run_in_thread(func: F) -> F:
    @wraps(func)
    def wrapper(*args: Any, **kwargs: Any) -> threading.Thread:
        thread = threading.Thread(target=func, args=args, kwargs=kwargs, daemon=True)
        thread.start()
        return thread

    return wrapper  # type: ignore[return-value]
