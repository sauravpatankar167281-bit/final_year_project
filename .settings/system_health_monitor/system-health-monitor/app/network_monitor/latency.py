from __future__ import annotations

import os
import platform
import re
import subprocess
from typing import Dict


def ping_host(host: str = "8.8.8.8", count: int = 4, timeout: int = 2) -> Dict[str, float]:
    system = platform.system().lower()

    if system == "windows":
        cmd = ["ping", "-n", str(count), "-w", str(timeout * 1000), host]
    else:
        cmd = ["ping", "-c", str(count), "-W", str(timeout), host]

    result = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout * count + 5)
    if result.returncode != 0:
        raise RuntimeError(result.stderr or result.stdout or "Ping command failed")

    output = result.stdout + result.stderr

    avg_latency_ms = None
    packet_loss_percent = None

    if system == "windows":
        avg_match = re.search(r"Average\s*=\s+(\d+(?:\.\d+)?)ms", output)
        loss_match = re.search(r"Lost\s*=\s+(\d+)%", output)
        if avg_match:
            avg_latency_ms = float(avg_match.group(1))
        if loss_match:
            packet_loss_percent = float(loss_match.group(1))
    else:
        avg_match = re.search(r"avg\s+(\d+(?:\.\d+)?)\s*ms", output)
        loss_match = re.search(r"(\d+(?:\.\d+)?)% packet loss", output)
        if avg_match:
            avg_latency_ms = float(avg_match.group(1))
        if loss_match:
            packet_loss_percent = float(loss_match.group(1))

    jitter = 0.0
    if avg_latency_ms is None or packet_loss_percent is None:
        raise RuntimeError("Could not parse ping output")

    return {
        "avg_latency_ms": round(avg_latency_ms, 2),
        "packet_loss_percent": round(packet_loss_percent, 2),
        "jitter": round(jitter, 2),
    }
