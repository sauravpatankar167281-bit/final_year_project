from __future__ import annotations

import customtkinter as ctk


DEFAULT_FONT = ("Segoe UI", 12)
HEADING_FONT = ("Segoe UI", 16, "bold")


def setup_theme(mode: str = "dark") -> dict:
    ctk.set_appearance_mode(mode)

    palette = {
        "background": "#121212" if mode.lower() == "dark" else "#f5f7fb",
        "foreground": "#e5e7eb" if mode.lower() == "dark" else "#1f2937",
        "accent": "#1f6feb",
        "muted": "#9ca3af",
        "panel": "#1f2937" if mode.lower() == "dark" else "#ffffff",
    }

    ctk.set_default_color_theme("blue")
    return {
        "mode": mode,
        "palette": palette,
        "fonts": {"default": DEFAULT_FONT, "heading": HEADING_FONT},
    }
