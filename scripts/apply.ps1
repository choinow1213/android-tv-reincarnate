# Generic helper: bootstrap Gathin23/cleanyourtv, apply a debloat list, optional Private DNS,
# and build/install the Apple TV-style launcher for ANY Android TV / Google TV (SDK 26+).
#
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\scripts\apply.ps1 -TvHost <tv-ip> -DebloatList <path> [-LauncherConfig <config.xml>] [-HomeKeyService] [-InputKeyService] [-EnablePrivateDns]
param(
    [Parameter(Mandatory = $true)][string]$TvHost,
    [Parameter(Mandatory = $true)][string]$DebloatList,
    [string]$LauncherConfig = '',
    [string]$CleanYourTvPath = (Join-Path (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)) 'cleanyourtv'),
    [switch]$HomeKeyService,
    [switch]$InputKeyService,
    [switch]$EnablePrivateDns
)
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $DebloatList)) {
    throw "Debloat list not found: $DebloatList"
}

if (-not (Test-Path $CleanYourTvPath)) {
    Write-Host "Cloning Gathin23/cleanyourtv into $CleanYourTvPath..."
    git clone https://github.com/Gathin23/cleanyourtv $CleanYourTvPath
}

$py = Join-Path $CleanYourTvPath 'tools\venv\Scripts\python.exe'
if (-not (Test-Path $py)) {
    Write-Host 'Creating tools\venv and installing Python requirements...'
    python -m venv (Join-Path $CleanYourTvPath 'tools\venv')
    & (Join-Path $CleanYourTvPath 'tools\venv\Scripts\pip.exe') install -r (Join-Path $CleanYourTvPath 'tools\requirements.txt')
}

Write-Host "Applying debloat list: $DebloatList"
& (Join-Path $CleanYourTvPath 'tools\disable.ps1') -TvHost $TvHost $DebloatList

if ($EnablePrivateDns) {
    Write-Host 'Setting AdGuard Private DNS (dns.adguard-dns.com)...'
    $env:TV_HOST = $TvHost
    & $py -I (Join-Path $CleanYourTvPath 'tools\tv.py') 'settings put global private_dns_specifier dns.adguard-dns.com'
    & $py -I (Join-Path $CleanYourTvPath 'tools\tv.py') 'settings put global private_dns_mode hostname'
}

if ($LauncherConfig) {
    if (-not (Test-Path -LiteralPath $LauncherConfig)) {
        throw "Launcher config.xml not found: $LauncherConfig"
    }
    Write-Host "Copying $LauncherConfig -> cleanyourtv launcher config.xml..."
    Copy-Item -Force -LiteralPath $LauncherConfig (Join-Path $CleanYourTvPath 'launcher\app\src\main\res\values\config.xml')
}

$installArgs = @('-TvHost', $TvHost)
if ($HomeKeyService) { $installArgs += '-HomeKeyService' }
if ($InputKeyService) { $installArgs += '-InputKeyService' }

Write-Host 'Building and installing launcher...'
& (Join-Path $CleanYourTvPath 'launcher\build-and-install.ps1') @installArgs

Write-Host 'Done! Remember to turn USB/Wireless debugging OFF, revoke authorizations, reboot, and verify with tools\adb-closed.py.'
