# OPERATOR USER GUIDE
### Flight Anomaly Radar — Air Traffic Surveillance & Anomaly Triage Walkthrough

Welcome to the **Flight Anomaly Radar** operator manual. This guide explains how to navigate the surveillance dashboard, inspect individual aircraft, analyze flight paths, and triage safety envelope anomalies.

---

## 1. Interface Layout & Navigation

The interface is inspired by modern Air Traffic Control (ATC) and aerospace surveillance operations centers.

The application features **6 primary operational views**, accessible via the top navigation bar:

```
[ ⌖ RADAR DASHBOARD ] [ ✈ AIRCRAFT DETAILS ] [ 📈 FLIGHT PATH ANALYSIS ] [ ⚠ ANOMALY MONITOR ] [ ⚙ SYSTEM STATUS ] [ 🛠 SETTINGS ]
```

### Topbar Indicators
- **Pulse Dot & Connection Status:**
  - Blue Pulse (`LIVE ADS-B RADAR`): Connected to live OpenSky Network transponder feed over India.
  - Orange Pulse (`DEMO SIMULATION`): Running offline kinematic simulation with realistic domestic flight paths.
- **Mode Switcher Button:** 1-click toggle between `LIVE` and `DEMO` modes.
- **UTC Clock:** Standardized Greenwich Mean Time reference used across civil aviation.

---

## 2. Page 1 — Main Radar Dashboard

The Radar Dashboard is your primary situational awareness console:

### A. The Interactive Airspace Map
- **Aircraft Chevrons:** Every airborne flight is depicted as a directional triangular chevron ($\blacktriangle$) rotated to match its exact true heading ($\theta$).
- **Color-Coded Status:**
  - 🟢 **Nominal Envelope (Green):** Telemetry is within normal civil aviation flight parameters (Risk Score $< 30$).
  - 🟠 **Caution (Amber):** Moderate operating envelope deviation or data quality warning (Risk Score $30 - 59$).
  - 🔴 **Anomaly Detected (Red):** Significant safety envelope anomaly (Risk Score $\ge 60$).
- **Map Controls:**
  - **Pause/Resume Feed:** Freezes map updates to allow inspection of a specific flight without marker movement.
  - **Center India:** Recenters the camera over Central India (`[21.5°N, 79.0°E]`).
  - **Clicking an Aircraft:** Selects the aircraft, highlights its trajectory polyline, centers the view, and populates the telemetry inspection drawer.

### B. Selected Aircraft Telemetry Drawer
Displays real-time telemetry:
- **Altitude:** Barometric altitude in feet Mean Sea Level (MSL).
- **Ground Speed:** Velocity across the ground in knots (KT).
- **Heading:** True track angle in degrees ($0° - 359°$).
- **Risk Score:** Evaluated composite safety index out of 100.
- **Vertical Speed:** Rate of climb or descent in feet per minute (fpm).
- **Detection Finding:** Explainable natural-language diagnostic text describing why an anomaly was flagged.
- **"View Detailed Telemetry & Flight Path →" Button:** Immediately jumps to Page 2 or Page 3 for in-depth analysis.

### C. Airspace Flight Monitoring Roster
- Located at the bottom of the dashboard.
- Lists all active flights, sorted by threat priority (highest risk aircraft appear at the top).
- **Search Bar:** Type any Callsign (e.g. `AIC101`, `IGO204`) or ICAO24 hex address to instantly filter the list.
- Clicking any table row selects and highlights the aircraft on the radar map.

---

## 3. Page 2 — Aircraft Details

Provides a deep engineering inspection of a single aircraft transponder:
- **Transponder Profile:** Transponder address, callsign, country of registration, surface transponder status (Airborne vs On Ground), and raw observation epoch.
- **6 Primary Parameter Cards:** Visual gauges for Barometric Altitude, Ground Speed, True Track Heading, Vertical Climb/Descent Rate, Composite Risk Score, and Envelope Classification.
- **Chronological Position History:** A time-series table of historical coordinates and telemetry stored in the local SQLite database for this aircraft.

---

## 4. Page 3 — Flight Path Analysis

Dedicated to trajectory comparison and flight parameter profiling:

