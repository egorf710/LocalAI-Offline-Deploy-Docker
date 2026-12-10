
@echo off
chcp 65001 >nul
title Stop Docker Containers

set "PROJECT_DIR=%~dp0"

echo ==========================================
echo          STOPPING DOCKER
echo ==========================================
echo.

REM Check Docker CLI
where docker >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Docker is not installed or Docker CLI is missing!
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

REM Stop containers
echo.
echo Stopping containers...
cd /d "%PROJECT_DIR%"

docker compose down

if errorlevel 1 (
    echo.
    echo [ERROR] Failed to stop containers!
    pause
    exit /b 1
)

echo.
echo ==========================================
echo       CONTAINERS STOPPED SUCCESSFULLY
echo ==========================================
echo.

pause
exit /b 0
