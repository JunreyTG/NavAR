$ErrorActionPreference = 'Stop'
$currentUser = [Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $currentUser.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Run this script as Administrator to enable same-Wi-Fi downloads.'
}
$downloadAddress = '192.168.0.47'
$downloadProgram = 'C:\Python314\python.exe'
$apiListener = Get-NetTCPConnection -LocalPort 8000 -State Listen | Select-Object -First 1
$apiProgram = (Get-Process -Id $apiListener.OwningProcess).Path
$health = Invoke-RestMethod -Uri "http://${downloadAddress}:8000/" -TimeoutSec 10
if ($health.status -ne 'online' -or $health.app -notmatch 'NavAR') {
    throw 'The expected NavAR backend is not running on port 8000.'
}
$plans = @(
    @{ Name='NavAR-WiFi-APK-8080'; Port=8080; Program=$downloadProgram },
    @{ Name='NavAR-WiFi-API-8000'; Port=8000; Program=$apiProgram }
)
$replacedRules = @()
foreach ($plan in $plans) {
    # Replace only Windows-generated TCP query blocks for the exact running
    # executables. Other Python programs, UDP blocks and firewall rules stay.
    $blocks = Get-NetFirewallRule -DisplayName '*Python*' -ErrorAction SilentlyContinue | Where-Object {
        $_.Enabled -eq 'True' -and $_.Direction -eq 'Inbound' -and $_.Action -eq 'Block' -and $_.Name.StartsWith('TCP Query User{')
    }
    foreach ($block in $blocks) {
        $application = $block | Get-NetFirewallApplicationFilter
        if ($application.Program -eq $plan.Program) {
            $replacedRules += $block.Name
        }
    }
    if (-not (Get-NetFirewallRule -Name $plan.Name -ErrorAction SilentlyContinue)) {
        New-NetFirewallRule -Name $plan.Name -DisplayName $plan.Name -Direction Inbound -Action Allow -Protocol TCP -LocalPort $plan.Port -Program $plan.Program -LocalAddress $downloadAddress -RemoteAddress LocalSubnet -InterfaceAlias 'Wi-Fi' -Profile Any | Out-Null
    }
}
$backup = Join-Path $PSScriptRoot 'firewall-backup.json'
if (-not (Test-Path -LiteralPath $backup)) { ConvertTo-Json -InputObject @($replacedRules | Select-Object -Unique) | Set-Content -LiteralPath $backup }
foreach ($ruleName in ($replacedRules | Select-Object -Unique)) { Disable-NetFirewallRule -Name $ruleName | Out-Null }
'Same-Wi-Fi access enabled for NavAR ports 8080 and 8000.' | Set-Content -LiteralPath (Join-Path $PSScriptRoot 'firewall-status.log')
