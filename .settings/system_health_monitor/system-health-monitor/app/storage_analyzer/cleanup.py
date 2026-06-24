from __future__ import annotations

import os
import shutil
import tempfile
from pathlib import Path
from typing import Dict, List


class CleanupSuggestions:
    @staticmethod
    def suggest_temp_cleanup() -> List[Dict[str, object]]:
        return suggest_temp_cleanup()

    @staticmethod
    def clean_temp_files(dry_run: bool = True) -> int:
        return clean_temp_files(dry_run=dry_run)


def suggest_temp_cleanup() -> List[Dict[str, object]]:
    candidates = []
    temp_dir = Path(tempfile.gettempdir())
    if temp_dir.exists():
        candidates.append({"path": str(temp_dir), "reason": "system temporary directory"})

    common_paths = [
        Path.home() / "AppData" / "Local" / "Temp",
        Path.home() / ".cache",
        Path.home() / ".pip" / "cache",
        Path.home() / ".npm",
    ]

    for path in common_paths:
        if path.exists():
            candidates.append({"path": str(path), "reason": "common cache directory"})

    return candidates


def clean_temp_files(dry_run: bool = False) -> int:
    total_bytes = 0

    for entry in suggest_temp_cleanup():
        path = Path(entry["path"])
        if not path.exists():
            continue
        for file_path in path.rglob("*"):
            try:
                if file_path.is_file():
                    total_bytes += file_path.stat().st_size
                    if not dry_run:
                        file_path.unlink()
            except (PermissionError, OSError):
                continue

        if not dry_run and path.exists() and path.is_dir():
            try:
                shutil.rmtree(path)
            except (PermissionError, OSError):
                pass

    return total_bytes
