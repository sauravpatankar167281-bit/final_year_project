from __future__ import annotations

import math
from typing import Optional

import customtkinter as ctk
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.backends.backend_tkagg import FigureCanvasTkAgg


class CircularGauge(ctk.CTkCanvas):
    def __init__(self, master, value: float = 0.0, size: int = 160, **kwargs):
        super().__init__(master, width=size, height=size, highlightthickness=0, **kwargs)
        self.size = size
        self.value = value
        self.draw(value)

    def draw(self, value: float) -> None:
        self.delete("all")
        cx = cy = self.size / 2
        radius = self.size * 0.38
        start_angle = 135
        end_angle = 405
        span = end_angle - start_angle
        angle = start_angle + span * (value / 100.0)

        self.create_arc(cx - radius, cy - radius, cx + radius, cy + radius,
                        start=start_angle, extent=span, style="arc", width=8, outline="gray")
        self.create_arc(cx - radius, cy - radius, cx + radius, cy + radius,
                        start=start_angle, extent=angle - start_angle, style="arc", width=8, outline="#1f6feb")

        x = cx + math.cos(math.radians(angle)) * (radius - 8)
        y = cy - math.sin(math.radians(angle)) * (radius - 8)
        self.create_line(cx, cy, x, y, fill="#1f6feb", width=3)
        self.create_oval(cx - 6, cy - 6, cx + 6, cy + 6, fill="#1f6feb")


class LedIndicator(ctk.CTkFrame):
    def __init__(self, master, text: str = "Status", color: str = "red", **kwargs):
        super().__init__(master, **kwargs)
        self.text = text
        self.color = color
        self.label = ctk.CTkLabel(self, text=text)
        self.dot = ctk.CTkCanvas(self, width=18, height=18, highlightthickness=0)
        self.label.pack(side="left", padx=5)
        self.dot.pack(side="left")
        self.set_color(color)

    def set_color(self, color: str) -> None:
        self.color = color
        self.dot.delete("all")
        self.dot.create_oval(2, 2, 16, 16, fill=color, outline=color)


class HistoryPlot(ctk.CTkFrame):
    def __init__(self, master, title: str = "Live Plot", **kwargs):
        super().__init__(master, **kwargs)
        self.title = title
        self.figure, self.ax = plt.subplots(figsize=(4.5, 3), dpi=100)
        self.canvas = FigureCanvasTkAgg(self.figure, master=self)
        self.canvas.get_tk_widget().pack(fill="both", expand=True)
        self.ax.set_title(title)
        self.ax.set_xlabel("Time")
        self.ax.set_ylabel("Value")
        self.ax.grid(True, alpha=0.3)

    def update(self, values: list[float]) -> None:
        self.ax.cla()
        self.ax.plot(range(len(values)), values, color="#1f6feb")
        self.ax.set_title(self.title)
        self.ax.grid(True, alpha=0.3)
        self.canvas.draw_idle()
