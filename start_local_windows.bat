@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
cd /d "%~dp0"

echo ========================================
echo   Tuimet Logistics - Local / LAN Server
echo ========================================

where python >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Python 3 is not installed. Please install from https://www.python.org/
    pause
    exit /b 1
)

if not exist "data" mkdir "data"

if not exist ".env" (
    for /f %%i in ('python -c "import secrets; print(secrets.token_hex(32))"') do set "SECRET=%%i"
    (
        echo TUIMET_ENV=production
        echo TUIMET_HOST=0.0.0.0
        echo TUIMET_PORT=8080
        echo TUIMET_DB_PATH=./data/tuimet.db
        echo TUIMET_TOKEN_SECRET=!SECRET!
        echo TUIMET_TOKEN_TTL_HOURS=72
        echo TUIMET_CORS_ORIGIN=*
    ) > ".env"
    echo [OK] Generated .env with random secret key (production mode, LAN enabled).
)

for /f "usebackq tokens=1,* delims==" %%A in (".env") do (
    if not "%%A"=="" if not "%%A:~0,1%"=="#" set "%%A=%%B"
)

for /f %%i in ('python -c "import socket; s=socket.socket(socket.AF_INET, socket.SOCK_DGRAM); s.connect(('8.8.8.8',80)); print(s.getsockname()[0]); s.close()" 2^>nul') do set "LAN_IP=%%i"
if "%LAN_IP%"=="" set "LAN_IP=YOUR_PC_IP"

echo.
echo   This PC:          http://127.0.0.1:%TUIMET_PORT%/
echo   Phones/Same WiFi: http://%LAN_IP%:%TUIMET_PORT%/
echo   Admin Console:    http://%LAN_IP%:%TUIMET_PORT%/admin
echo   Courier App:      http://%LAN_IP%:%TUIMET_PORT%/courier
echo   Database:         %TUIMET_DB_PATH%
echo.
echo If phone cannot open it, allow port %TUIMET_PORT% in Windows Firewall.
echo For internet customers (4G/5G), run: cloudflared tunnel --url http://127.0.0.1:%TUIMET_PORT%
echo Keep this window open while using the system. Press Ctrl+C to stop.
echo.

python backend\server.py
pause