### A. Reference Airway Corridor Comparison
- Compares the aircraft's observed ADS-B trajectory against published Indian domestic airway corridors (e.g., `Q1/W13` Delhi-Mumbai, `W20` Bengaluru-Delhi, `W41` Kolkata-Hyderabad, etc.).
- **Cross-Track Deviation (NM):** Computes the perpendicular lateral distance from the aircraft to the airway center line using spherical geodesy.
- **Airway Tolerance Meter:**
  - `WITHIN PUBLISHED AIRWAY`: Deviation $\le 12\text{ NM}$.
  - `CAUTION (MODERATE OFFSET)`: Deviation between $12 - 25\text{ NM}$.
  - `CORRIDOR DEVIATION`: Lateral displacement $> 25\text{ NM}$.
- **"Reference route unavailable" Indicator:** If an aircraft has no filed or matched flight corridor, the system strictly reports *"Reference route unavailable"*, avoiding fabricated or fictitious routes.

### B. Chart.js Telemetry Profiling Graphs
- **Altitude Profile vs. Time:** Real-time line chart tracking climb, cruise, and descent phases in feet MSL.
- **Ground Speed Profile vs. Time:** Tracks aerodynamic speed changes and speed restriction adherence.

---

## 5. Page 4 — Anomaly Monitor

The incident triage center for air traffic controllers:
- **Incident Audit Table:** Displays every safety envelope deviation recorded in SQLite, including Incident ID, UTC Time, Aircraft ID, Category, Severity Badge, Measured Value, Threshold Limit, and Engineering Explanation.
- **Operator Triage Actions:**
  - Click **"Acknowledge"** to verify and mark an alert as reviewed by the operator.
  - Filter between **"All Incidents"** and **"Unacknowledged Only"** to manage active queues.

---

## 6. Page 5 — System Status

Maintains operational transparency for engineers and examiners:
- **FastAPI Service Diagnostic:** Status, version, host, and live WebSocket connection state.
- **Aviation Data Provider Health:** Active provider, data freshness latency gauge, and rate-limit HTTP status.
- **SQLite Database Statistics:** Database file name (`radar.db`), disk usage in MB, total recorded snapshots, and active incident count.
- **REST API Endpoints Health Matrix:** Verifies operational readiness for all backend endpoints (`/health`, `/flights`, `/aircraft`, `/anomalies`, `/settings`, `/ws`).

---

## 7. Page 6 — Settings

Allows operator tuning without modifying backend source code:
- **Operating Mode:** Toggle between `LIVE` (OpenSky Network) and `DEMO` (Offline simulation).
- **Telemetry Polling Interval:** Configure request interval (3 to 60 seconds).
- **Safety Envelope Thresholds:** Adjust limits for Rapid Descent Rate, Extreme Climb, Stall Speed, Overspeed ($V_{MO}$), Heading Deviation Rate, and Airway Cross-Track Deviation.
- Click **"Apply Configuration Changes"** or **"Update Anomaly Thresholds"** to dynamically push updates to the backend.

---

## 8. Guided Demonstration Script (For Aerospace Club Selection)

When demonstrating the application to the selection committee:

1. **Demonstrate Live Tracking (Page 1):**
   - Show the live Indian airspace with 200+ civil flights tracked in real-time.
   - Point out that chevron directions match aircraft true tracks.
   - Use the search bar to find a flight (e.g. `IGO`, `AIC`, `SEJ`).
2. **Demonstrate Telemetry & History (Page 2):**
   - Click an aircraft and switch to **Aircraft Details**.
   - Show how position snapshots are persistently recorded in SQLite.
3. **Demonstrate Trajectory & Charts (Page 3):**
   - Switch to **Flight Path Analysis**.
   - Show the live Altitude Profile and Speed Profile rendered by Chart.js.
   - Show the cross-track error calculation against the reference airway.
4. **Demonstrate Anomaly Scenarios (Demo Mode):**
   - Click **"SWITCH TO DEMO"** in the topbar.
   - Point out the injected aerospace scenarios:
     - `SEJ302`: Emergency rapid descent (-3,850 ft/min simulating cabin depressurization).
     - `VTI405`: Overspeed condition (605 kts exceeding civil $V_{MO}$).
     - `AKJ512`: High-altitude stall hazard (162 kts in thin air at FL350).
     - `AIC812`: Abrupt 45° route divergence away from airway.
   - Switch to **Anomaly Monitor** (Page 4) to review and acknowledge the alerts.
5. **Demonstrate System Health (Page 5):**
   - Show the SQLite database metrics, file size, and zero-latency WebSocket stream.
