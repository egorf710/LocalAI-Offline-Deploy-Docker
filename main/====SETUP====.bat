@echo off
chcp 65001 >nul
title Offline Docker Installer

echo ==========================================
echo          OFFLINE DOCKER INSTALLER
echo ==========================================
echo.

echo [1/2] Loading Docker images...
echo.

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup/load-images.ps1"

if errorlevel 1 (
    echo.
    echo [ERROR] Docker images loading failed!
    echo Backend installation will not be started.
    echo.
    pause
    exit /b 1
)

echo.
echo ==========================================
echo Docker images loaded successfully!
echo ==========================================
echo.

echo [2/2] Installing LocalAI backend...
echo.

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup/install-backend.ps1"

if errorlevel 1 (
    echo.
    echo [ERROR] Backend installation failed!
    echo.
    pause
    exit /b 1
)

echo.
echo ==========================================
echo       INSTALLATION COMPLETED!
echo ==========================================
echo.

pause
exit /b 0
