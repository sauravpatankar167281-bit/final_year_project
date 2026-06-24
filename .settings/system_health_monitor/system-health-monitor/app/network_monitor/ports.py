from __future__ import annotations

import socket
from typing import Dict, List

import psutil


def get_open_ports() -> List[Dict[str, object]]:
    ports = []
    try:
        for conn in psutil.net_connections(kind="inet"):
            if getattr(conn, "status", None) != "LISTEN":
                continue
            pid = conn.pid
            process_name = "unknown"
            try:
                if pid is not None:
                    process_name = psutil.Process(pid).name()
            except (psutil.NoSuchProcess, psutil.AccessDenied, psutil.ZombieProcess):
                process_name = "unknown"

            ports.append(
                {
                    "port": conn.laddr.port if conn.laddr else None,
                    "protocol": "tcp" if conn.type == socket.SOCK_STREAM else "udp",
                    "pid": pid,
                    "process_name": process_name,
                }
            )
    except Exception:
        return []
    return ports
