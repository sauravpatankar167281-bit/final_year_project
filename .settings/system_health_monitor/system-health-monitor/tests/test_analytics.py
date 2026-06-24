import pytest

from app.analytics.anomaly_detection import detect_anomalies
from app.analytics.prediction import predict_trend
from app.analytics.recommendations import build_recommendations


def test_detect_anomalies_handles_input():
    values = [1.0, 2.0, 100.0, 2.5]
    result = detect_anomalies(values)
    assert isinstance(result, list)


def test_predict_trend_returns_prediction():
    result = predict_trend([1, 2, 3, 4])
    assert isinstance(result, dict)


def test_build_recommendations_returns_list():
    result = build_recommendations({"cpu": 90.0, "memory": 70.0})
    assert isinstance(result, list)
