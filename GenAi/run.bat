@echo off
setlocal enabledelayedexpansion

title PrivateGPT - Web AI Assistant
echo ======================================================================
echo                Starting PrivateGPT Server...
echo ======================================================================
echo.

cd /d "%~dp0"

:: Check if virtual environment exists
if exist ".venv\Scripts\python.exe" (
    set "PYTHON_EXE=.venv\Scripts\python.exe"
) else (
    set "PYTHON_EXE=python"
)

:: Set default profile to mock if not set
if "%PGPT_PROFILES%"=="" (
    set "PGPT_PROFILES=mock"
)

echo [INFO] Using Python: %PYTHON_EXE%
echo [INFO] Active Profile: %PGPT_PROFILES%
echo [INFO] Web UI will open at: http://localhost:8080/ui/
echo [INFO] API Documentation:   http://localhost:8080/docs
echo.
echo ======================================================================
echo Press Ctrl+C at any time to stop the server.
echo ======================================================================
echo.

:: Automatically open browser after 3 seconds in a separate process
start "" cmd /c "timeout /t 3 /nobreak >nul & start http://localhost:8080/ui/"

:: Start server
"%PYTHON_EXE%" -m private_gpt serve

pause
