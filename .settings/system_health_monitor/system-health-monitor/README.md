# System Health Monitor

[![Python](https://img.shields.io/badge/Python-3.10%2B-blue.svg)](https://www.python.org/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

A Python-based system health monitoring application for real-time CPU, memory, disk, network, battery, GPU, and sensor tracking with AI-powered anomaly detection, alerts, automation, and reporting.

## Features

- Real-time resource monitoring
- AI-driven anomaly detection and forecasting
- Alerts via desktop notifications, email, and webhooks
- Process and storage analysis
- Network and device monitoring
- Automation and scheduled tasks
- CSV, PDF, and Excel reporting
- GUI and API modes

## Project Structure

```text
system-health-monitor/
├── app/
│   ├── main.py
│   ├── monitors/
│   ├── process_manager/
│   ├── storage_analyzer/
│   ├── network_monitor/
│   ├── analytics/
│   ├── alerts/
│   ├── automation/
│   ├── database/
│   ├── reports/
│   ├── api/
│   ├── ui/
│   └── utils/
├── config/
├── tests/
├── requirements.txt
└── README.md
```

## Architecture Overview

```text
+-------------------+      +-------------------+
|   GUI / CLI / API  | <--> |   Core Monitor     |
+-------------------+      +-------------------+
                                   |
                                   v
                         +-----------------------+
                         | Analytics & Alerts     |
                         +-----------------------+
                                   |
                                   v
                         +-----------------------+
                         | Reports / DB / Tasks   |
                         +-----------------------+
```

## Installation

1. Clone the repository:

```bash
git clone <repository-url>
cd system-health-monitor
```

2. Create and activate a virtual environment:

```bash
python -m venv .venv
.\.venv\Scripts\activate
```

3. Install dependencies:

```bash
pip install -r requirements.txt
```

## Running the Project

### GUI mode

```bash
python run.py
```

### API mode

```bash
uvicorn app.api.fastapi_app:app --reload
```

### Both modes

Run the main application and start the API server in separate terminals.

## Configuration

Edit the configuration files in the `config/` folder:

- `config/settings.yaml` for monitoring thresholds and intervals
- `config/alerts.yaml` for alert preferences and channels

Example:

```yaml
monitor_interval: 5
alert_thresholds:
  cpu: 85
  memory: 90
```

## Usage Notes

- Start the GUI for interactive monitoring.
- Use the API for integration with dashboards or automation tools.
- Configure alert channels before enabling notifications.

## Testing

Run test cases with:

```bash
pytest
```

## Screenshots

Placeholder screenshots:

- Dashboard overview
- Alert center
- Reports page
- API docs

## Contribution Guidelines

1. Fork the repository.
2. Create a feature branch.
3. Make your changes and add tests where possible.
4. Submit a pull request with a clear summary.

## License

This project is licensed under the MIT License.
