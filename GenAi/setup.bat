@echo off
setlocal enabledelayedexpansion

title PrivateGPT - Setup Wizard
echo ======================================================================
echo                PrivateGPT Environment Setup
echo ======================================================================
echo.

cd /d "%~dp0"

echo [1/4] Checking Python 3.11 installation...
py -3.11 --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [WARNING] Python 3.11 not found via py launcher, checking default python...
    python --version
) else (
    py -3.11 --version
)

echo.
echo [2/4] Installing / Updating uv package manager...
py -3.11 -m pip install uv --quiet

echo.
echo [3/4] Creating virtual environment and installing dependencies...
py -3.11 -m uv sync --extra ingest --extra tools --extra llm-openai --extra llm-openai-compatible --extra embedding-openai --extra embedding-openai-compatible --extra vectorstore-qdrant

echo.
echo [4/4] Creating .env file from template if missing...
if not exist ".env" (
    copy ".env.example" ".env"
    echo [INFO] Created .env file.
)

echo.
echo ======================================================================
echo Setup completed successfully!
echo You can now launch the project by double-clicking 'run.bat'.
echo ======================================================================
pause
