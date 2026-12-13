# INSTALLATION GUIDE
### Flight Anomaly Radar — Windows Setup & Environment Configuration

This guide provides step-by-step instructions to configure and run the Flight Anomaly Radar application on Windows 10 or Windows 11.

---

## 1. System Requirements

- **Operating System:** Windows 10 (64-bit) or Windows 11 (64-bit).
- **Python:** Python 3.10 or newer (Verified on Python 3.15).
- **Web Browser:** Google Chrome (recommended), Microsoft Edge, or Mozilla Firefox.
- **Internet Connection:** Optional. Required only for live OpenSky Network ADS-B telemetry and initial map tile downloads. The offline **DEMO MODE** functions 100% without internet access.
- **Disk Space:** ~150 MB total (including dependencies and local SQLite database).
- **Build Tools:** None required! (Node.js and npm are **NOT** required).

---

## 2. Installing Python (If Not Already Installed)

1. Download the latest Python installer from the official website: [https://www.python.org/downloads/windows/](https://www.python.org/downloads/windows/)
2. Run the installer.
3. **IMPORTANT:** On the very first installation screen, check the box that says **"Add python.exe to PATH"**.
4. Click **Install Now**.
5. Once completed, open a Command Prompt (`cmd`) and verify:
   ```cmd
   python --version
   ```

---

## 3. Automated 1-Click Installation (Recommended)

1. Open the project folder in Windows File Explorer:
   `flight-anomaly-radar-1`
2. Double-click the file named **`setup.bat`**.
3. The setup script will automatically:
   - Verify your Python executable.
   - Create an isolated virtual environment (`.venv`).
   - Upgrade `pip` to the latest version.
   - Install all required packages from `requirements.txt`.
   - Copy `.env.example` to `.env` if not present.
   - Create the local database directory `backend\data\`.
4. When finished, press any key to close the window.

---

## 4. Manual Installation (PowerShell / Command Prompt)

If you prefer installing manually from the command line:

```cmd
:: 1. Navigate to the project root
cd /d "C:\path\to\flight-anomaly-radar-1"

:: 2. Create isolated virtual environment
python -m venv .venv

:: 3. Activate the virtual environment
.venv\Scripts\activate

:: 4. Upgrade pip and install dependencies
python -m pip install --upgrade pip
python -m pip install -r requirements.txt

:: 5. Copy environment configuration
copy .env.example .env

:: 6. Ensure data directory exists
mkdir backend\data
```

---

## 5. Verifying the Installation

To verify that all components, mathematical routines, and database tables are working properly, run the automated test suite:

```cmd
cd backend
python -m pytest tests -v
```

Expected output:
```
======================== 24 passed, 1 warning in 6.10s ========================
```

---

## 6. Launching the Application

1. Double-click **`start.bat`**.
2. Uvicorn will start the backend server at `http://127.0.0.1:8000`.
3. Your default web browser will automatically open to the interactive Radar Dashboard:
   [http://127.0.0.1:8000](http://127.0.0.1:8000)

---

## 7. Troubleshooting Common Issues

### Issue 1: "'python' is not recognized as an internal or external command"
- **Cause:** Python was installed without checking "Add python.exe to PATH".
- **Solution:** Re-run the Python installer, choose "Modify", and check "Add Python to PATH", or use the `py` launcher which Windows automatically registers.

### Issue 2: "Port 8000 is already in use"
- **Cause:** A previous instance of Uvicorn or another web server is holding port 8000.
- **Solution:** Double-click **`stop.bat`**. The script searches for processes listening on port 8000 and cleanly terminates them.

### Issue 3: OpenSky Rate Limit Warning (HTTP 429)
- **Cause:** OpenSky Network restricts anonymous queries to 1 request every 10 seconds.
- **Solution:** The application automatically serves buffered telemetry during rate-limit windows. If you need uninterrupted presentations, simply click **"SWITCH TO DEMO"** in the top-right header to run the high-fidelity offline simulation.
