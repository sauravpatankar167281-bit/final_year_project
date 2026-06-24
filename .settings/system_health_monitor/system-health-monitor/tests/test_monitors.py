import pytest

from app.monitors.cpu import CPUMonitor
from app.monitors.memory import MemoryMonitor
from app.monitors.disk import DiskMonitor
from app.monitors.network import NetworkMonitor


class DummyFreq:
    current = 3200.0
    min = 2600.0
    max = 4200.0


class DummyVm:
    total = 16 * 1024**3
    available = 8 * 1024**3
    percent = 50.0
    used = 8 * 1024**3
    free = 8 * 1024**3


class DummySwap:
    total = 4 * 1024**3
    used = 1 * 1024**3
    free = 3 * 1024**3
    percent = 25.0


class DummyUsage:
    total = 100 * 1024**3
    used = 60 * 1024**3
    free = 40 * 1024**3
    percent = 60.0


class DummyIo:
    read_bytes = 100
    write_bytes = 200
    read_count = 10
    write_count = 20


@pytest.fixture
def mock_psutil(monkeypatch):
    import app.monitors.cpu as cpu_mod
    import app.monitors.memory as mem_mod
    import app.monitors.disk as disk_mod
    import app.monitors.network as net_mod

    class FakePsutil:
        @staticmethod
        def cpu_percent(percpu=False, interval=0.0):
            if percpu:
                return [30.0, 40.0]
            return 35.0

        @staticmethod
        def cpu_freq():
            return DummyFreq()

        @staticmethod
        def getloadavg():
            return (1.0, 2.0, 3.0)

        @staticmethod
        def virtual_memory():
            return DummyVm()

        @staticmethod
        def swap_memory():
            return DummySwap()

        @staticmethod
        def disk_usage(path="/"):
            return DummyUsage()

        @staticmethod
        def disk_io_counters():
            return DummyIo()

        @staticmethod
        def net_io_counters():
            return type("NetIo", (), {"bytes_sent": 100, "bytes_recv": 200, "packets_sent": 5, "packets_recv": 6})()

    monkeypatch.setattr(cpu_mod, "psutil", FakePsutil)
    monkeypatch.setattr(mem_mod, "psutil", FakePsutil)
    monkeypatch.setattr(disk_mod, "psutil", FakePsutil)
    monkeypatch.setattr(net_mod, "psutil", FakePsutil)


def test_cpu_monitor_methods(mock_psutil):
    assert CPUMonitor.get_overall_usage() == 35.0
    assert CPUMonitor.get_usage_per_core() == [30.0, 40.0]
    assert CPUMonitor.get_frequency() == {"current": 3200.0, "min": 2600.0, "max": 4200.0}
    assert CPUMonitor.get_load_avg() == {"1min": 1.0, "5min": 2.0, "15min": 3.0}


def test_memory_monitor_methods(mock_psutil):
    assert MemoryMonitor.get_virtual_memory()["percent"] == 50.0
    assert MemoryMonitor.get_swap_memory()["percent"] == 25.0


def test_disk_monitor_methods(mock_psutil):
    assert DiskMonitor.get_disk_usage()["percent"] == 60.0
    assert DiskMonitor.get_disk_io()["read_bytes"] == 100


def test_network_monitor_methods(mock_psutil):
    assert NetworkMonitor.get_io_counters()["bytes_sent"] == 100
    assert NetworkMonitor.get_current_bandwidth()["download_mbps"] >= 0
