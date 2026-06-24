from __future__ import annotations

from typing import Optional

import requests


class WebhookSender:
    @staticmethod
    def send(url: str, message: str, title: Optional[str] = None, platform: Optional[str] = None) -> None:
        platform_name = (platform or "discord").lower()
        if "discord" in url.lower() or platform_name == "discord":
            payload = {"content": message}
            if title:
                payload = {"embeds": [{"title": title, "description": message}]}
        else:
            payload = {"text": f"{title}: {message}" if title else message}

        response = requests.post(url, json=payload, timeout=15)
        response.raise_for_status()
