import argparse
import threading
import time
from pathlib import Path

import yaml
import uvicorn


def load_config(path: str = "config/settings.yaml"):
    config_file = Path(path)
    if not config_file.exists():
        raise FileNotFoundError(f"Configuration file not found: {config_file}")

    with config_file.open("r", encoding="utf-8") as file:
        return yaml.safe_load(file) or {}


def start_api(host: str, port: int):
    uvicorn.run("app.api.fastapi_app:app", host=host, port=port, reload=False)


def main() -> None:
    parser = argparse.ArgumentParser(description="System Health Monitor")
    parser.add_argument("--mode", choices=["cli", "gui", "api", "both"], default="gui")
    parser.add_argument("--host", default="0.0.0.0")
    parser.add_argument("--port", type=int, default=8000)
    args = parser.parse_args()

    try:
        config = load_config()
    except FileNotFoundError as exc:
        print(f"Error: {exc}")
        return

    host = args.host or config.get("api", {}).get("host", "0.0.0.0")
    port = args.port or config.get("api", {}).get("port", 8000)

    if args.mode == "cli":
        try:
            from app.main import main_cli

            main_cli()
        except Exception as exc:
            print(f"Failed to run CLI: {exc}")
        return

    if args.mode in ("api", "both"):
        try:
            import app.api.fastapi_app  # noqa: F401
        except Exception as exc:
            print(f"Failed to import API app: {exc}")
            return

    if args.mode == "api":
        start_api(host, port)
        return

    if args.mode == "both":
        api_thread = threading.Thread(target=start_api, args=(host, port), daemon=True)
        api_thread.start()
        time.sleep(1)

    if args.mode in ("gui", "both"):
        try:
            from app.ui.main_window import HealthMonitorApp

            app = HealthMonitorApp()
            app.run()
        except Exception as exc:
            print(f"Failed to start GUI: {exc}")


if __name__ == "__main__":
    main()
