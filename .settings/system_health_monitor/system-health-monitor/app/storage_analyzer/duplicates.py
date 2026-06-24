from __future__ import annotations

import hashlib
from pathlib import Path
from typing import Dict, List


class DuplicateFinder:
    @staticmethod
    def find_duplicates(directory: str = "/", min_size_mb: int = 1, max_file_size_mb: int = 1024) -> Dict[str, List[str]]:
        return find_duplicates(directory=directory, min_size_mb=min_size_mb, max_file_size_mb=max_file_size_mb)


def find_duplicates(directory: str = "/", min_size_mb: int = 1, max_file_size_mb: int = 1024) -> Dict[str, List[str]]:
    min_size_bytes = min_size_mb * 1024 * 1024
    max_size_bytes = max_file_size_mb * 1024 * 1024
    grouped: Dict[int, List[Path]] = {}

    try:
        root = Path(directory)
        for path in root.rglob("*"):
            try:
                if path.is_file():
                    size = path.stat().st_size
                    if size < min_size_bytes or size > max_size_bytes:
                        continue
                    grouped.setdefault(size, []).append(path)
            except (PermissionError, OSError):
                continue
    except Exception:
        return {}

    duplicates: Dict[str, List[str]] = {}
    for file_list in grouped.values():
        if len(file_list) < 2:
            continue

        hash_map: Dict[str, List[str]] = {}
        for path in file_list:
            try:
                digest = hashlib.md5()
                with path.open("rb") as handle:
                    for chunk in iter(lambda: handle.read(1024 * 1024), b""):
                        digest.update(chunk)
                hash_map.setdefault(digest.hexdigest(), []).append(str(path))
            except (PermissionError, OSError):
                continue

        for digest, paths in hash_map.items():
            if len(paths) > 1:
                duplicates[digest] = paths

    return duplicates
