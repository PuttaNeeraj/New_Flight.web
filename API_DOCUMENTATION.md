# API SPECIFICATION & DOCUMENTATION
### Flight Anomaly Radar — RESTful API & WebSocket Reference

**Base URL:** `http://127.0.0.1:8000`  
**Interactive Swagger UI:** `http://127.0.0.1:8000/docs`  
**ReDoc Documentation:** `http://127.0.0.1:8000/redoc`  
**Protocol:** HTTP/1.1 & WebSocket  

---

## 1. System Health & Diagnostics

### `GET /health`
Returns real-time service health, data freshness, active provider diagnostics, and local SQLite database statistics.

#### Response `200 OK`
```json
{
  "status": "HEALTHY",
  "service": "Flight Anomaly Radar",
  "version": "1.0.0",
  "timestamp": 1731580200,
  "mode": "LIVE",
  "provider": {
    "name": "OpenSky Network (Live ADS-B)",
    "live": true,
    "freshness_seconds": 4.2,
    "warning": null
  },
  "telemetry": {
    "tracked_aircraft": 248,
    "active_anomalies": 12,
    "high_risk_aircraft": 2
  },
  "database": {
    "database_file": "radar.db",
    "size_mb": 0.45,
    "total_snapshots": 1420,
    "total_anomalies": 18,
    "active_unacknowledged_anomalies": 11
  }
}
```

---

## 2. Airspace Telemetry

### `GET /flights`
Retrieves live or simulated aircraft states within the monitored airspace. Automatically performs anomaly evaluation and sorts aircraft by risk priority (descending).

#### Query Parameters
| Parameter | Type | Required | Description |
|---|---|---|---|
| `search` | `string` | No | Filter by Callsign or ICAO24 hex address |
| `min_risk` | `integer` | No | Minimum risk score filter ($0 - 100$) |

#### Response `200 OK`
```json
{
  "source": "OpenSky Network (Live ADS-B)",
  "mode": "LIVE",
  "timestamp": 1731580210,
  "data_freshness_seconds": 2.1,
  "count": 1,
  "active_anomalies": 1,
  "high_risk": 1,
  "warning": null,
  "flights": [
    {
      "id": "SEJ302",
      "icao24": "800302",
      "callsign": "SEJ302",
      "country": "India",
      "lat": 20.8041,
      "lon": 83.2014,
      "altitude": 24500.0,
      "speed": 430.0,
      "heading": 240.0,
      "verticalRate": -3850.0,
      "onGround": false,
      "timestamp": 1731580208,
      "source": "OPENSKY",
      "risk": 65,
      "status": "HIGH",
      "anomaly": "Rapid descent rate (-3850 ft/min). Potential cabin depressurization or emergency descent."
    }
  ]
}
```

---

## 3. Individual Aircraft Profile & Trajectory

### `GET /aircraft/{icao24}`
Retrieves complete telemetry for an aircraft, including published reference route comparison, cross-track error ($XTD$), and recent historical trajectory points.

#### Path Parameters
- `icao24` (string, required): 24-bit transponder hexadecimal address (e.g., `800101`).

#### Response `200 OK`
```json
{
  "icao24": "800101",
  "callsign": "AIC101",
  "country": "India",
  "lat": 27.2045,
  "lon": 76.5012,
  "altitude": 36000.0,
  "speed": 460.0,
  "heading": 210.0,
  "verticalRate": 0.0,
  "onGround": false,
  "timestamp": 1731580215,
  "source": "DEMO",
  "risk": 0,
  "status": "NORMAL",
  "anomaly": "Normal flight envelope",
  "trajectory": [
    {
      "lat": 27.3500,
      "lon": 76.6000,
      "altitude_ft": 36000.0,
      "ground_speed_kts": 460.0,
      "heading_deg": 210.0,
      "vertical_rate_fpm": 0.0,
      "timestamp": 1731580185,
      "source": "DEMO"
    },
    {
      "lat": 27.2045,
      "lon": 76.5012,
      "altitude_ft": 36000.0,
      "ground_speed_kts": 460.0,
      "heading_deg": 210.0,
      "vertical_rate_fpm": 0.0,
      "timestamp": 1731580215,
      "source": "DEMO"
    }
  ],
  "route_comparison": {
    "reference_route_available": true,
    "route_name": "Airway Q1 / W13 (Delhi VIDP - Mumbai VABB)",
    "origin": "VIDP (Delhi)",
    "destination": "VABB (Mumbai)",
    "reference_waypoints": [
      { "name": "DEL (VIDP)", "lat": 28.5562, "lon": 77.1000 },
      { "name": "BBD (Bhiwani)", "lat": 27.8100, "lon": 76.1800 },
      { "name": "JJP (Jaipur)", "lat": 26.8242, "lon": 75.8122 },
      { "name": "UDI (Udaipur)", "lat": 24.6178, "lon": 73.8961 },
      { "name": "AHD (Ahmedabad)", "lat": 23.0772, "lon": 72.6347 },
      { "name": "BOM (VABB)", "lat": 19.0886, "lon": 72.8679 }
    ],
    "cross_track_deviation_nm": 3.42,
    "deviation_status": "NORMAL",
    "message": "Tracking within standard airway corridor tolerance (3.42 NM offset)."
  }
}
```

