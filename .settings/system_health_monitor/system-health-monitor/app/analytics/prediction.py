from __future__ import annotations

from typing import Dict, List, Optional

import numpy as np
from sklearn.linear_model import LinearRegression


def predict_trend(values: List[float]) -> Dict[str, float]:
    return {"trend": float(sum(values) / len(values)) if values else 0.0}


class ResourcePredictor:
    def __init__(self) -> None:
        self.values: List[float] = []

    def update(self, value: float) -> None:
        self.values.append(float(value))

    def predict_next(self, steps: int = 5) -> Optional[List[float]]:
        if len(self.values) < 10:
            return None

        x = np.arange(len(self.values), dtype=float).reshape(-1, 1)
        y = np.array(self.values, dtype=float)
        model = LinearRegression()
        model.fit(x, y)

        future_indices = np.arange(len(self.values), len(self.values) + steps, dtype=float).reshape(-1, 1)
        predictions = model.predict(future_indices)
        return [round(float(v), 2) for v in predictions]
