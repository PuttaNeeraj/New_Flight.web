# FLIGHT ANOMALY RADAR
### Real-Time Aircraft Tracking and Flight Anomaly Detection System

![System Status](https://img.shields.io/badge/System-Online-35e6a1)
![Python](https://img.shields.io/badge/Python-3.10%2B-blue)
![FastAPI](https://img.shields.io/badge/FastAPI-0.100%2B-00d9ff)
![Airspace](https://img.shields.io/badge/Airspace-Indian%20Subcontinent-orange)
![Tests](https://img.shields.io/badge/Tests-24%2F24%20Passing-brightgreen)

Developed as an aerospace surveillance and flight safety engineering application for the **Aeronautical & Aerospace Club Selection** at **Geethanjali College of Engineering and Technology (GCET)**.

---

## 1. Project Overview

**FLIGHT ANOMALY RADAR** is a desktop-compatible, full-stack aerospace surveillance application designed for real-time tracking of civil aircraft, historical trajectory recording, and explainable safety envelope anomaly detection across the Indian Subcontinent (`6.5°N - 37.5°N, 68.0°E - 97.5°E`).

The system ingests live ADS-B (Automatic Dependent Surveillance–Broadcast) transponder telemetry from the OpenSky Network, records time-series trajectory points in a local SQLite database, compares observed flight paths against published Indian airway corridors, and evaluates telemetry against aerodynamic and air traffic control operating envelopes.

---

## 2. Key Capabilities

- **Real-Time Airspace Radar:** Interactive Leaflet surveillance canvas with true heading-aligned aircraft chevrons and color-coded risk envelopes (Nominal Cyan-Green, Caution Amber, Alert Crimson).
- **Dual Operating Modes:**
  - **LIVE MODE:** Connects directly to the OpenSky Network official API with intelligent caching and HTTP 429 rate-limit defense.
  - **DEMO MODE:** A built-in offline kinematic flight simulation engine operating over major Indian airway corridors (Delhi, Mumbai, Bengaluru, Hyderabad, Kolkata, Chennai) with controlled fault injection scenarios for offline committee demonstrations.
- **Explainable Anomaly Detection:** Rules-based safety envelope engine monitoring rapid emergency descent rates, abnormal climbs, high-altitude stall hazards, $V_{MO}$ overspeed violations, abrupt heading divergences, stale telemetry dropouts, and published route cross-track deviations.
- **Reference Airway Corridor Comparison:** Real-time cross-track error calculation (in Nautical Miles) against published domestic airways (Q1/W13, W20, W41, W15, W17).
- **Telemetry Profiling:** Chart.js graphs visualizing barometric altitude and ground speed profiles over time.
- **Local SQLite Persistence:** Automatic logging of aircraft snapshots and anomaly audit records with built-in 24-hour retention pruning.
- **USB Pendrive Portability:** Zero external build dependencies (no Node.js or npm required). Works out of the box on Windows 10/11 with 1-click batch scripts.

---

## 3. Quick Start (Windows 10/11)

### First Time Setup
Double-click `setup.bat` or run:
```cmd
setup.bat
```
*This verifies Python, creates an isolated virtual environment (`.venv`), and installs all required dependencies (`FastAPI`, `Uvicorn`, `Requests`, `Pydantic`, `Pytest`, `HTTPX`, `WebSockets`).*

### Launch the Application
Double-click `start.bat` or run:
```cmd
start.bat
```
*This starts the FastAPI backend server on `http://127.0.0.1:8000` and automatically opens the user interface in Google Chrome.*

### Safe Shutdown
Double-click `stop.bat` to cleanly terminate backend processes and release network port 8000.

---

## 4. The 6 Operational Views

1. **Page 1 — Main Radar Dashboard:** Interactive geographical map, aircraft chevrons, KPI metrics, telemetry quick-panel, search filter, and real-time alert feed.
2. **Page 2 — Aircraft Details:** Complete engineering parameters (altitude, speed, heading, vertical rate, ICAO24, callsign, country) and logged position history table.
3. **Page 3 — Flight Path Analysis:** Observed trajectory vs. published airway corridor, cross-track error meter, and Chart.js altitude & speed profile charts.
4. **Page 4 — Anomaly Monitor:** Comprehensive safety envelope incident audit log with operator acknowledgment triage actions.
5. **Page 5 — System Status:** Backend health, data freshness latency gauge, SQLite storage statistics, and API health matrix.
6. **Page 6 — Settings:** Configuration panel for telemetry polling interval, LIVE/DEMO mode toggle, and adjustable anomaly thresholds.

---

## 5. Technology Stack

- **Backend:** Python 3.10+, FastAPI, Uvicorn, Pydantic, Requests, Starlette.
- **Frontend:** Pure HTML5, CSS3, Modern ES6 JavaScript, Leaflet 1.9.4, Chart.js 4.4.1.
- **Database:** SQLite 3 with Write-Ahead Logging (WAL) and indexed time-series tables.
- **Testing:** Pytest, HTTPX TestClient (24/24 automated tests passing).

---

## 6. Project Documentation Index

Detailed engineering documentation is available in the repository:
- 📖 [INSTALLATION.md](file:///c:/Users/PAVAN%20KUMAR/OneDrive/Documents/flight-anomaly-radar-1/INSTALLATION.md) — Comprehensive installation guide for Windows systems.
- 📖 [USER_GUIDE.md](file:///c:/Users/PAVAN%20KUMAR/OneDrive/Documents/flight-anomaly-radar-1/USER_GUIDE.md) — Operator walkthrough for radar surveillance and anomaly triage.
- 📖 [TECHNICAL_ARCHITECTURE.md](file:///c:/Users/PAVAN%20KUMAR/OneDrive/Documents/flight-anomaly-radar-1/TECHNICAL_ARCHITECTURE.md) — Backend services, schemas, and geodesy math.
- 📖 [API_DOCUMENTATION.md](file:///c:/Users/PAVAN%20KUMAR/OneDrive/Documents/flight-anomaly-radar-1/API_DOCUMENTATION.md) — REST & WebSocket endpoints reference with sample payloads.
- 📖 [ANOMALY_DETECTION_METHOD.md](file:///c:/Users/PAVAN%20KUMAR/OneDrive/Documents/flight-anomaly-radar-1/ANOMALY_DETECTION_METHOD.md) — Aerodynamic safety envelope rules and equations.
- 📖 [TEST_REPORT.md](file:///c:/Users/PAVAN%20KUMAR/OneDrive/Documents/flight-anomaly-radar-1/TEST_REPORT.md) — Automated Pytest verification results.
- 📖 [PORTABLE_DEPLOYMENT_GUIDE.md](file:///c:/Users/PAVAN%20KUMAR/OneDrive/Documents/flight-anomaly-radar-1/PORTABLE_DEPLOYMENT_GUIDE.md) — USB pendrive transfer and offline demo instructions.
