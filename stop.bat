@echo off
title Flight Anomaly Radar - System Shutdown
echo ====================================================================
echo   FLIGHT ANOMALY RADAR - SYSTEM SHUTDOWN
echo ====================================================================
echo.

echo Terminating Flight Anomaly Radar server processes on port 8000...

for /f "tokens=5" %%a in ('netstat -aon ^| findstr ":8000" ^| findstr "LISTENING"') do (
    echo Stopping process PID %%a...
    taskkill /F /PID %%a >nul 2>&1
)

REM Also close any console window titled "Flight Anomaly Radar Service"
taskkill /F /FI "WINDOWTITLE eq Flight Anomaly Radar Service*" >nul 2>&1

echo.
echo Flight Anomaly Radar services stopped cleanly.
timeout /t 2 /nobreak >nul
exit /b 0
