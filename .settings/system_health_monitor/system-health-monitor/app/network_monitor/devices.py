from __future__ import annotations

import os
import platform
import subprocess
from typing import Dict, List


def scan_devices(ip_range: str = "192.168.1.0/24") -> List[Dict[str, str]]:
    try:
        import scapy.layers.l2 as scapy_l2
        import scapy.config

        ans, _ = scapy_l2.arping(ip_range, timeout=2, verbose=False)
        results = []
        for sent, received in ans:
            ip = received.psrc
            mac = received.hwsrc
            results.append({"ip": ip, "mac": mac, "hostname": ""})
        return results
    except Exception:
        pass

    try:
        if platform.system().lower() == "windows":
            result = subprocess.run(["arp", "-a"], capture_output=True, text=True, timeout=20)
            output = result.stdout
        else:
            result = subprocess.run(["arp", "-a"], capture_output=True, text=True, timeout=20)
            output = result.stdout

        devices = []
        for line in output.splitlines():
            if "at" in line.lower() and "on" in line.lower():
                parts = line.split()
                if len(parts) >= 4:
                    ip = parts[0]
                    mac = parts[2]
                    devices.append({"ip": ip, "mac": mac, "hostname": ""})
        return devices
    except Exception:
        return []
