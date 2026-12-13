@echo off
title Flight Anomaly Radar - Environment Setup
echo ====================================================================
echo   FLIGHT ANOMALY RADAR - AUTOMATED WINDOWS SETUP
echo   Aerospace Systems Engineering - Real-Time Airspace Surveillance
echo ====================================================================
echo.

cd /d "%~dp0"

echo [1/4] Checking Python installation...
set PYTHON_CMD=python
python --version >nul 2>&1
if %errorlevel% neq 0 (
    py --version >nul 2>&1
    if %errorlevel% neq 0 (
        echo [ERROR] Python is not detected in your PATH.
        echo Please install Python 3.10+ from https://www.python.org and check "Add Python to PATH".
        pause
        exit /b 1
    ) else (
        set PYTHON_CMD=py
    )
)
echo Python executable found.

echo.
echo [2/4] Initializing Python Virtual Environment (.venv)...
if not exist ".venv" (
    echo Creating isolated virtual environment in "%~dp0.venv"...
    %PYTHON_CMD% -m venv .venv
    if %errorlevel% neq 0 (
        echo [WARNING] Could not create virtual environment. Falling back to system Python.
        set VENV_PYTHON=%PYTHON_CMD%
    ) else (
        set VENV_PYTHON="%~dp0.venv\Scripts\python.exe"
    )
) else (
    echo Virtual environment already exists at "%~dp0.venv".
    set VENV_PYTHON="%~dp0.venv\Scripts\python.exe"
)

echo.
echo [3/4] Installing / Upgrading required packages...
%VENV_PYTHON% -m pip install --upgrade pip
%VENV_PYTHON% -m pip install -r requirements.txt
if %errorlevel% neq 0 (
    echo [ERROR] Failed to install required packages.
    pause
    exit /b 1
)

echo.
echo [4/4] Setting up local configuration and database directory...
if not exist ".env" (
    copy .env.example .env >nul
    echo Created initial configuration from .env.example
)
if not exist "backend\data" (
    mkdir "backend\data"
)

echo.
echo ====================================================================
echo   SETUP COMPLETED SUCCESSFULLY!
echo ====================================================================
echo You can now launch the application at any time by double-clicking:
echo   start.bat
echo.
pause
