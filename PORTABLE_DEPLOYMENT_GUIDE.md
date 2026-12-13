# USB PENDRIVE PORTABLE DEPLOYMENT GUIDE
### Flight Anomaly Radar — Standalone & Portable Windows Transfer

This guide explains how to package, copy, and run **Flight Anomaly Radar** directly from a USB flash drive (pendrive) on any compatible Windows 10 or Windows 11 computer.

---

## 1. Portability Architecture

The application was designed specifically for frictionless mobility:
- **No Node.js or npm Required:** The frontend uses native browser standards (HTML5/CSS3/ES6) and bundles Chart.js locally (`frontend/lib/chart.min.js`).
- **Self-Contained SQLite Database:** Database records are stored locally in `backend/data/radar.db`. No SQL server installation is needed.
- **Relative Path References:** All scripts (`setup.bat`, `start.bat`, `stop.bat`) use `%~dp0` (batch drive-and-path variable), ensuring scripts run properly regardless of what drive letter (`D:`, `E:`, `F:`) Windows assigns to your pendrive.
- **Offline DEMO Mode:** Can be demonstrated in a college auditorium or committee room with zero Wi-Fi connectivity.

---

## 2. Preparing Your USB Pendrive

### Option A: Clean Transfer (Recommended)
1. Insert your USB pendrive into your development computer.
2. Format the pendrive as **NTFS** or **exFAT** (FAT32 is also acceptable).
3. Copy the entire `flight-anomaly-radar-1` folder onto the pendrive.
4. If you have an existing `.venv` folder, you can delete it from the pendrive copy. It will be cleanly regenerated on the target laptop by running `setup.bat`.

### Folder Structure on the Pendrive:
```
[USB Drive]:\flight-anomaly-radar-1\
├── backend\
│   ├── app\
│   ├── data\
│   ├── tests\
│   ├── main.py
│   └── requirements.txt
├── frontend\
│   ├── lib\
│   │   └── chart.min.js
│   ├── index.html
│   ├── style.css
│   └── app.js
├── setup.bat
├── start.bat
├── stop.bat
├── requirements.txt
├── .env.example
└── README.md
```

---

## 3. Running on the Destination Laptop

### Scenario 1: Destination Computer Has Python Installed
1. Plug the pendrive into the target Windows laptop.
2. Open the `flight-anomaly-radar-1` folder on the pendrive.
3. If running on this laptop for the first time:
   - Double-click **`setup.bat`** (installs dependencies in an isolated `.venv`).
4. To launch the application:
   - Double-click **`start.bat`**.
5. Google Chrome will automatically open to `http://127.0.0.1:8000`.

---

### Scenario 2: Destination Computer Does NOT Have Python Installed
To ensure you can present even on a computer where Python has never been installed:
1. Download the official **Python Windows Installer** (e.g. `python-3.11.x-amd64.exe`) and save it into a folder named `tools\` on your pendrive.
2. If the destination laptop lacks Python, double-click the installer, check **"Add python.exe to PATH"**, and click **Install Now** (takes ~60 seconds).
3. Then double-click `setup.bat` and `start.bat`.

---

## 4. Presenting in Offline Environments (No Internet Access)

If the presentation room lacks Wi-Fi or internet access:
1. Double-click **`start.bat`**.
2. When the browser opens, click **"SWITCH TO DEMO"** in the top-right header (or set `RADAR_MODE=DEMO` in `.env`).
3. The system will immediately stream realistic aircraft along Indian domestic airway corridors with injected safety envelope scenarios:
   - `SEJ302`: Emergency rapid descent (-3,850 ft/min).
   - `VTI405`: Overspeed violation (605 kts).
   - `AKJ512`: High-altitude stall hazard (162 kts at FL350).
   - `AIC812`: Abrupt course divergence (45° veer off airway).
4. All 6 pages, Leaflet map chevrons, and Chart.js telemetry graphs will operate at 100% functionality with zero network latency.

---

## 5. Safely Ejecting the Pendrive

1. In the console window or by double-clicking **`stop.bat`**, cleanly shut down the server process.
2. Close your web browser.
3. Right-click the USB drive in Windows File Explorer and select **"Eject"**.
4. Remove the pendrive.
