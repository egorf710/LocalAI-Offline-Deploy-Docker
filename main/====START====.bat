
@echo off
chcp 65001 >nul
title Start Docker Containers

set "PROJECT_DIR=%~dp0"

echo ==========================================
echo          STARTING DOCKER
echo ==========================================
echo.

REM Check Docker CLI
where docker >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Docker is not installed or Docker CLI is missing!
    echo Install Docker Desktop first.
    pause
    exit /b 1
)

echo [OK] Docker CLI found.

REM Check Docker Engine
docker info >nul 2>&1
if not errorlevel 1 goto ENGINE_READY

echo.
echo [WARNING] Docker Engine is not running.
echo Trying to start Docker Desktop...

set "DOCKER_DESKTOP="

if exist "%ProgramFiles%\Docker\Docker\Docker Desktop.exe" (
    set "DOCKER_DESKTOP=%ProgramFiles%\Docker\Docker\Docker Desktop.exe"
)

if exist "%LOCALAPPDATA%\Programs\Docker\Docker\Docker Desktop.exe" (
    set "DOCKER_DESKTOP=%LOCALAPPDATA%\Programs\Docker\Docker\Docker Desktop.exe"
)

if not defined DOCKER_DESKTOP (
    echo [ERROR] Docker Desktop was not found!
    echo Docker CLI exists, but Docker Desktop is missing.
    pause
    exit /b 1
)

start "" "%DOCKER_DESKTOP%"

echo Waiting for Docker Engine...

set /a COUNT=0

:WAIT_ENGINE
docker info >nul 2>&1
if not errorlevel 1 goto ENGINE_READY

set /a COUNT+=1
if %COUNT% GEQ 60 goto ENGINE_TIMEOUT

timeout /t 5 /nobreak >nul
goto WAIT_ENGINE

:ENGINE_TIMEOUT
echo.
echo [ERROR] Docker Engine did not start within 5 minutes.
pause
exit /b 1

:ENGINE_READY
echo.
echo [OK] Docker Engine is running.

REM Check Docker Compose
docker compose version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Docker Compose is unavailable!
    pause
    exit /b 1
)

REM Start containers
echo.
echo Starting containers...
cd /d "%PROJECT_DIR%"

docker compose up -d

if errorlevel 1 (
    echo.
    echo [ERROR] Failed to start containers!
    pause
    exit /b 1
)

echo.
echo ==========================================
echo       CONTAINERS STARTED SUCCESSFULLY
echo ==========================================
echo.

docker compose ps

echo.
echo Opening LibreChat in browser... [http://localhost:3080]
start "" "http://localhost:3080"

pause
exit /b 0
