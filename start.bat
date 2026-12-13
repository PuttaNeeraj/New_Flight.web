@echo off
title Flight Anomaly Radar - Server Console
echo ====================================================================
echo   FLIGHT ANOMALY RADAR - SYSTEM LAUNCHER
echo   Real-Time Aircraft Tracking & Flight Anomaly Detection System
echo ====================================================================
echo.

cd /d "%~dp0"

REM Determine Python interpreter: prioritize local virtualenv, then test py/python with fastapi
set PYTHON_EXEC=python
if exist "%~dp0.venv\Scripts\python.exe" (
    set PYTHON_EXEC="%~dp0.venv\Scripts\python.exe"
    echo Using isolated virtual environment: .venv
) else (
    REM Test if 'py' launcher has fastapi installed
    py -c "import fastapi" >nul 2>&1
    if %errorlevel% equ 0 (
        set PYTHON_EXEC=py
    ) else (
        python -c "import fastapi" >nul 2>&1
        if %errorlevel% equ 0 (
            set PYTHON_EXEC=python
        ) else (
            py --version >nul 2>&1
            if %errorlevel% equ 0 (
                set PYTHON_EXEC=py
            ) else (
                set PYTHON_EXEC=python
            )
        )
    )
)

echo Using Python launcher: %PYTHON_EXEC%
echo Starting Flight Anomaly Radar Backend on port 8000...
cd backend

REM Launch Uvicorn bound to 0.0.0.0 so both localhost and local network devices can access it
start "Flight Anomaly Radar Service" /min %PYTHON_EXEC% -m uvicorn main:app --host 0.0.0.0 --port 8000

REM Wait for server to bind port
timeout /t 3 /nobreak >nul

echo.
echo Launching Flight Anomaly Radar Dashboard in web browser...
start http://127.0.0.1:8000

REM Detect local LAN IP address for sharing over Wi-Fi
for /f "tokens=4" %%a in ('route print ^| findstr " 0.0.0.0 "') do set LOCAL_IP=%%a

echo.
echo ====================================================================
echo   RADAR SYSTEM RUNNING NOMINALLY
echo ====================================================================
echo - Your Local Link:    http://127.0.0.1:8000
if defined LOCAL_IP (
echo - Share Link (Wi-Fi): http://%LOCAL_IP%:8000
)
echo - Interactive Docs:   http://127.0.0.1:8000/docs
echo.
echo TIP: Share the "Share Link (Wi-Fi)" with anyone connected to the
echo same Wi-Fi or your mobile hotspot so they can view it on their phone!
echo.
echo For a worldwide public link (works on any internet connection),
echo run 'share_public_link.bat'.
echo.
echo To safely shut down the system and release port 8000,
echo double-click 'stop.bat'.
echo.
pause
