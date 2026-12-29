# Backs up settings, chat history and uploads to .\backups (brief downtime).
# Note: the archive contains config.json, including any API keys you entered.
. "$PSScriptRoot\common.ps1"

$image = Get-Setting 'VANE_IMAGE'
Invoke-Compose stop
try     { $file = New-VolumeArchive $image }
finally { Invoke-Compose start }
if (-not (Wait-Vane)) { Write-Warning 'Vane did not answer after the backup. Check: docker logs vane' }
Write-Host "Backup written: $file"
