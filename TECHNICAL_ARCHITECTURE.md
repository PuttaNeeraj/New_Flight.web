# TECHNICAL ARCHITECTURE
### Flight Anomaly Radar — System Engineering & Architectural Design

This document details the software architecture, data pipelines, mathematical formulas, and persistence models powering the **Flight Anomaly Radar** application.

---

## 1. High-Level Architecture Overview

```mermaid
flowchart TD
    subgraph Data_Sources ["Aviation Data Ingestion"]
        A1["OpenSky Network REST API (Live ADS-B)"]
        A2["Aerospace Kinematic Simulator (Demo Mode)"]
    end

    subgraph Backend_Core ["FastAPI Backend Services (Python)"]
        B1["FlightDataProvider Interface"]
        B2["FlightDataService Coordinator & Rate Limiter"]
        B3["TrackingService & Trajectory Buffer"]
        B4["AnomalyEngine (Rules & Thresholds)"]
        B5["ReferenceRoutes & Cross-Track Geodesy"]
    end

    subgraph Database_Layer ["Local Persistence (SQLite)"]
        C1[("aircraft_snapshots (Time-Series)")]
        C2[("anomaly_records (Audit Trail)")]
        C3["24-Hour Retention Pruner"]
    end

    subgraph API_Layer ["FastAPI Routes & ASGI Server"]
        D1["GET /health"]
        D2["GET /flights"]
        D3["GET /aircraft/{icao24}"]
        D4["GET /aircraft/{icao24}/track"]
        D5["GET /anomalies"]
        D6["GET, POST /settings"]
        D7["WebSocket /ws"]
    end

    subgraph Frontend_Client ["Zero-Build Browser Client"]
        E1["Leaflet 1.9.4 Radar Map Canvas"]
        E2["Chart.js 4.4.1 Telemetry Profiles"]
        E3["6 Operational Views (HTML5/CSS3/ES6)"]
    end

    A1 --> B1
    A2 --> B1
    B1 --> B2
    B2 --> B3
    B3 --> B4
    B3 --> B5
    B3 --> C1
    B4 --> C2
    C3 --> C1
    B2 --> API_Layer
    API_Layer <--> Frontend_Client
```

---

## 2. Backend Modular Structure

The backend follows clean separation of concerns:

```
backend/
├── app/
│   ├── main.py                  # ASGI factory, CORS, static mounting, lifespan management
│   ├── config.py                # Pydantic Settings, environment variables, safety thresholds
│   ├── api/
│   │   └── routes/              # Modular REST and WebSocket endpoints
│   │       ├── health.py        # /health diagnostic monitoring
│   │       ├── flights.py       # /flights telemetry queries with risk filtering
│   │       ├── aircraft.py      # /aircraft/{icao24} & /aircraft/{icao24}/track
│   │       ├── anomalies.py     # /anomalies incident audit and triage
│   │       ├── settings.py      # /settings runtime parameter updates
│   │       └── ws.py            # /ws real-time WebSocket push stream
│   ├── services/
│   │   ├── flight_data_service.py # Provider manager & coordinator
│   │   ├── tracking_service.py    # Trajectory buffer & DB synchronization
│   │   ├── anomaly_service.py     # Multi-point explainable anomaly engine
│   │   ├── reference_routes.py    # Indian airway corridors & waypoint comparator
│   │   └── providers/
│   │       ├── base.py          # Abstract FlightDataProvider base class
│   │       ├── opensky.py       # Resilient OpenSky Network client
│   │       └── demo.py          # Kinematic offline aerospace simulation
│   ├── database/
│   │   ├── connection.py        # SQLite connection pooling & WAL mode configuration
│   │   └── repository.py        # Batch inserts, queries, and retention pruning
│   ├── schemas/                 # Pydantic data validation & serialization schemas
│   └── utils/
│       ├── geo.py               # Great-circle Haversine, bearing, cross-track math
│       └── conversions.py       # ICAO unit conversions & null-safe parsers
├── data/
│   └── radar.db                 # Local SQLite database
└── tests/                       # Automated Pytest suite (24 tests)
```

---

## 3. Mathematical & Geodetic Algorithms

### 3.1 Great-Circle Distance (Haversine Formula)
To determine spherical distances between arbitrary geographic coordinates $(\phi_1, \lambda_1)$ and $(\phi_2, \lambda_2)$ without planar projection distortion:

$$\Delta\phi = \phi_2 - \phi_1, \quad \Delta\lambda = \lambda_2 - \lambda_1$$

$$a = \sin^2\left(\frac{\Delta\phi}{2}\right) + \cos(\phi_1)\cos(\phi_2)\sin^2\left(\frac{\Delta\lambda}{2}\right)$$