---

### `GET /aircraft/{icao24}/track`
Returns the chronological series of logged position points stored for this aircraft in SQLite.

#### Response `200 OK`
```json
[
  {
    "lat": 28.5562,
    "lon": 77.1000,
    "altitude_ft": 1500.0,
    "ground_speed_kts": 160.0,
    "heading_deg": 190.0,
    "vertical_rate_fpm": 1800.0,
    "timestamp": 1731579000,
    "source": "OPENSKY"
  }
]
```

---

## 4. Anomaly Incidents & Operator Triage

### `GET /anomalies`
Returns the recorded anomaly incident audit trail from SQLite.

#### Query Parameters
| Parameter | Type | Required | Description |
|---|---|---|---|
| `limit` | `integer` | No | Maximum records to return (Default: 50) |
| `unack_only` | `boolean` | No | Return only unacknowledged incidents (`true`/`false`) |
| `icao24` | `string` | No | Filter by specific aircraft |

#### Response `200 OK`
```json
[
  {
    "id": 14,
    "anomaly_uid": "800302_descent_1731580200",
    "icao24": "800302",
    "callsign": "SEJ302",
    "category": "RAPID_DESCENT",
    "risk_score": 65,
    "severity": "HIGH",
    "measured_value": "-3850 ft/min",
    "expected_threshold": "> -3500 ft/min",
    "explanation": "Rapid descent rate (-3850 ft/min). Potential cabin depressurization or emergency descent.",
    "timestamp": 1731580200,
    "acknowledged": false,
    "acknowledged_at": null
  }
]
```

---

### `POST /anomalies/{anomaly_id}/acknowledge`
Marks an anomaly event as verified and acknowledged by the radar operator.

#### Response `200 OK`
```json
{
  "success": true,
  "id": 14,
  "message": "Anomaly incident #14 successfully acknowledged."
}
```

---

## 5. System Configuration & Thresholds

### `GET /settings`
Returns active runtime parameters and safety envelope thresholds.

#### Response `200 OK`
```json
{
  "radar_mode": "LIVE",
  "poll_interval_seconds": 10,
  "cache_ttl_seconds": 10,
  "retention_hours": 24,
  "thresholds": {
    "max_descent_rate_fpm": -3500.0,
    "max_climb_rate_fpm": 4200.0,
    "min_speed_high_alt_kts": 180.0,
    "high_alt_threshold_ft": 26000.0,
    "max_cruise_speed_kts": 585.0,
    "max_low_alt_speed_kts": 310.0,
    "low_alt_threshold_ft": 10000.0,
    "max_heading_change_rate_deg": 35.0,
    "max_stale_seconds": 60.0,
    "max_cross_track_deviation_nm": 15.0
  }
}
```

---

### `POST /settings`
Updates runtime settings dynamically without server restarts.

#### Request Body
```json
{
  "radar_mode": "DEMO",
  "poll_interval_seconds": 8,
  "thresholds": {
    "max_descent_rate_fpm": -3800.0
  }
}
```

---

## 6. WebSocket Live Stream

### `WebSocket /ws`
Bidirectional stream for real-time telemetry broadcasts and client commands.

#### Pushed Telemetry Packet Format (Server $\to$ Client)
```json
{
  "type": "TELEMETRY_UPDATE",
  "source": "OpenSky Network (Live ADS-B)",
  "mode": "LIVE",
  "timestamp": 1731580250,
  "data_freshness_seconds": 1.2,
  "count": 254,
  "active_anomalies": 9,
  "high_risk": 1,
  "warning": null,
  "flights": [ /* array of FlightState objects */ ]
}
```

#### Client Command Examples (Client $\to$ Server)
```json
{ "action": "SET_MODE", "mode": "DEMO" }
```
```json
{ "action": "PING" }
```
