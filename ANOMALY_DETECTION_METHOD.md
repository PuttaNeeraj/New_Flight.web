# ANOMALY DETECTION METHODOLOGY
### Explainable Aerospace Flight Safety Envelope & Telemetry Analysis

This document outlines the engineering principles, aerodynamic formulas, and heuristic safety envelope rules implemented in the **Flight Anomaly Radar** detection engine.

---

## 1. Engineering Philosophy: Explainability vs. Black-Box Models

In aerospace surveillance and Air Traffic Management (ATM), software decision-making must be **deterministic, verifiable, and explainable**:
- An untrained artificial neural network cannot explain to an Air Traffic Controller *why* an alert was generated.
- Safety regulators (ICAO, FAA, DGCA) require auditable safety thresholds based on physical aircraft operating limitations.
- **Flight Anomaly Radar** employs a modular, rules-based safety envelope engine. Every flagged anomaly explicitly outputs:
  1. The measured engineering value.
  2. The configured regulatory/aerospace threshold.
  3. The exact observation timestamp.
  4. An aerospace engineering diagnostic explanation.
  5. An assigned triage priority.

---

## 2. Mathematical Safety Envelope Rules

### Rule 1: Rapid Descent Rate / Emergency Dive
- **Aerodynamic Background:** Normal civil commercial descent rates range from $-1,500\text{ ft/min}$ to $-2,500\text{ ft/min}$. When descent exceeds $-3,500\text{ ft/min}$, transport aircraft typically have speed brakes deployed, indicating emergency descent procedures (e.g. rapid depressurization to reach $10,000\text{ ft}$).
- **Evaluation Rule:**
  $$V_z < V_{z,\text{descent\_max}} \quad (V_{z,\text{descent\_max}} = -3,500\text{ ft/min})$$
- **Severity & Risk:** `HIGH` (+65 points).
- **Classification:** `RAPID_DESCENT`.

---

### Rule 2: Extreme High Climb Rate
- **Aerodynamic Background:** Modern civil jetliners climb at $+2,500$ to $+3,500\text{ ft/min}$ at low altitudes, but climb capability decays with altitude due to decreasing air density $\rho$. Exceeding $+4,200\text{ ft/min}$ above $10,000\text{ ft}$ is atypical for commercial transports and indicates abnormal climb dynamics or sensor noise.
- **Evaluation Rule:**
  $$V_z > +4,200\text{ ft/min} \quad \text{AND} \quad \text{Altitude} > 10,000\text{ ft}$$
- **Severity & Risk:** `MEDIUM` (+45 points).
- **Classification:** `EXTREME_CLIMB`.

---

### Rule 3: High-Altitude Stall Hazard (Coffin Corner Margin)
- **Aerodynamic Background:** Above Flight Level 260 ($\approx 26,000\text{ ft}$), low air density reduces aerodynamic lift. Indicated ground speeds dropping below $180\text{ kts}$ significantly reduce margin to stall buffet limits (known in aerodynamics as the *coffin corner* where stall speed $V_S$ approaches critical Mach number $M_{\text{crit}}$).
- **Evaluation Rule:**
  $$\text{Altitude} > 26,000\text{ ft} \quad \text{AND} \quad 50\text{ kts} \le V_{\text{gnd}} < 180\text{ kts}$$
- **Severity & Risk:** `HIGH` (+60 points).
- **Classification:** `STALL_HAZARD`.

---

### Rule 4: Sensor Glitch vs. Aerodynamic Stall Distinction
- **Aerodynamic Background:** A major flaw in naive flight monitors is treating missing or zero velocity as an aerodynamic stall. An airborne jet at $34,000\text{ ft}$ cannot physically have a ground speed of $10\text{ kts}$ without entering flat spin or experiencing structural breakup. In $99.9\%$ of real ADS-B cases, near-zero velocity at high altitude is caused by transponder ground test emissions or intermittent ADS-B velocity message dropouts.
- **Evaluation Rule:**
  $$\text{Altitude} > 15,000\text{ ft} \quad \text{AND} \quad V_{\text{gnd}} < 50\text{ kts}$$
- **Engineering Action:** The engine categorizes this as a **`DATA_QUALITY`** warning rather than falsely alarming ATC with a life-threatening stall.
- **Severity & Risk:** `LOW` (+25 points).

---

