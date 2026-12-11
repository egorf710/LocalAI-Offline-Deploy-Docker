# Configure the WSL 2 memory limit to the total installed physical RAM.
# This sets an upper limit; it does not reserve or immediately allocate all RAM.

$ErrorActionPreference = "Stop"

try {
    $computer = Get-CimInstance -ClassName Win32_ComputerSystem
    $totalBytes = [double]$computer.TotalPhysicalMemory

    if ($totalBytes -le 0) {
        throw "Unable to determine the installed physical memory."
    }

    # WSL accepts memory limits such as 16GB. Round down to whole GiB
    # to avoid configuring a value greater than the installed RAM.
    $totalGiB = [math]::Floor($totalBytes / 1GB)

    if ($totalGiB -lt 1) {
        throw "The detected RAM is less than 1 GB. Cannot configure the WSL memory limit."
    }

    $memoryValue = "${totalGiB}GB"
    $configPath = Join-Path $env:USERPROFILE ".wslconfig"

    Write-Host ""
    Write-Host "Detected physical RAM: $([math]::Round($totalBytes / 1GB, 2)) GB"
    Write-Host "New WSL 2 memory limit: $memoryValue"
    Write-Host "Configuration file: $configPath"
    Write-Host ""

    if (Test-Path -LiteralPath $configPath) {
        $backupPath = "$configPath.backup-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
        Copy-Item -LiteralPath $configPath -Destination $backupPath
        Write-Host "Existing configuration backed up to: $backupPath"
        $lines = [System.Collections.Generic.List[string]]::new()
        foreach ($line in [System.IO.File]::ReadAllLines($configPath)) {
            $lines.Add($line)
        }
    }
    else {
        $lines = [System.Collections.Generic.List[string]]::new()
    }

    # Find the [wsl2] section.
    $sectionStart = -1
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match '^\s*\[wsl2\]\s*(?:[#;].*)?$') {
            $sectionStart = $i
            break
        }
    }

    if ($sectionStart -lt 0) {
        if ($lines.Count -gt 0 -and $lines[$lines.Count - 1] -ne "") {
            $lines.Add("")
        }
        $lines.Add("[wsl2]")
        $lines.Add("memory=$memoryValue")
    }
    else {
        # Find the end of the [wsl2] section.
        $sectionEnd = $lines.Count
        for ($i = $sectionStart + 1; $i -lt $lines.Count; $i++) {
            if ($lines[$i] -match '^\s*\[.+\]\s*(?:[#;].*)?$') {
                $sectionEnd = $i
                break
            }
        }

        # Replace an existing memory setting and remove duplicate memory entries.
        $memoryLine = -1
        for ($i = $sectionStart + 1; $i -lt $sectionEnd; $i++) {
            if ($lines[$i] -match '^\s*memory\s*=') {
                if ($memoryLine -lt 0) {
                    $memoryLine = $i
                    $lines[$i] = "memory=$memoryValue"
                }
                else {
                    $lines.RemoveAt($i)
                    $i--
                    $sectionEnd--
                }
            }
        }

        if ($memoryLine -lt 0) {
            $lines.Insert($sectionEnd, "memory=$memoryValue")
        }
    }

    $content = [string]::Join([Environment]::NewLine, $lines) + [Environment]::NewLine
    [System.IO.File]::WriteAllText(
        $configPath,
        $content,
        [System.Text.UTF8Encoding]::new($false)
    )

    Write-Host "The WSL configuration has been updated successfully." -ForegroundColor Green
    Write-Host ""
    Write-Host "IMPORTANT:"
    Write-Host "- The limit applies to the WSL 2 virtual machine and is shared by WSL 2 distributions."
    Write-Host "- It is an upper limit, not an immediate reservation of all installed RAM."
    Write-Host "- This setting applies to Docker Desktop when it uses the WSL 2 engine."
    Write-Host "- Docker Desktop using Hyper-V or Docker VMM is not controlled by this file."
    Write-Host ""

    $answer = Read-Host "Run 'wsl --shutdown' now to apply the setting? This will stop WSL and Docker containers. (Y/N)"
    if ($answer -match '^(Y|YES|Д|ДА)$') {
        $wsl = Get-Command wsl.exe -ErrorAction SilentlyContinue
        if ($null -eq $wsl) {
            Write-Warning "wsl.exe was not found. Restart Windows or apply the setting manually later."
        }
        else {
            & wsl.exe --shutdown
            if ($LASTEXITCODE -eq 0) {
                Write-Host "WSL has been shut down. Start Docker Desktop again." -ForegroundColor Green
            }
            else {
                Write-Warning "Could not shut down WSL automatically. Restart WSL or Windows to apply the setting."
            }
        }
    }
    else {
        Write-Host "The configuration is saved. Restart WSL or Windows later to apply it."
    }

    Write-Host ""
    Write-Host "Done."
}
catch {
    Write-Host ""
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
