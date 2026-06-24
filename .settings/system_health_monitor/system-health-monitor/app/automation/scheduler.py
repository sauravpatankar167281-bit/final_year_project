from __future__ import annotations

import logging
from typing import Optional

from apscheduler.schedulers.background import BackgroundScheduler

from app.automation.tasks import auto_cleanup, run_health_check

logger = logging.getLogger(__name__)

_scheduler: Optional[BackgroundScheduler] = None


def setup_scheduler(config: dict) -> BackgroundScheduler:
    global _scheduler
    if _scheduler is not None:
        return _scheduler

    _scheduler = BackgroundScheduler()

    check_interval = int(config.get("monitoring", {}).get("cpu_interval_sec", 60))
    _scheduler.add_job(run_health_check, "interval", seconds=check_interval, id="health_check")

    cleanup_hour = int(config.get("automation", {}).get("temp_cleanup_hour", 2))
    _scheduler.add_job(auto_cleanup, "cron", hour=cleanup_hour, minute=0, id="temp_cleanup")

    report_hour = int(config.get("automation", {}).get("daily_report_hour", 20))
    _scheduler.add_job(lambda: logger.info("Daily report placeholder"), "cron", hour=report_hour, minute=0, id="daily_report")

    return _scheduler


def start_scheduler() -> None:
    global _scheduler
    if _scheduler is not None and not _scheduler.running:
        _scheduler.start()


def shutdown_scheduler() -> None:
    global _scheduler
    if _scheduler is not None:
        _scheduler.shutdown()
        _scheduler = None