### Rule 5: Overspeed Violation ($V_{MO}$ Envelope)
- **Aerodynamic Background:** Civil subsonic airliners are certified for a Maximum Operating Velocity ($V_{MO}$). At cruising altitudes, civil ground speed rarely exceeds $540\text{ kts}$ under normal jetstream winds. Ground speeds $> 585\text{ kts}$ warrant verification. Furthermore, below $10,000\text{ ft}$ in terminal control areas, ICAO/FAA air regulations restrict speeds to $\le 250\text{ kts}$ (with buffer up to $310\text{ kts}$).
- **Evaluation Rule A (Cruise):**
  $$V_{\text{gnd}} > 585\text{ kts} \implies \text{Overspeed } V_{MO} \text{ Violation}$$
- **Evaluation Rule B (Terminal Airspace):**
  $$\text{Altitude} < 10,000\text{ ft} \quad \text{AND} \quad V_{\text{gnd}} > 310\text{ kts} \implies \text{Terminal Speed Restriction Violation}$$
- **Severity & Risk:** `HIGH` (+55 points) for cruise, `MEDIUM` (+35 points) for terminal.

---

### Rule 6: Abrupt Course / Heading Divergence
- **Aerodynamic Background:** Standard rate turns in commercial transport aircraft are coordinated at approximately $1.5°$ to $3°$ per second. A change in true track $\theta$ exceeding $35°$ within a single $10$-second surveillance sample cycle represents an abrupt yaw, uncommanded rudder input, or collision avoidance manoeuvre.
- **Evaluation Rule:**
  $$\Delta\theta = \text{heading\_difference}(\theta_t, \theta_{t-1}) > 35° \quad (\Delta t \le 30\text{ s})$$
- **Severity & Risk:** `MEDIUM` (+40 points).
- **Classification:** `UNUSUAL_HEADING`.

---

### Rule 7: Reference Airway Corridor Deviation
- **Aerodynamic Background:** Civil flights follow published Area Navigation (RNAV) routes. When filed flight plan data is available, cross-track error ($XTD$) measures lateral deviation from the airway center line.
- **Evaluation Rule:**
  $$XTD > 15.0\text{ NM}$$
- **Severity & Risk:** `MEDIUM` (+40 points).
- **Classification:** `ROUTE_DEVIATION`.

---

### Rule 8: Stale Position & Transponder Dropout
- **Aerodynamic Background:** ADS-B transponders transmit multiple times per second. If an aircraft's position vector has not refreshed for $> 60\text{ seconds}$, this indicates line-of-sight terrain blockage, receiver station dropout, or transponder power interruption.
- **Evaluation Rule:**
  $$t_{\text{current}} - t_{\text{observation}} > 60\text{ s}$$
- **Severity & Risk:** `LOW` (+20 points).
- **Classification:** `STALE_DATA`.

---

## 3. Composite Risk Scoring & Priority Index

The composite risk score $R$ is bounded between $0$ and $100$:

$$R = \min\left(100, \sum \text{Risk Points}\right)$$

### Priority Envelopes
| Risk Range | Status | Color Code | Operational Meaning |
|---|---|---|---|
| $0 \le R < 30$ | **`NORMAL`** | Cyan-Green (`#35e6a1`) | Flight is within standard operational envelope. |
| $30 \le R < 60$ | **`MEDIUM`** | Caution Amber (`#ffb547`) | Potential anomaly or unusual telemetry pattern; requires operator verification. |
| $60 \le R \le 100$ | **`HIGH`** | Alert Red (`#ff5364`) | Significant envelope deviation; immediate operator review required. |

---

## 4. Limitations of ADS-B Surveillance Telemetry

1. **Ground Speed vs. True Airspeed:** ADS-B transponders report ground speed ($V_{\text{gnd}}$) derived from onboard GNSS. Strong tailwinds or headwinds (jetstreams) alter ground speed without changing aerodynamic airspeed ($IAS/TAS$).
2. **Barometric vs. Geometric Altitude:** OpenSky reports barometric altitude calibrated to standard atmosphere ($1013.25\text{ hPa}$). Local altimeter pressure settings ($QNH$) introduce slight differences relative to true geometric elevation.
3. **Line-of-Sight Coverage:** Ground-based ADS-B receiver density varies across the subcontinent. Oceanic areas (Bay of Bengal, Arabian Sea) experience intermittent receiver coverage.
