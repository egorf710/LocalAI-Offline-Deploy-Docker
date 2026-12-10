# ==================================================
#             Docker Images Offline Loader
# ==================================================

$ErrorActionPreference = "Stop"

# ---------------- CONFIGURATION ----------------

$ScriptDirectory = $PSScriptRoot

$MainFolder = Split-Path -Parent $ScriptDirectory

$ImagesDirectory = Join-Path $MainFolder "data\images"

$DockerTimeout = 240

$Images = @(
    "librechat.tar",
    "localai.tar",
    "mongo.tar"
)

# ---------------- FUNCTIONS ----------------

function Write-Info($Message) {
    Write-Host "[INFO] $Message" -ForegroundColor Cyan
}

function Write-Success($Message) {
    Write-Host "[OK] $Message" -ForegroundColor Green
}

function Write-WarningMessage($Message) {
    Write-Host "[WARNING] $Message" -ForegroundColor Yellow
}

function Write-ErrorMessage($Message) {
    Write-Host "[ERROR] $Message" -ForegroundColor Red
}

function Invoke-Docker {
    param(
        [string[]]$Arguments
    )

    & docker @Arguments

    if ($LASTEXITCODE -ne 0) {
        throw "Docker command failed: docker $($Arguments -join ' ')"
    }
}

function Test-DockerEngine {
    & docker info 2>$null | Out-Null
    return ($LASTEXITCODE -eq 0)
}

function Start-DockerEngine {

    Write-WarningMessage "DOCKER ENGINE IS NOT RUNNING!"
    Write-WarningMessage "Starting Docker Desktop..."

    Write-Host ""

    $DockerDesktopPaths = @(
        "$env:ProgramFiles\Docker\Docker\Docker Desktop.exe",
        "$env:LOCALAPPDATA\Programs\Docker\Docker\Docker Desktop.exe"
    )

    $DockerDesktop = $DockerDesktopPaths |
        Where-Object { Test-Path $_ } |
        Select-Object -First 1

    if (!$DockerDesktop) {
        throw "Docker Desktop executable not found."
    }

    Start-Process -FilePath $DockerDesktop

    Write-Info "Waiting for Docker Engine..."

    $StartTime = Get-Date

    while ((Get-Date) - $StartTime -lt [TimeSpan]::FromSeconds($DockerTimeout)) {

        if (Test-DockerEngine) {
            Write-Success "Docker Engine is running."
            return
        }

        Start-Sleep -Seconds 3
    }

    throw "Docker Engine did not start within $DockerTimeout seconds."
}

# ---------------- MAIN ----------------

$LoadedImages = @()

try {

    Write-Host ""
    Write-Host "==================================================" -ForegroundColor Yellow
    Write-Host "              DOCKER IMAGES OFFLINE LOADER" -ForegroundColor Yellow
    Write-Host "==================================================" -ForegroundColor Yellow
    Write-Host ""

    # 1. Check directory

    Write-Info "Checking images directory..."

    if (!(Test-Path $ImagesDirectory)) {
        throw "Images directory not found: $ImagesDirectory"
    }

    Write-Success "Images directory found."

    # 2. Check Docker CLI

    Write-Info "Checking Docker installation..."

    if (!(Get-Command docker -ErrorAction SilentlyContinue)) {
        throw "Docker CLI is not installed or not available in PATH."
    }

    Write-Success "Docker CLI found."

    # 3. Check Docker Engine

    Write-Info "Checking Docker Engine..."

    if (!(Test-DockerEngine)) {
        Start-DockerEngine
    }
    else {
        Write-Success "Docker Engine is already running."
    }

    # 4. Check all archives before loading

    Write-Info "Checking required archives..."

    foreach ($Image in $Images) {

        $ImagePath = Join-Path $ImagesDirectory $Image

        if (!(Test-Path $ImagePath)) {
            throw "Required archive not found: $ImagePath"
        }

        Write-Success "Found: $Image"
    }

    # 5. Load images

    Write-Host ""
    Write-Host "==================================================" -ForegroundColor Yellow
    Write-Host "                 LOADING IMAGES" -ForegroundColor Yellow
    Write-Host "==================================================" -ForegroundColor Yellow
    Write-Host ""

    foreach ($Image in $Images) {

        $ImagePath = Join-Path $ImagesDirectory $Image

        Write-Host ""
        Write-Info "Loading image: $Image"
        Write-Info "Please wait..."
        Write-Host ""

        Invoke-Docker -Arguments @(
            "load",
            "-i",
            $ImagePath
        )

        $LoadedImages += $Image

        Write-Success "$Image loaded successfully."
    }

    # 6. Success

    Write-Host ""
    Write-Host "==================================================" -ForegroundColor Green
    Write-Host "          ALL DOCKER IMAGES LOADED!" -ForegroundColor Green
    Write-Host "==================================================" -ForegroundColor Green
    Write-Host ""

    foreach ($Image in $LoadedImages) {
        Write-Success $Image
    }

    Write-Host ""
    Write-Success "All Docker images have been loaded successfully."

}
catch {

    Write-Host ""
    Write-Host "==================================================" -ForegroundColor Red
    Write-Host "              IMAGE LOADING FAILED" -ForegroundColor Red
    Write-Host "==================================================" -ForegroundColor Red

    Write-ErrorMessage $_.Exception.Message

    Write-Host ""
    Write-Host "Successfully loaded: $($LoadedImages.Count) / $($Images.Count)" -ForegroundColor Yellow

    exit 1
}

Write-Host ""
