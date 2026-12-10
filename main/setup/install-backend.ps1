# ==================================================
#          llama.cpp Backend Offline Installer
# ==================================================

$ErrorActionPreference = "Stop"

# ---------------- CONFIGURATION ----------------

$ScriptDirectory = $PSScriptRoot

$MainFolder = Split-Path -Parent $ScriptDirectory

$ComposeFile = Join-Path $MainFolder "docker-compose.yml"
$ComposeService = "localai"

$BackendDirectory = Join-Path $MainFolder "data\images"

$BackendContainerPath = "/tmp/llama-cpp-backend.tar"
$ContainerUser = "10001:10001"

$DockerTimeout = 240
$ContainerTimeout = 120

$ContainerId = $null
$LocationPushed = $false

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
        [Parameter(Mandatory = $true)]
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
    Write-WarningMessage "Docker Desktop will be started automatically."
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

    Write-Info "Starting Docker Desktop..."

    Start-Process -FilePath $DockerDesktop

    Write-Info "Waiting for Docker Engine..."

    $StartTime = Get-Date

    while ((Get-Date) - $StartTime -lt [TimeSpan]::FromSeconds($DockerTimeout)) {

        if (Test-DockerEngine) {
            Write-Success "Docker Engine successfully started."
            return
        }

        Start-Sleep -Seconds 3
    }

    throw "Docker Engine did not start within $DockerTimeout seconds."
}

# ---------------- MAIN INSTALLATION ----------------

