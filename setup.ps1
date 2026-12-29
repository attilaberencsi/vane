# First install, or recreate the container after it was removed. Safe to re-run.
. "$PSScriptRoot\common.ps1"

Invoke-Docker volume create $Volume | Out-Null
Invoke-Compose up -d
if (-not (Wait-Vane)) { throw 'Vane did not answer. Check: docker logs vane' }
Write-Host "Vane is running at http://localhost:$(Get-Setting 'VANE_PORT')"
