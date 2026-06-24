from __future__ import annotations

import threading
import time
from typing import Any

import customtkinter as ctk

from app.monitors.cpu import CPUMonitor
from app.monitors.disk import DiskMonitor
from app.monitors.memory import MemoryMonitor
from app.monitors.network import NetworkMonitor
from app.process_manager.process_ops import list_processes
from app.storage_analyzer import find_large_files
from app.ui.widgets import CircularGauge, HistoryPlot, LedIndicator


ctk.set_appearance_mode("dark")
ctk.set_default_color_theme("blue")


class HealthMonitorApp(ctk.CTk):
    def __init__(self) -> None:
        super().__init__()
        self.title("System Health Monitor")
        self.geometry("1200x780")
        self.minsize(1100, 700)

        self.grid_columnconfigure(0, weight=1)
        self.grid_rowconfigure(0, weight=1)

        self.sidebar = ctk.CTkFrame(self, width=280)
        self.sidebar.grid(row=0, column=0, sticky="nsew", padx=10, pady=10)
        self.sidebar.grid_columnconfigure(0, weight=1)

        ctk.CTkLabel(self.sidebar, text="System Health", font=("Segoe UI", 18, "bold")).grid(row=0, column=0, padx=10, pady=(10, 6))
        self.status_led = LedIndicator(self.sidebar, text="Live", color="green")
        self.status_led.grid(row=1, column=0, padx=10, pady=(0, 10), sticky="w")

        self.cpu_gauge = CircularGauge(self.sidebar, value=0)
        self.cpu_gauge.grid(row=2, column=0, padx=10, pady=6)
        ctk.CTkLabel(self.sidebar, text="CPU %", font=("Segoe UI", 12)).grid(row=3, column=0)

        self.ram_gauge = CircularGauge(self.sidebar, value=0)
        self.ram_gauge.grid(row=4, column=0, padx=10, pady=6)
        ctk.CTkLabel(self.sidebar, text="RAM %", font=("Segoe UI", 12)).grid(row=5, column=0)

        self.disk_gauge = CircularGauge(self.sidebar, value=0)
        self.disk_gauge.grid(row=6, column=0, padx=10, pady=6)
        ctk.CTkLabel(self.sidebar, text="Disk %", font=("Segoe UI", 12)).grid(row=7, column=0)

        self.theme_toggle = ctk.CTkSwitch(self.sidebar, text="Dark mode", command=self._toggle_theme)
        self.theme_toggle.grid(row=8, column=0, padx=10, pady=(20, 10))

        self.main = ctk.CTkFrame(self)
        self.main.grid(row=0, column=1, sticky="nsew", padx=10, pady=10)
        self.main.grid_columnconfigure(0, weight=1)
        self.main.grid_rowconfigure(0, weight=1)

        self.tabs = ctk.CTkTabview(self.main)
        self.tabs.pack(fill="both", expand=True)
        self.tabs.add("Overview")
        self.tabs.add("Processes")
        self.tabs.add("Storage")

        self.overview_frame = self.tabs.tab("Overview")
        self.overview_frame.grid_columnconfigure(0, weight=1)
        self.overview_frame.grid_columnconfigure(1, weight=1)
        self.overview_frame.grid_rowconfigure(0, weight=1)

        self.live_cpu = HistoryPlot(self.overview_frame, title="CPU Usage")
        self.live_cpu.grid(row=0, column=0, padx=10, pady=10, sticky="nsew")
        self.live_ram = HistoryPlot(self.overview_frame, title="RAM Usage")
        self.live_ram.grid(row=0, column=1, padx=10, pady=10, sticky="nsew")

        self.process_frame = self.tabs.tab("Processes")
        self.process_text = ctk.CTkTextbox(self.process_frame, wrap="word")
        self.process_text.pack(fill="both", expand=True, padx=10, pady=10)

        self.storage_frame = self.tabs.tab("Storage")
        self.storage_text = ctk.CTkTextbox(self.storage_frame, wrap="word")
        self.storage_text.pack(fill="both", expand=True, padx=10, pady=10)

        self._stop_event = threading.Event()
        self._worker = threading.Thread(target=self._update_loop, daemon=True)
        self._worker.start()

        self.protocol("WM_DELETE_WINDOW", self.on_close)

    def _toggle_theme(self) -> None:
        mode = "dark" if self.theme_toggle.get() else "light"
        ctk.set_appearance_mode(mode)

    def run(self) -> None:
        self.mainloop()

    def _update_loop(self) -> None:
        history_cpu = []
        history_ram = []
        while not self._stop_event.is_set():
            cpu = CPUMonitor.get_overall_usage()
            ram = MemoryMonitor.get_virtual_memory().get("percent", 0.0)
            disk = DiskMonitor.get_disk_usage().get("percent", 0.0)

            history_cpu.append(cpu)
            history_ram.append(ram)
            history_cpu = history_cpu[-30:]
            history_ram = history_ram[-30:]

            self.cpu_gauge.draw(cpu)
            self.ram_gauge.draw(ram)
            self.disk_gauge.draw(disk)
            self.live_cpu.update(history_cpu)
            self.live_ram.update(history_ram)

            self.process_text.delete("1.0", "end")
            for item in list_processes(limit=8):
                self.process_text.insert("end", f"PID {item['pid']}  {item['name']}  CPU {item['cpu_percent']}%  RAM {item['memory_percent']}%\n")

            self.storage_text.delete("1.0", "end")
            for item in find_large_files(".", max_results=8):
                self.storage_text.insert("end", f"{item['path']}  {item['size_mb']} MB\n")

            time.sleep(1)

    def on_close(self) -> None:
        self._stop_event.set()
        self.destroy()


if __name__ == "__main__":
    app = HealthMonitorApp()
    app.mainloop()
