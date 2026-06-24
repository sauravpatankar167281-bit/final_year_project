from __future__ import annotations

from collections import deque
from typing import Deque, List

import numpy as np
from sklearn.ensemble import IsolationForest


def detect_anomalies(values: List[float]) -> List[float]:
    return [float(value) for value in values if value > 50]


class AnomalyDetector:
    def __init__(self, window_size: int = 100, contamination: float = 0.05) -> None:
        self.window_size = window_size
        self.contamination = contamination
        self.values: Deque[float] = deque(maxlen=window_size)
        self.model = None

    def add_metric(self, value: float) -> None:
        self.values.append(float(value))

    def train(self) -> None:
        if len(self.values) < 10:
            self.model = None
            return
        data = np.array(list(self.values), dtype=float).reshape(-1, 1)
        self.model = IsolationForest(contamination=self.contamination, random_state=42)
        self.model.fit(data)

    def predict(self, value: float) -> bool:
        if self.model is None:
            self.train()
        if self.model is None:
            return False
        prediction = self.model.predict(np.array([[value]]))
        return bool(prediction[0] == -1)
