from __future__ import annotations

import os
import platform

from plyer import notification


class DesktopNotifier:
    @staticmethod
    def notify(title: str, message: str, timeout: int = 5) -> None:
        notification.notify(title=title, message=message, timeout=timeout)


class SoundAlert:
    @staticmethod
    def beep() -> None:
        if platform.system().lower() == "windows":
            try:
                import winsound

                winsound.Beep(1000, 200)
            except Exception:
                print("\a")
        else:
            print("\a")
