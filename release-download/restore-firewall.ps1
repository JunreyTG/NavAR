$ErrorActionPreference = 'Stop'
$backup = Join-Path $PSScriptRoot 'firewall-backup.json'
if (Test-Path -LiteralPath $backup) {
    foreach ($ruleName in (Get-Content -LiteralPath $backup -Raw | ConvertFrom-Json)) {
        Enable-NetFirewallRule -Name $ruleName | Out-Null
    }
}
foreach ($ruleName in @('NavAR-WiFi-APK-8080','NavAR-WiFi-API-8000')) {
    if (Get-NetFirewallRule -Name $ruleName -ErrorAction SilentlyContinue) {
        Remove-NetFirewallRule -Name $ruleName
    }
}
