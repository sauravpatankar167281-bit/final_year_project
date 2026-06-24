from __future__ import annotations

import os
import signal
import sys
from typing import Dict, List

import psutil


class ProcessOpsError(Exception):
    pass


def list_processes(sort_by: str = "cpu", limit: int = 50) -> List[Dict[str, object]]:
    processes = []
    for proc in psutil.process_iter(["pid", "name", "cpu_percent", "memory_percent", "status"]):
        try:
            info = proc.info
            processes.append(
                {
                    "pid": info.get("pid"),
                    "name": info.get("name"),
                    "cpu_percent": round(info.get("cpu_percent", 0.0), 2),
                    "memory_percent": round(info.get("memory_percent", 0.0), 2),
                    "status": info.get("status"),
                }
            )
        except (psutil.NoSuchProcess, psutil.AccessDenied, psutil.ZombieProcess):
            continue

    sort_key = sort_by.lower()
    if sort_key not in {"cpu", "memory", "pid", "name"}:
        sort_key = "cpu"

    processes.sort(key=lambda item: item.get(sort_key, 0), reverse=True)
    return processes[:limit]


def kill_process(pid: int) -> bool:
    try:
        process = psutil.Process(pid)
        process.terminate()
        process.wait(timeout=5)
        return True
    except (psutil.NoSuchProcess, psutil.AccessDenied, psutil.ZombieProcess):
        return False


def suspend_process(pid: int) -> bool:
    try:
        process = psutil.Process(pid)
        if hasattr(process, "suspend"):
            process.suspend()
            return True
        if os.name == "nt":
            return False
        os.kill(pid, signal.SIGSTOP)
        return True
    except (psutil.NoSuchProcess, psutil.AccessDenied, psutil.ZombieProcess, ProcessLookupError):
        return False


def resume_process(pid: int) -> bool:
    try:
        process = psutil.Process(pid)
        if hasattr(process, "resume"):
            process.resume()
            return True
        if os.name == "nt":
            return False
        os.kill(pid, signal.SIGCONT)
        return True
    except (psutil.NoSuchProcess, psutil.AccessDenied, psutil.ZombieProcess, ProcessLookupError):
        return False


def set_priority(pid: int, priority_class: str) -> bool:
    try:
        process = psutil.Process(pid)
        priority_map = {
            "low": psutil.LOW_PRIORITY_CLASS,
            "normal": psutil.NORMAL_PRIORITY_CLASS,
            "high": psutil.HIGH_PRIORITY_CLASS,
            "realtime": psutil.REALTIME_PRIORITY_CLASS,
        }
        if os.name == "nt":
            value = priority_map.get(priority_class.lower())
            if value is None:
                return False
            process.nice(value)
            return True

        nice_value = {
            "low": 10,
            "normal": 0,
            "high": -5,
            "realtime": -20,
        }.get(priority_class.lower(), 0)
        os.nice(nice_value)
        return True
    except (psutil.NoSuchProcess, psutil.AccessDenied, psutil.ZombieProcess, PermissionError, OSError):
        return False
