# FLIGHT ANOMALY RADAR — COMPREHENSIVE PROJECT AUDIT
**Project Name:** Real-Time Aircraft Tracking and Flight Anomaly Detection System  
**Organization:** Geethanjali College of Engineering and Technology (Aerospace Club Selection)  
**Lead Developer:** Second-Year Electrical Engineering Student  
**Audit Date:** November 2026  
**Auditor:** Senior Aerospace Systems & Full-Stack Software Architect  

---

## 1. Existing Project Structure

The project workspace is organized into two main directories: `backend` and `frontend`.

```
flight-anomaly-radar-1/
├── backend/
│   ├── main.py               # Single monolithic FastAPI application (192 lines, 6.7 KB)
│   ├── requirements.txt      # Minimal Python package requirements (3 lines)
│   ├── run_backend.bat       # Windows batch script to launch Uvicorn
│   └── __pycache__/          # Python bytecode cache
└── frontend/
    ├── index.html            # Main HTML UI structure (195 lines, 6.7 KB)
    ├── style.css             # Dark aerospace surveillance styling (572 lines, 9.0 KB)
    └── app.js                # Frontend client logic & simulation engine (599 lines, 20.0 KB)
```

---

## 2. Working Components Identified

1. **FastAPI ASGI Backend Initialization:**
   - `backend/main.py` correctly instantiates `FastAPI(title="Flight Anomaly Radar API")`.
   - `CORSMiddleware` is configured to allow cross-origin requests from frontend hosts (e.g. `127.0.0.1`, `localhost`, Live Server).
   - Root endpoint `GET /` responds with system status and bounding box metadata.

2. **Live ADS-B Telemetry Fetching from OpenSky Network:**
   - The `/flights` endpoint queries the OpenSky Network REST API (`https://opensky-network.org/api/states/all`) restricted to the Indian Subcontinent Bounding Box (`6.5°N - 37.5°N, 68.0°E - 97.5°E`).
   - Verified live in audit: Fetched **274 live airborne aircraft** across Indian airspace in real-time.
   - Implements unit conversion from SI units (meters, m/s) to standard aviation units (feet, knots, ft/min).

3. **Baseline Anomaly Heuristics:**
   - Implements an initial 4-rule safety envelope check:
     - Rapid descent rate ($< -3,500\text{ ft/min}$)
     - Extreme high climb rate ($> +4,200\text{ ft/min}$ above $10,000\text{ ft}$)
     - High-altitude stall risk ($> 26,000\text{ ft}$ and $< 180\text{ kts}$)
     - Overspeed condition ($> 585\text{ kts}$ cruise or $> 310\text{ kts}$ below $10,000\text{ ft}$)
   - Assigns a numeric risk score ($0$ to $100$) and status (`NORMAL`, `MEDIUM`, `HIGH`).

4. **Frontend UI & Interactive Radar Map:**
   - Highly polished dark aviation operations center theme (deep navy `#070d18`, dark panels `#101b2b`, subtle cyan `#00d9ff`, warning amber `#ffb547`, alert red `#ff5364`).
   - Interactive Leaflet map initialized over the Indian subcontinent (`[22.5°N, 79.0°E]`, zoom 5).
   - Custom dynamic chevron aircraft icons rotated to match aircraft true heading ($\theta$).
   - Real-time flight roster table with search filtering by Callsign or ICAO24 hex code.
   - Interactive aircraft selection updating telemetry cards (Altitude, Ground Speed, Heading, Vertical Speed, Risk Score).

5. **Client-side Demonstration Mode:**
   - `app.js` contains a built-in offline simulation mode with 12 Indian major airports (Delhi, Mumbai, Bengaluru, Hyderabad, Chennai, Kolkata, Ahmedabad, etc.) and kinematic motion steps.

---

## 3. Incomplete Components & Architectural Gaps

1. **No Database Persistence:**
   - There are currently **no SQLite database files, models, or tables**.
   - Flight trajectory points, anomaly incidents, and user settings are stored only in volatile memory.
   - When the browser or backend restarts, all tracking history is completely lost.

