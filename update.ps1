# Updates Vane and keeps the data. Rolls back image and data if the new one fails.
#   .\update.ps1                                        newest build of the current tag
#   .\update.ps1 -Image itzcrazykns1337/vane:v1.12.2    switch to a specific version
param([string]$Image, [int]$HealthTimeout = 180)
. "$PSScriptRoot\common.ps1"

$current = Get-Setting 'VANE_IMAGE'
if (-not $Image) {
    # After a rollback .env points at a local tag, which cannot be pulled.
    $Image = if ($current -like 'vane-rollback:*') { 'itzcrazykns1337/vane:latest' } else { $current }
}

# Keep the running image under its own tag, so the pull cannot orphan it.
$oldId    = (Invoke-Docker inspect vane --format '{{.Image}}').Trim()
$rollback = "vane-rollback:$(Get-Date -Format 'yyyyMMdd-HHmmss')"
Invoke-Docker tag $oldId $rollback

# Pull while the old version is still running; a failed download changes nothing.
Invoke-Docker pull $Image
$newId = (Invoke-Docker image inspect $Image --format '{{.Id}}').Trim()
if ($newId -eq $oldId) {
    Invoke-Docker rmi $rollback | Out-Null
    Set-Setting 'VANE_IMAGE' $Image
    Invoke-Compose up -d
    if (-not (Wait-Vane $HealthTimeout)) { throw 'Vane did not answer. Check: docker logs vane' }
    Write-Host 'Already up to date.'
    return
}

Invoke-Compose stop
$backup = New-VolumeArchive $rollback
Write-Host "Backup written: $backup"

Set-Setting 'VANE_IMAGE' $Image
$healthy = $false
try {
    Invoke-Compose up -d
    $healthy = Wait-Vane $HealthTimeout
} catch { Write-Warning $_ }

if ($healthy) {
    Write-Host "Updated to $Image. Previous image kept as $rollback"
    return
}

Write-Warning 'New version failed. Rolling back image and data.'
Invoke-Compose stop
Restore-VolumeArchive $rollback $backup
Set-Setting 'VANE_IMAGE' $rollback
Invoke-Compose up -d
if (-not (Wait-Vane)) { throw "Rollback did not answer either. Data backup: $backup" }
throw "Update failed; the previous version is running again ($rollback)."
