@echo off
title Flight Anomaly Radar - Public Link Generator
echo ====================================================================
echo   FLIGHT ANOMALY RADAR - PUBLIC SHAREABLE LINK
echo   Generate a Worldwide Public HTTPS Link for Presentations
echo ====================================================================
echo.

cd /d "%~dp0"

REM 1. Verify backend is running; if not, start it
netstat -aon | findstr ":8000" | findstr "LISTENING" >nul 2>&1
if %errorlevel% neq 0 (
    echo [INFO] Backend is not running yet. Starting backend now...
    call start.bat
    timeout /t 3 /nobreak >nul
) else (
    echo [OK] Flight Anomaly Radar backend is active on port 8000.
)

echo.
echo ====================================================================
echo   CREATING SECURE PUBLIC HTTPS LINK VIA BUILT-IN SSH TUNNEL...
echo ====================================================================
echo.
echo Connecting to tunnel gateway...
echo Once connected, look for the "URL" ending with ".pinggy.link".
echo Copy that HTTPS link and send it to anyone via WhatsApp, Email, etc.
echo Anyone with that link can open your Radar website anywhere in the world!
echo.
echo Press Ctrl+C in this window when you want to stop sharing the public link.
echo ====================================================================
echo.

ssh -p 443 -o StrictHostKeyChecking=no -R0:localhost:8000 a.pinggy.io

pause
