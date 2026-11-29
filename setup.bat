@echo off
chcp 65001 >nul

echo ==========================================
echo   Morning Briefing Bot Setup and Runner
echo ==========================================
echo.

REM 1. Check Python
where python >nul 2>nul
if errorlevel 1 goto NO_PYTHON

REM 2. Create virtual environment (.venv)
if exist ".venv\Scripts\python.exe" goto USE_EXISTING_VENV
echo [1/4] Creating virtual environment (.venv)...
python -m venv .venv
if errorlevel 1 goto VENV_ERROR
goto INSTALL_DEPS

:USE_EXISTING_VENV
echo [1/4] Using existing virtual environment (.venv).

:INSTALL_DEPS
REM 3. Install dependencies
if not exist "requirements.txt" goto NO_REQ
echo [2/4] Installing dependencies from requirements.txt...
".venv\Scripts\python.exe" -m pip install --upgrade pip >nul
".venv\Scripts\pip.exe" install -r requirements.txt
if errorlevel 1 goto PIP_ERROR
goto CHECK_ENV

:NO_REQ
echo [WARN] requirements.txt not found. Skipping package installation.

:CHECK_ENV
REM 4. Check or create .env file
echo [3/4] Checking .env file...
if exist ".env" goto RUN_BOT

if exist ".env.example" goto COPY_ENV_EXAMPLE
> ".env" echo GOOGLE_APPLICATION_CREDENTIALS=service-account-key.json
>> ".env" echo DISCORD_WEBHOOK_URL=your_discord_webhook_url_here
echo [INFO] Created default .env file.
goto PROMPT_ENV

:COPY_ENV_EXAMPLE
copy ".env.example" ".env" >nul
echo [INFO] Created .env from .env.example.

:PROMPT_ENV
echo.
echo [ACTION REQUIRED] Fill in GOOGLE_APPLICATION_CREDENTIALS and DISCORD_WEBHOOK_URL
echo                   in .env, then run setup.bat again.
notepad ".env"
pause
exit /b 0

:RUN_BOT
REM Prevent API key env vars from interfering with Vertex AI service account auth
set "GEMINI_API_KEY="
set "GOOGLE_API_KEY="

REM 5. Run main.py
echo [4/4] Running main.py...
echo.
".venv\Scripts\python.exe" main.py
set "EXIT_CODE=%ERRORLEVEL%"

echo.
if %EXIT_CODE% equ 0 (
    echo [SUCCESS] Completed successfully.
) else (
    echo [FAILED] Exited with error code: %EXIT_CODE%
)
pause
exit /b %EXIT_CODE%

:NO_PYTHON
echo [ERROR] Python is not installed or not in PATH.
echo Install Python 3.10+ with "Add Python to PATH" checked, then run again.
pause
exit /b 1

:VENV_ERROR
echo [ERROR] Failed to create virtual environment.
pause
exit /b 1

:PIP_ERROR
echo [ERROR] Failed to install dependencies.
pause
exit /b 1