2. **Missing Required API Endpoints:**
   - The master specification requires:
     - `GET /health` (System status, data provider health, database integrity, timestamp sync)
     - `GET /flights` (Enhanced with filtering, search, sorting)
     - `GET /aircraft/{icao24}` (Detailed aircraft profile and latest state)
     - `GET /aircraft/{icao24}/track` (Historical trajectory coordinates with timestamps)
     - `GET /anomalies` (Active and historical anomaly incident log with review priority and acknowledgment status)
     - `GET /settings` and `POST /settings` (Configurable polling interval, anomaly thresholds, demo mode switch)
     - `WebSocket /ws` (Real-time telemetry and alert streaming to frontend clients)
   - Currently, only `GET /` and `GET /flights` exist.

3. **Monolithic Architecture in `backend/main.py`:**
   - All logic (API routes, external HTTP requests, unit conversions, heuristic analysis, in-memory caching) is crowded into a single 192-line file.
   - No separation between services, repositories, schemas, and routes.

4. **Frontend View Structure:**
   - The existing frontend is a single-page dashboard. The project requirements demand 6 distinct operational views:
     - **Page 1 — Main Radar Dashboard:** Map, live markers, aircraft search, telemetry drawer, alert feed.
     - **Page 2 — Aircraft Details:** Complete transponder metadata, altitude/speed stats, track status.
     - **Page 3 — Flight Path Analysis:** Actual trajectory vs. reference airway route, cross-track deviation, Chart.js telemetry profiles.
     - **Page 4 — Anomaly Monitor:** Filterable anomaly log, review priority, operator acknowledgment actions.
     - **Page 5 — System Status:** Backend health, provider latency, database records count, data freshness.
     - **Page 6 — Settings:** Polling interval slider, safety envelope thresholds, simulation/live toggle.

5. **Disconnected Simulation Mode:**
   - The simulation mode runs exclusively in the browser using client-side JavaScript math.
   - The backend is bypassed during simulation, meaning backend anomaly detection, database recording, and API endpoints receive zero data during demonstrations.
   - A true backend-driven Demo Provider is needed so that the entire aerospace application operates identically in both Live and Demo modes.

6. **Reference Flight Route Comparison:**
   - No reference flight route database exists.
   - Trajectory comparison (actual ADS-B track vs. intended airway corridor) is missing.

---

## 4. Errors & Vulnerabilities Discovered

1. **False-Positive Stall Hazard on Missing Velocity Telemetry:**
   - In `backend/main.py`: `vel_mps = s[9] or 0.0`.
   - When OpenSky returns `None` for velocity (or ground radar transmits a transponder test signal at FL340 with missing velocity), the code defaults velocity to `0.0 kts`.
   - This immediately triggers rule #3: *"High-altitude low speed stall hazard (0 kts at 34,000 ft)"* with a risk score of 60 (`HIGH`).
   - **Root Cause:** The code does not distinguish between **missing sensor data** and **abnormal aircraft behavior**.
   - **Fix:** Telemetry validation must treat `None` as `N/A` or flag as a "Data Quality Warning" rather than diagnosing a dangerous aerodynamic stall.

2. **Previous ASGI Application Import Errors:**
   - The student encountered ASGI import errors because `run_backend.bat` ran `python -m uvicorn main:app` without enforcing the working directory to `backend/`.
   - If executed from the parent folder or desktop, Python cannot find `main.py` in `sys.path`.

3. **Fragile Rate-Limit Failure Response:**
   - If OpenSky returns HTTP 429 (Rate Limit Exceeded) or network drops, `backend/main.py` catches the exception and returns a JSON object with `"error": str(e)`.
   - However, the HTTP response status code is still `200 OK`, and the payload schema changes arbitrarily, causing frontend parsing exceptions in `app.js`.

4. **Unbounded Polyline Track Accumulation:**
   - In `app.js`, `flightTracks` is maintained in a JavaScript `Map`. While individual tracks cap at 40 points, keys for aircraft that have left the airspace are never pruned, causing gradual browser memory leakage during long surveillance sessions.

