# Replaces ALL current Vane data with the content of a backup.
#   .\restore.ps1 -File .\backups\vane-data-YYYYMMDD-HHMMSS.tar.gz
param([Parameter(Mandatory)][string]$File)
. "$PSScriptRoot\common.ps1"

$image = Get-Setting 'VANE_IMAGE'
Invoke-Compose stop
$safety = New-VolumeArchive $image
Write-Host "Current data saved first: $safety"
Restore-VolumeArchive $image $File
Invoke-Compose up -d
if (-not (Wait-Vane)) { throw 'Vane did not answer after restore. Check: docker logs vane' }
Write-Host 'Restore complete.'
