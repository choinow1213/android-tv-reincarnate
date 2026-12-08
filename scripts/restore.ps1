# Restore all disabled packages on the TV, re-enable stock Home, and optionally reset Private DNS.
# Usage: powershell -ExecutionPolicy Bypass -File .\scripts\restore.ps1 -TvHost <tv-ip> [-CleanYourTvPath ..\cleanyourtv] [-ResetDns]
param(
    [Parameter(Mandatory = $true)][string]$TvHost,
    [string]$CleanYourTvPath = (Join-Path (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)) 'cleanyourtv'),
    [switch]$ResetDns
)
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$env:TV_HOST = $TvHost
$py = Join-Path $CleanYourTvPath 'tools\venv\Scripts\python.exe'

Write-Host 'Re-enabling debloated packages...'
& (Join-Path $CleanYourTvPath 'tools\restore.ps1') -TvHost $TvHost (Join-Path $repo 'debloat.txt')

Write-Host 'Restoring stock Android TV launcher (com.google.android.tvlauncher)...'
& $py -I (Join-Path $CleanYourTvPath 'tools\tv.py') 'pm enable --user 0 com.google.android.tvlauncher'
& $py -I (Join-Path $CleanYourTvPath 'tools\tv.py') 'cmd package set-home-activity --user 0 com.google.android.tvlauncher/.MainActivity'

if ($ResetDns) {
    Write-Host 'Resetting Private DNS to opportunistic...'
    & $py -I (Join-Path $CleanYourTvPath 'tools\tv.py') 'settings put global private_dns_mode opportunistic'
}

Write-Host 'Restore complete.'