---

## 5. Dependency Audit

### Installed in Python Environment:
- Python 3.15.2
- `fastapi` 0.162.0
- `uvicorn` 0.54.0
- `requests` 2.34.2
- `pydantic` 2.14.2
- `sqlite3` 3.53.4 (Standard Library)

### Missing Dependencies to Add:
- `pytest` (for automated unit and integration testing)
- `httpx` (for FastAPI `TestClient` endpoint verification)
- `websockets` (for FastAPI WebSocket streaming support)
- `Chart.js` (for frontend trajectory and telemetry profiling)

### Host Environment Note:
- Node.js and npm are **not installed** on this machine.
- Keeping the frontend as pure, zero-build modern HTML5/CSS3/JavaScript (with local Leaflet and Chart.js libraries) is the optimal architectural choice. It guarantees that the application runs anywhere on any Windows 10/11 laptop directly from a USB pendrive without needing Node or build tools.

---

## 6. Proposed Target Architecture

To preserve existing working code while fulfilling all aerospace requirements, we adopt the following clean, modular structure:

```
flight-anomaly-radar-1/
├── PROJECT_AUDIT.md
├── requirements.txt            # Root dependencies for Windows setup
├── .env.example                # Sample environment configuration
├── setup.bat                   # Automated Windows environment installer
├── start.bat                   # 1-click launcher (backend + Chrome UI)
├── stop.bat                    # Clean shutdown script
│
├── backend/
│   ├── run_backend.bat
│   ├── app/
│   │   ├── __init__.py
│   │   ├── main.py             # FastAPI app factory, CORS, static file mounting, lifespan
│   │   ├── config.py           # Configuration settings, bounding boxes, thresholds
│   │   ├── api/
│   │   │   ├── __init__.py
│   │   │   ├── routes/
│   │   │   │   ├── __init__.py
│   │   │   │   ├── health.py   # GET /health
│   │   │   │   ├── flights.py  # GET /flights
│   │   │   │   ├── aircraft.py # GET /aircraft/{icao24}, GET /aircraft/{icao24}/track
│   │   │   │   ├── anomalies.py# GET /anomalies, POST /anomalies/{id}/acknowledge
│   │   │   │   ├── settings.py # GET /settings, POST /settings
│   │   │   │   └── ws.py       # WebSocket /ws
│   │   ├── services/
│   │   │   ├── __init__.py
│   │   │   ├── flight_data_service.py # Provider manager & coordinator
│   │   │   ├── providers/
│   │   │   │   ├── __init__.py
│   │   │   │   ├── base.py     # Abstract FlightDataProvider interface
│   │   │   │   ├── opensky.py  # OpenSky Network live ADS-B provider
│   │   │   │   └── demo.py     # Realistic aerospace kinematic simulation provider
│   │   │   ├── anomaly_service.py     # Multi-point explainable anomaly engine
│   │   │   ├── tracking_service.py    # Trajectory recorder & reference route comparator
│   │   │   └── reference_routes.py    # Known Indian airway corridors (DEL-BOM, BLR-DEL, etc.)
│   │   ├── database/
│   │   │   ├── __init__.py
│   │   │   ├── connection.py   # SQLite connection manager
│   │   │   ├── models.py       # SQL schemas: aircraft_snapshots, anomaly_records, settings
│   │   │   └── repository.py   # Query functions & 24-hr data retention pruner
│   │   ├── schemas/
│   │   │   ├── __init__.py
│   │   │   ├── flight.py       # Pydantic models for FlightState, FlightListResponse
│   │   │   ├── aircraft.py     # AircraftDetail, TrajectoryPoint, RouteComparison
│   │   │   ├── anomaly.py      # AnomalyRecord, AnomalyAckRequest
│   │   │   └── settings.py     # SettingsPayload
│   │   └── utils/
│   │       ├── __init__.py
│   │       ├── geo.py          # Haversine distance, cross-track error, bearing math
│   │       └── conversions.py  # SI to aviation unit conversions & safe null handling
│   ├── data/
│   │   └── radar.db            # Local SQLite database (auto-initialized)
│   └── tests/
│       ├── __init__.py
│       ├── conftest.py
│       ├── test_geo.py         # Test Haversine & cross-track calculations
│       ├── test_anomalies.py   # Test safety envelope & sensor glitch suppression
│       ├── test_database.py    # Test SQLite CRUD and retention pruning
│       ├── test_providers.py   # Test OpenSky fallback & Demo simulation
│       └── test_api.py         # Test all FastAPI REST & WS endpoints
│
└── frontend/
    ├── index.html              # Multi-page operational navigation shell
    ├── style.css               # Polished aerospace UI styling with view containers
    ├── app.js                  # Central frontend controller & view router
    ├── js/
    │   ├── api.js              # REST & WebSocket communication layer
    │   ├── map.js              # Leaflet map manager, aircraft chevrons, trail polylines
    │   ├── charts.js           # Chart.js telemetry charts (altitude & speed vs time)
    │   └── views/
    │       ├── radar_view.js       # Page 1: Main Radar Dashboard
    │       ├── aircraft_view.js    # Page 2: Aircraft Detailed Telemetry
    │       ├── trajectory_view.js  # Page 3: Flight Path & Reference Airway Analysis
    │       ├── anomaly_view.js     # Page 4: Anomaly Incident Log & Triage
    │       ├── status_view.js      # Page 5: System Health & Provider Diagnostics
    │       └── settings_view.js    # Page 6: Thresholds & Mode Settings
    └── lib/
        ├── leaflet/            # Local Leaflet fallback
        └── chart.min.js        # Local Chart.js fallback (offline capability)
```

