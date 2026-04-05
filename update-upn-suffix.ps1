# Bulk update UPN suffix for all users in a specific OU
# Run as Administrator on DC-01
# Update $NewSuffix and $OUPath to match your environment

$NewSuffix = '@musahissahghoutlook.onmicrosoft.com'
$OUPath    = 'OU=Users,DC=company,DC=org'

Write-Host "Updating UPN suffixes for users in $OUPath" -ForegroundColor Cyan
$users = Get-ADUser -Filter * -SearchBase $OUPath -Properties UserPrincipalName

foreach ($user in $users) {
    $newUPN = $user.SamAccountName + $NewSuffix
    Set-ADUser $user -UserPrincipalName $newUPN
    Write-Host "  Updated: $($user.SamAccountName) -> $newUPN" -ForegroundColor Green
}

Write-Host "`nDone. Run a delta sync to push changes to Azure:" -ForegroundColor Yellow
Write-Host "  Start-ADSyncSyncCycle -PolicyType Delta" -ForegroundColor White
