# Generic restore helper: re-enable all packages from a debloat list, restore stock Home, and optionally reset Private DNS.
#
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\scripts\restore.ps1 -TvHost <tv-ip> -DebloatList <path> [-StockLauncher <package>] [-ResetDns]
param(
    [Parameter(Mandatory = $true)][string]$TvHost,
    [Parameter(Mandatory = $true)][string]$DebloatList,
    [string]$StockLauncher = 'com.google.android.tvlauncher',
    [string]$CleanYourTvPath = (Join-Path (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)) 'cleanyourtv'),
    [switch]$ResetDns
)
$ErrorActionPreference = 'Stop'
$env:TV_HOST = $TvHost
$py = Join-Path $CleanYourTvPath 'tools\venv\Scripts\python.exe'

Write-Host "Re-enabling packages from $DebloatList..."
& (Join-Path $CleanYourTvPath 'tools\restore.ps1') -TvHost $TvHost $DebloatList

if ($StockLauncher) {
    Write-Host "Re-enabling stock launcher ($StockLauncher) and restoring default Home..."
    & $py -I (Join-Path $CleanYourTvPath 'tools\tv.py') "pm enable --user 0 $StockLauncher"
    $resolved = (& $py -I (Join-Path $CleanYourTvPath 'tools\tv.py') "cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME $StockLauncher") | Select-Object -Last 1
    if ($resolved -match '/') {
        & $py -I (Join-Path $CleanYourTvPath 'tools\tv.py') "cmd package set-home-activity --user 0 $($resolved.Trim())"
    }
}

if ($ResetDns) {
    Write-Host 'Resetting Private DNS to opportunistic...'
    & $py -I (Join-Path $CleanYourTvPath 'tools\tv.py') 'settings put global private_dns_mode opportunistic'
}

Write-Host 'Restore complete.'
