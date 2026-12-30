# Shared helpers. Dot-sourced by the other scripts.
$ErrorActionPreference = 'Stop'
$Root      = $PSScriptRoot
$EnvFile   = Join-Path $Root '.env'
$BackupDir = Join-Path $Root 'backups'
$Volume    = 'vane-data'

# First run after cloning: start from the template.
if (-not (Test-Path $EnvFile)) {
    Copy-Item (Join-Path $Root '.env.example') $EnvFile
    Write-Host "Created .env from .env.example. Edit it to change port or LM Studio address."
}

function Invoke-Docker {
    & docker @args
    if ($LASTEXITCODE -ne 0) { throw "docker $($args -join ' ') failed (exit $LASTEXITCODE)" }
}

function Invoke-Compose {
    Invoke-Docker compose --project-directory $Root @args
}

function Get-Setting([string]$Name) {
    $line = Get-Content $EnvFile | Where-Object { $_ -match "^$Name=" } | Select-Object -First 1
    if (-not $line) { throw "$Name is missing from $EnvFile" }
    $line.Substring($Name.Length + 1).Trim()
}

function Set-Setting([string]$Name, [string]$Value) {
    (Get-Content $EnvFile) -replace "^$Name=.*", "$Name=$Value" | Set-Content $EnvFile
}

function Wait-Vane([int]$Seconds = 180) {
    $url = "http://127.0.0.1:$(Get-Setting 'VANE_PORT')/api/providers"
    $end = (Get-Date).AddSeconds($Seconds)
    while ((Get-Date) -lt $end) {
        try {
            Invoke-WebRequest $url -UseBasicParsing -TimeoutSec 5 | Out-Null
            return $true
        } catch { Start-Sleep -Seconds 3 }
    }
    $false
}

# Archives the data volume. Vane must be stopped so the SQLite file is consistent.
function New-VolumeArchive([string]$Image) {
    New-Item -ItemType Directory -Force $BackupDir | Out-Null
    $name = "vane-data-$(Get-Date -Format 'yyyyMMdd-HHmmss').tar.gz"
    Invoke-Docker run --rm --entrypoint tar -v "${Volume}:/data:ro" -v "${BackupDir}:/backup" $Image -czf "/backup/$name" -C /data . | Out-Host
    Join-Path $BackupDir $name
}

# Replaces the volume contents with an archive. The archive is checked first.
function Restore-VolumeArchive([string]$Image, [string]$File) {
    $full = (Resolve-Path $File).Path
    $dir  = Split-Path $full
    $leaf = Split-Path $full -Leaf
    Invoke-Docker run --rm --entrypoint tar -v "${dir}:/backup:ro" $Image -tzf "/backup/$leaf" | Out-Null
    Invoke-Docker run --rm --entrypoint sh -v "${Volume}:/data" -v "${dir}:/backup:ro" $Image -c 'find /data -mindepth 1 -delete && tar -xzf "/backup/$1" -C /data' sh $leaf | Out-Host
}