$$c = 2 \cdot \operatorname{atan2}\left(\sqrt{a}, \sqrt{1 - a}\right)$$

$$d = R_{\text{Earth}} \cdot c \quad \text{where } R_{\text{Earth}} = 6,371.0088\text{ km}$$

### 3.2 Forward Initial Azimuth (Bearing)
The initial true course heading $\theta$ from waypoint 1 to waypoint 2 is calculated by:

$$y = \sin(\Delta\lambda)\cos(\phi_2)$$

$$x = \cos(\phi_1)\sin(\phi_2) - \sin(\phi_1)\cos(\phi_2)\cos(\Delta\lambda)$$

$$\theta = \left(\operatorname{atan2}(y, x) \cdot \frac{180}{\pi} + 360\right) \bmod 360$$

### 3.3 Cross-Track Error Distance ($XTD$)
To determine whether an aircraft is straying from its intended airway corridor between start waypoint $A$ and end waypoint $B$:

$$\delta_{13} = \frac{d_{A \to \text{Aircraft}}}{R_{\text{Earth}}}$$

$$\theta_{13} = \text{bearing}(A \to \text{Aircraft}), \quad \theta_{12} = \text{bearing}(A \to B)$$

$$XTD = \arcsin\left(\sin(\delta_{13}) \cdot \sin(\theta_{13} - \theta_{12})\right) \cdot R_{\text{Earth}}$$

Positive $XTD$ indicates the aircraft is to the right of the course line; negative indicates left.

---

## 4. Database Schema & Persistence Strategy

The system uses **SQLite 3** configured with **Write-Ahead Logging (WAL)**:
- Enables non-blocking concurrent reads while write transactions take place.
- Guarantees data durability during unexpected application shutdowns.

### Schema 1: `aircraft_snapshots`
Logs chronological trajectory state vectors:
```sql
CREATE TABLE IF NOT EXISTS aircraft_snapshots (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    icao24 TEXT NOT NULL,
    callsign TEXT,
    country TEXT,
    lat REAL NOT NULL,
    lon REAL NOT NULL,
    altitude_ft REAL,
    ground_speed_kts REAL,
    heading_deg REAL,
    vertical_rate_fpm REAL,
    on_ground INTEGER DEFAULT 0,
    timestamp INTEGER NOT NULL,
    source TEXT NOT NULL
);
CREATE INDEX idx_snapshots_icao_time ON aircraft_snapshots (icao24, timestamp DESC);
CREATE INDEX idx_snapshots_time ON aircraft_snapshots (timestamp);
```

### Schema 2: `anomaly_records`
Maintains a tamper-evident audit log of detected incidents:
```sql
CREATE TABLE IF NOT EXISTS anomaly_records (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    anomaly_uid TEXT UNIQUE NOT NULL,
    icao24 TEXT NOT NULL,
    callsign TEXT,
    category TEXT NOT NULL,
    risk_score INTEGER NOT NULL,
    severity TEXT NOT NULL,
    measured_value TEXT NOT NULL,
    expected_threshold TEXT NOT NULL,
    explanation TEXT NOT NULL,
    timestamp INTEGER NOT NULL,
    acknowledged INTEGER DEFAULT 0,
    acknowledged_at INTEGER
);
CREATE INDEX idx_anomalies_icao ON anomaly_records (icao24);
CREATE INDEX idx_anomalies_time ON anomaly_records (timestamp DESC);
CREATE INDEX idx_anomalies_ack ON anomaly_records (acknowledged);
```

### Automatic 24-Hour Retention Pruning
To prevent unbounded database growth during extended surveillance operations, `TrackingService` executes an automated pruning cycle every 30 minutes:
```sql
DELETE FROM aircraft_snapshots WHERE timestamp < (strftime('%s', 'now') - 86400);
```
*Note: Anomaly incident audit records are permanently retained for post-incident safety investigations.*

---

## 5. Frontend Architecture (Zero-Build Client)

To guarantee portability across any destination computer without requiring Node.js, npm, or complex toolchains:
1. **Pure ES6 Modular Client:** The frontend runs natively in any modern browser using vanilla HTML5, CSS3, and JavaScript.
2. **Local Library Bundling:** Leaflet CSS/JS and Chart.js UMD are bundled locally under `frontend/lib/chart.min.js`, ensuring full functionality even in completely offline, air-gapped environments.
3. **Single-Origin Deployment:** FastAPI mounts `frontend/` at the root path (`/`). This eliminates CORS preflight overhead and enables seamless reverse-proxying.
