from __future__ import annotations

import os
from pathlib import Path
from typing import Dict, List


class LargeFileFinder:
    @staticmethod
    def find_large_files(directory: str = "/", min_size_mb: int = 100, max_results: int = 20) -> List[Dict[str, object]]:
        return find_large_files(directory=directory, min_size_mb=min_size_mb, max_results=max_results)


def find_large_files(directory: str = "/", min_size_mb: int = 100, max_results: int = 20) -> List[Dict[str, object]]:
    min_size_bytes = min_size_mb * 1024 * 1024
    results = []

    try:
        root = Path(directory)
        for path in root.rglob("*"):
            try:
                if path.is_file():
                    size = path.stat().st_size
                    if size >= min_size_bytes:
                        results.append({"path": str(path), "size_mb": round(size / (1024 * 1024), 2)})
            except (PermissionError, OSError):
                continue
    except Exception:
        return []

    results.sort(key=lambda item: item["size_mb"], reverse=True)
    return results[:max_results]
