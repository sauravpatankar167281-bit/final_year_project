from __future__ import annotations

from contextlib import contextmanager
from datetime import datetime
from pathlib import Path
from typing import Any, Generator

from sqlalchemy import create_engine
from sqlalchemy.orm import Session, sessionmaker

from app.database.models import AlertLog, Base, CPULog, DiskLog, MemoryLog, NetworkLog

MODEL_REGISTRY = {
    "cpu": CPULog,
    "memory": MemoryLog,
    "disk": DiskLog,
    "network": NetworkLog,
    "alert": AlertLog,
    "cpu_log": CPULog,
    "memory_log": MemoryLog,
    "disk_log": DiskLog,
    "network_log": NetworkLog,
    "alert_log": AlertLog,
}


class DBManager:
    def __init__(self, db_path: str | Path = "system_health_monitor.db"):
        db_path = Path(db_path)
        db_path.parent.mkdir(parents=True, exist_ok=True)
        self.db_path = str(db_path)
        self.engine = create_engine(f"sqlite:///{self.db_path}", connect_args={"check_same_thread": False}, future=True)
        self.SessionLocal = sessionmaker(bind=self.engine, autoflush=False, autocommit=False, future=True)

    def init_db(self) -> None:
        Base.metadata.create_all(self.engine)

    def insert_metric(self, table_name: str, data: dict[str, Any]) -> int:
        model_class = self._resolve_model(table_name)
        with self.session_scope() as session:
            record = model_class(
                timestamp=data.get("timestamp") or datetime.utcnow(),
                value=float(data.get("value", 0.0)),
                extra=data.get("extra"),
            )
            if isinstance(record, AlertLog):
                record.level = str(data.get("level", "INFO"))
                record.message = str(data.get("message", ""))
            session.add(record)
            session.commit()
            session.refresh(record)
            return int(record.id)

    def get_metrics(
        self,
        table_name: str,
        start_time: datetime | None = None,
        end_time: datetime | None = None,
        limit: int | None = None,
    ) -> list[dict[str, Any]]:
        model_class = self._resolve_model(table_name)
        with self.session_scope() as session:
            query = session.query(model_class)
            if start_time is not None:
                query = query.filter(model_class.timestamp >= start_time)
            if end_time is not None:
                query = query.filter(model_class.timestamp <= end_time)
            if limit is not None:
                query = query.order_by(model_class.timestamp.desc()).limit(limit)
            else:
                query = query.order_by(model_class.timestamp.asc())

            records = query.all()
            return [self._serialize_record(item) for item in records]

    def close(self) -> None:
        self.engine.dispose()

    @contextmanager
    def session_scope(self) -> Generator[Session, None, None]:
        session = self.SessionLocal()
        try:
            yield session
            session.commit()
        except Exception:
            session.rollback()
            raise
        finally:
            session.close()

    def _resolve_model(self, table_name: str):
        key = table_name.lower().replace("-", "_")
        if key not in MODEL_REGISTRY:
            raise ValueError(f"Unsupported metric table: {table_name}")
        return MODEL_REGISTRY[key]

    @staticmethod
    def _serialize_record(record: Any) -> dict[str, Any]:
        return {
            "id": getattr(record, "id", None),
            "timestamp": getattr(record, "timestamp", None),
            "value": getattr(record, "value", None),
            "extra": getattr(record, "extra", None),
            **({"level": getattr(record, "level", None), "message": getattr(record, "message", None)} if hasattr(record, "level") else {}),
        }