try {

    Write-Host ""
    Write-Host "==================================================" -ForegroundColor Yellow
    Write-Host "          llama.cpp Backend Offline Installer" -ForegroundColor Yellow
    Write-Host "==================================================" -ForegroundColor Yellow
    Write-Host ""

    # 1. Check installation directory

    Write-Info "Checking installation directory..."

    if (!(Test-Path $ComposeFile)) {
        throw "docker-compose.yml not found: $ComposeFile"
    }

    if (!(Test-Path $BackendDirectory)) {
        throw "Backend directory not found: $BackendDirectory"
    }

    Write-Success "Installation directory: $MainFolder"

    # 2. Find backend archive

    Write-Info "Searching for llama-cpp-backend.tar..."

    $DefaultBackend = Join-Path $BackendDirectory "llama-cpp-backend.tar"

    if (Test-Path $DefaultBackend) {

        $BackendFile = (Resolve-Path $DefaultBackend).Path

        Write-Success "Default backend found: llama-cpp-backend.tar"
    }
    else {

        Write-WarningMessage "Default backend not found. Please select a backend."

        $BackendFiles = @(
            Get-ChildItem -Path $BackendDirectory -Filter "*.tar" -File |
            Sort-Object Name
        )

        if ($BackendFiles.Count -eq 0) {
            throw "No backend TAR archives found in $BackendDirectory"
        }

        Write-Host ""
        Write-Host "==================================================" -ForegroundColor Yellow
        Write-Host "                  SELECT BACKEND" -ForegroundColor Yellow
        Write-Host "==================================================" -ForegroundColor Yellow
        Write-Host ""

        for ($i = 0; $i -lt $BackendFiles.Count; $i++) {

            $Size = [math]::Round($BackendFiles[$i].Length / 1MB, 2)

            Write-Host "[$($i + 1)] $($BackendFiles[$i].Name) ($Size MB)"
        }

        Write-Host ""

        do {

            $Selection = Read-Host "Choose backend number"

            $SelectedNumber = 0

            $ValidInput = [int]::TryParse(
                $Selection,
                [ref]$SelectedNumber
            )

            if (
                !$ValidInput -or
                $SelectedNumber -lt 1 -or
                $SelectedNumber -gt $BackendFiles.Count
            ) {
                Write-Host "Invalid selection. Try again." -ForegroundColor Red
                $ValidInput = $false
            }

        } while (!$ValidInput)

        $BackendFile = $BackendFiles[$SelectedNumber - 1].FullName

        Write-Success "Selected backend: $($BackendFiles[$SelectedNumber - 1].Name)"
    }

    $BackendInfo = Get-Item $BackendFile

    Write-Info "Backend archive: $($BackendInfo.Name)"
    Write-Info "Archive size: $([math]::Round($BackendInfo.Length / 1MB, 2)) MB"

    # 3. Check Docker CLI

    Write-Info "Checking Docker installation..."

    if (!(Get-Command docker -ErrorAction SilentlyContinue)) {
        throw "Docker CLI is not installed or not available in PATH."
    }

    Write-Success "Docker CLI found."

    # 4. Check and start Docker Engine

    Write-Info "Checking Docker Engine..."

    if (!(Test-DockerEngine)) {
        Start-DockerEngine
    }
    else {
        Write-Success "Docker Engine is already running."
    }

    # 5. Check Docker Compose

    Write-Info "Checking Docker Compose..."

    Invoke-Docker -Arguments @("compose", "version")

    Write-Success "Docker Compose is available."

    # 6. Enter installation directory

    Push-Location $MainFolder
    $LocationPushed = $true

    # 7. Check LocalAI container

    Write-Info "Checking LocalAI container..."

    $ContainerId = docker compose -f $ComposeFile ps -q $ComposeService

    if ($LASTEXITCODE -ne 0) {
        throw "Unable to check LocalAI container."
    }

    $ContainerId = $ContainerId | Select-Object -First 1

    $ContainerRunning = $false

    if ($ContainerId) {

        $ContainerState = docker inspect -f "{{.State.Status}}" $ContainerId

        if ($LASTEXITCODE -ne 0) {
            throw "Unable to inspect LocalAI container."
        }

        if ($ContainerState -eq "running") {
            $ContainerRunning = $true
        }
    }

    # 8. Start LocalAI if necessary

    if (!$ContainerRunning) {

        Write-Info "LocalAI container is stopped."
        Write-Info "Starting LocalAI..."

        Invoke-Docker -Arguments @(
            "compose",
            "-f",
            $ComposeFile,
            "up",
            "-d",
            $ComposeService
        )

        Write-Info "Waiting for LocalAI container..."

        $StartTime = Get-Date

        while ((Get-Date) - $StartTime -lt [TimeSpan]::FromSeconds($ContainerTimeout)) {

            $ContainerId = docker compose -f $ComposeFile ps -q $ComposeService

            if ($LASTEXITCODE -eq 0 -and $ContainerId) {

                $ContainerId = $ContainerId | Select-Object -First 1

                $ContainerState = docker inspect -f "{{.State.Status}}" $ContainerId

                if ($LASTEXITCODE -eq 0 -and $ContainerState -eq "running") {
                    $ContainerRunning = $true
                    break
                }
            }

            Start-Sleep -Seconds 3
        }

        if (!$ContainerRunning) {
            throw "LocalAI container failed to start."
        }
    }

    Write-Success "LocalAI container is running."

    # 9. Copy backend archive

    Write-Info "Copying backend archive into container..."

    Invoke-Docker -Arguments @(
        "cp",
        $BackendFile,
        "${ContainerId}:${BackendContainerPath}"
    )

    Write-Success "Backend archive copied."

    # 10. Set permissions

    Write-Info "Setting archive permissions..."

    Invoke-Docker -Arguments @(
        "exec",
        "-u",
        "0:0",
        $ContainerId,
        "chmod",
        "644",
        $BackendContainerPath
    )

    # 11. Verify archive

    Write-Info "Verifying archive inside container..."

    Invoke-Docker -Arguments @(
        "exec",
        $ContainerId,
        "test",
        "-r",
        $BackendContainerPath
    )

    Write-Success "Backend archive is accessible."

    # 12. Install backend

    Write-Host ""
    Write-Info "Installing llama.cpp backend..."
    Write-Info "Please wait..."
    Write-Host ""

    Invoke-Docker -Arguments @(
        "exec",
        "-u",
        $ContainerUser,
        $ContainerId,
        "/local-ai",
        "backends",
        "install",
        "ocifile://$BackendContainerPath"
    )

    Write-Success "Backend installation command completed."

}
catch {

    Write-Host ""
    Write-Host "==================================================" -ForegroundColor Red
    Write-Host "              INSTALLATION FAILED" -ForegroundColor Red
    Write-Host "==================================================" -ForegroundColor Red

    Write-ErrorMessage $_.Exception.Message

}
finally {

    # 13. Stop LocalAI container

    if ($LocationPushed) {

        Write-Host ""
        Write-Info "Stopping LocalAI container..."

        try {

            if ($ContainerId) {

                $ContainerState = docker inspect -f "{{.State.Status}}" $ContainerId 2>$null

                if ($LASTEXITCODE -eq 0 -and $ContainerState -eq "running") {

                    Invoke-Docker -Arguments @(
                        "compose",
                        "-f",
                        $ComposeFile,
                        "stop",
                        $ComposeService
                    )
                    Invoke-Docker -Arguments @(
                        "compose",
                        "down"
                    )

                    Write-Success "LocalAI container stopped."
                }
                else {
                    Write-Info "LocalAI container is already stopped."
                }
            }
            else {
                Write-Info "LocalAI container was not started."
            }

        }
        catch {
            Write-WarningMessage "Could not stop LocalAI: $($_.Exception.Message)"
        }

        Pop-Location
    }
}

Write-Host ""

if ($Error.Count -gt 0) {
    # No additional action required.
}

Read-Host "Press Enter to exit"