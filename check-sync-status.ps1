# Check Microsoft Entra Connect sync status
# Run as Administrator on DC-01

Import-Module "C:\Program Files\Microsoft Azure AD Sync\Bin\ADSync\ADSync.psd1"

Write-Host "=== ADSync Service Status ===" -ForegroundColor Cyan
Get-Service ADSync | Select-Object Name, Status, StartType

Write-Host "`n=== Sync Scheduler ===" -ForegroundColor Cyan
Get-ADSyncScheduler | Select-Object `
    NextSyncCycleStartTimeInUTC, `
    CurrentlyRunning, `
    SyncCycleEnabled, `
    SchedulerSuspended

Write-Host "`n=== Last Sync Run ===" -ForegroundColor Cyan
Get-ADSyncConnectorRunStatus | Select-Object -First 5
