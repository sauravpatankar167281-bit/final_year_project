from __future__ import annotations

from typing import Dict, Optional

try:
    import pynvml
    from pynvml import NVMLError
except Exception:
    pynvml = None
    NVMLError = Exception


class GPUMonitor:
    _initialized = False

    @classmethod
    def _init_nvml(cls) -> bool:
        if cls._initialized:
            return pynvml is not None
        if pynvml is None:
            cls._initialized = True
            return False
        try:
            pynvml.nvmlInit()
            cls._initialized = True
            return True
        except Exception:
            cls._initialized = True
            return False

    @classmethod
    def get_gpu_count(cls) -> int:
        if not cls._init_nvml():
            return 0
        try:
            return int(pynvml.nvmlDeviceGetCount())
        except Exception:
            return 0

    @classmethod
    def get_gpu_utilization(cls, gpu_index: int = 0) -> Dict[str, Optional[float]]:
        if not cls._init_nvml():
            return {}
        try:
            handle = pynvml.nvmlDeviceGetHandleByIndex(gpu_index)
            util = pynvml.nvmlDeviceGetUtilizationRates(handle)
            mem = pynvml.nvmlDeviceGetMemoryInfo(handle)
            return {
                "gpu_util": round(getattr(util, "gpu", 0), 2),
                "memory_util": round(getattr(util, "memory", 0), 2),
                "memory_used_mb": round(mem.used / (1024 ** 2), 2),
                "memory_total_mb": round(mem.total / (1024 ** 2), 2),
            }
        except Exception:
            return {}

    @classmethod
    def get_gpu_temperature(cls, gpu_index: int = 0) -> Optional[float]:
        if not cls._init_nvml():
            return None
        try:
            handle = pynvml.nvmlDeviceGetHandleByIndex(gpu_index)
            temp = pynvml.nvmlDeviceGetTemperature(handle, pynvml.NVML_TEMPERATURE_GPU)
            return round(float(temp), 2)
        except Exception:
            return None