---

## 7. Development Sequence (Phase 2 to 6)

1. **Step 1: Install Missing Packages & Test Harness**
   - Install `pytest`, `httpx`, and `websockets` in the Python environment.
   - Verify that test runners operate cleanly.

2. **Step 2: Core Utilities, Mathematical Formulas & Unit Conversions**
   - Create `geo.py` (Haversine distance, bearing, cross-track error).
   - Create `conversions.py` (proper unit conversions with robust `None` checking to eliminate false-positive stall hazards).

3. **Step 3: Database Persistence Layer (SQLite)**
   - Create SQLite connection and tables (`aircraft_snapshots`, `anomaly_records`, `system_settings`).
   - Implement retention cleanup (automatically prunes snapshots older than 24 hours).

4. **Step 4: Data Provider Abstraction & Realistic Demo Provider**
   - Create `FlightDataProvider` abstract base class.
   - Refactor `OpenSkyProvider` with resilient caching, rate-limit defense, and token support.
   - Implement backend `DemoProvider` generating realistic flights across Indian domestic waypoints.

5. **Step 5: Modular Anomaly Engine & Trajectory Tracking Service**
   - Implement multi-point trajectory evaluation (rate of descent, stall hazard, overspeed, sudden turn, stale data).
   - Add reference airway corridor comparison (cross-track deviation calculation).

6. **Step 6: FastAPI Modular Routes & ASGI Application**
   - Implement `/health`, `/flights`, `/aircraft/{icao24}`, `/aircraft/{icao24}/track`, `/anomalies`, `/settings`, and `/ws`.
   - Mount frontend static directory so FastAPI serves the entire application at `http://127.0.0.1:8000/`.

7. **Step 7: Frontend Multi-Page Expansion & Chart.js Integration**
   - Expand `frontend/index.html` with navigation tabs for all 6 operational views.
   - Implement Chart.js telemetry charts for flight altitude and speed profiles over time.
   - Connect live WebSocket and REST endpoints with automatic reconnect.

8. **Step 8: Automated Testing & Verification**
   - Execute Pytest suite covering all routes, math, anomaly rules, and database operations.
   - Fix any failing test cases.

9. **Step 9: Windows Portability & Pendrive Scripts**
   - Create `setup.bat`, `start.bat`, and `stop.bat`.
   - Verify standalone operation from desktop or pendrive.

10. **Step 10: Technical Documentation**
    - Generate all 8 comprehensive engineering documentation guides.
