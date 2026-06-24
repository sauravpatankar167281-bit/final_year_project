from __future__ import annotations

import logging
import os
import platform
import subprocess

from app.storage_analyzer.cleanup import clean_temp_files

logger = logging.getLogger(__name__)


def auto_cleanup() -> int:
    try:
        bytes_freed = clean_temp_files(dry_run=False)
        logger.info("Auto cleanup completed, bytes freed: %s", bytes_freed)
        return bytes_freed
    except Exception as exc:
        logger.exception("Auto cleanup failed: %s", exc)
        return 0


def restart_failed_service(service_name: str) -> bool:
    try:
        if platform.system().lower() == "windows":
            subprocess.run(["net", "stop", service_name], check=False)
            subprocess.run(["net", "start", service_name], check=False)
        else:
            subprocess.run(["sudo", "systemctl", "restart", service_name], check=False)
        logger.info("Restarted service: %s", service_name)
        return True
    except Exception as exc:
        logger.exception("Failed to restart service %s: %s", service_name, exc)
        return False


def run_health_check() -> None:
    try:
        logger.info("Running scheduled health check")
    except Exception as exc:
        logger.exception("Health check failed: %s", exc)
