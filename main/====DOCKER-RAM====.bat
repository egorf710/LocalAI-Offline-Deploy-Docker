
@echo off
setlocal

set "SCRIPT=%~dp0setup\dockerram.ps1"

echo ============================================================
echo          DOCKER - CONFIGURE WSL MEMORY LIMIT
echo ============================================================
echo.

if not exist "%SCRIPT%" (
    echo ERROR: PowerShell script was not found:
    echo "%SCRIPT%"
    echo.
    pause
    exit /b 1
)

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%"
set "EXIT_CODE=%ERRORLEVEL%"

echo.
if not "%EXIT_CODE%"=="0" (
    echo The memory configuration script finished with an error.
) else (
    echo The memory configuration script has finished.
)

pause
exit /b %EXIT_CODE%
