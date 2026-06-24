from __future__ import annotations

import os
from datetime import datetime, timedelta
from typing import Any, Dict, List, Optional

import yaml
from fastapi import FastAPI, Header, HTTPException, Query
from pydantic import BaseModel

from app.database.db_manager import DBManager
from app.monitors.cpu import CPUMonitor
from app.monitors.disk import DiskMonitor
from app.monitors.memory import MemoryMonitor
from app.monitors.network import NetworkMonitor
from app.process_manager.process_ops import kill_process, list_processes

app = FastAPI(title="System Health Monitor API")


class AlertRule(BaseModel):
    name: str
    threshold: float
    enabled: bool = True


class AlertTestRequest(BaseModel):
    message: str = "Test alert from API"


class MetricsResponse(BaseModel):
    cpu: Dict[str, Any]
    memory: Dict[str, Any]
    disk: Dict[str, Any]
    network: Dict[str, Any]


def _load_alert_rules() -> List[Dict[str, Any]]:
    path = "config/alerts.yaml"
    if not os.path.exists(path):
        return [
            {"name": "CPU", "threshold": 80.0, "enabled": True},
            {"name": "Memory", "threshold": 85.0, "enabled": True},
        ]
    with open(path, "r", encoding="utf-8") as handle:
        data = yaml.safe_load(handle) or {}
    return list(data.get("rules", []))


def _api_key_ok(x_api_key: Optional[str]) -> bool:
    expected = os.getenv("API_KEY")
    return expected in (None, "") or x_api_key == expected


@app.get("/health", tags=["system"])
def health() -> Dict[str, str]:
    return {"status": "ok"}


@app.get("/metrics", response_model=MetricsResponse, tags=["metrics"])
def get_metrics(x_api_key: Optional[str] = Header(default=None)) -> Dict[str, Any]:
    if not _api_key_ok(x_api_key):
        raise HTTPException(status_code=401, detail="Invalid API key")

    return {
        "cpu": {"usage": CPUMonitor.get_overall_usage(), "cores": CPUMonitor.get_usage_per_core()},
        "memory": MemoryMonitor.get_virtual_memory(),
        "disk": DiskMonitor.get_disk_usage(),
        "network": NetworkMonitor.get_current_bandwidth(),
    }


@app.get("/metrics/history", tags=["metrics"])
def get_metric_history(metric: str = Query("cpu"), hours: int = Query(24), x_api_key: Optional[str] = Header(default=None)) -> List[Dict[str, Any]]:
    if not _api_key_ok(x_api_key):
        raise HTTPException(status_code=401, detail="Invalid API key")

    db = DBManager("system_health_monitor.db")
    try:
        start_time = datetime.utcnow() - timedelta(hours=hours)
        return db.get_metrics(metric, start_time=start_time, limit=200)
    finally:
        db.close()


@app.get("/processes", tags=["processes"])
def get_processes(x_api_key: Optional[str] = Header(default=None)) -> List[Dict[str, Any]]:
    if not _api_key_ok(x_api_key):
        raise HTTPException(status_code=401, detail="Invalid API key")
    return list_processes(limit=25)


@app.post("/process/{pid}/kill", tags=["processes"])
def kill_process_endpoint(pid: int, x_api_key: Optional[str] = Header(default=None)) -> Dict[str, Any]:
    if not _api_key_ok(x_api_key):
        raise HTTPException(status_code=401, detail="Invalid API key")
    return {"ok": kill_process(pid)}


@app.get("/alerts/rules", tags=["alerts"])
def get_alert_rules(x_api_key: Optional[str] = Header(default=None)) -> List[Dict[str, Any]]:
    if not _api_key_ok(x_api_key):
        raise HTTPException(status_code=401, detail="Invalid API key")
    return _load_alert_rules()


@app.post("/alerts/test", tags=["alerts"])
def test_alert(payload: AlertTestRequest, x_api_key: Optional[str] = Header(default=None)) -> Dict[str, Any]:
    if not _api_key_ok(x_api_key):
        raise HTTPException(status_code=401, detail="Invalid API key")
    return {"ok": True, "message": payload.message}
