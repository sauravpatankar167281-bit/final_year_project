import argparse
import sys
from pathlib import Path

import uvicorn
import yaml


def load_config(path: str = "config/settings.yaml"):
    config_file = Path(path)
    if not config_file.exists():
        raise FileNotFoundError(f"Configuration file not found: {config_file}")

    with config_file.open("r", encoding="utf-8") as file:
        return yaml.safe_load(file) or {}


def main_cli() -> None:
    try:
        config = load_config()
    except FileNotFoundError as exc:
        print(f"Error: {exc}")
        return

    print("System Health Monitor - CLI snapshot")
    print("Configuration loaded from config/settings.yaml")
    print(f"API host: {config.get('api', {}).get('host', '0.0.0.0')}")
    print(f"API port: {config.get('api', {}).get('port', 8000)}")


def main_gui() -> None:
    try:
        from app.ui.main_window import HealthMonitorApp

        app = HealthMonitorApp()
        app.run()
    except Exception as exc:
        print(f"Failed to start GUI: {exc}")


def main_api(host: str = "0.0.0.0", port: int = 8000) -> None:
    try:
        uvicorn.run("app.api.fastapi_app:app", host=host, port=port, reload=False)
    except Exception as exc:
        print(f"Failed to start API: {exc}")


def main() -> None:
    parser = argparse.ArgumentParser(description="Alternative System Health Monitor entry point")
    parser.add_argument("--mode", choices=["cli", "gui", "api"], default="cli")
    parser.add_argument("--host", default=None)
    parser.add_argument("--port", type=int, default=None)
    args = parser.parse_args(sys.argv[1:])

    try:
        config = load_config()
    except FileNotFoundError as exc:
        print(f"Error: {exc}")
        return

    host = args.host or config.get("api", {}).get("host", "0.0.0.0")
    port = args.port or config.get("api", {}).get("port", 8000)

    if args.mode == "cli":
        main_cli()
    elif args.mode == "gui":
        main_gui()
    else:
        main_api(host=host, port=port)


if __name__ == "__main__":
    main()
