# Apply debloat list, optional AdGuard Private DNS, and build/install the Apple TV-style launcher.
# Usage: powershell -ExecutionPolicy Bypass -File .\scripts\apply.ps1 -TvHost <tv-ip> [-CleanYourTvPath ..\cleanyourtv] [-EnablePrivateDns]
param(
    [Parameter(Mandatory = $true)][string]$TvHost,
    [string]$CleanYourTvPath = (Join-Path (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)) 'cleanyourtv'),
    [switch]$EnablePrivateDns
)
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot

if (-not (Test-Path $CleanYourTvPath)) {
    Write-Host "Cloning Gathin23/cleanyourtv into $CleanYourTvPath..."
    git clone https://github.com/Gathin23/cleanyourtv $CleanYourTvPath
}

$py = Join-Path $CleanYourTvPath 'tools\venv\Scripts\python.exe'
if (-not (Test-Path $py)) {
    Write-Host 'Creating tools\venv and installing requirements...'
    python -m venv (Join-Path $CleanYourTvPath 'tools\venv')
    & (Join-Path $CleanYourTvPath 'tools\venv\Scripts\pip.exe') install -r (Join-Path $CleanYourTvPath 'tools\requirements.txt')
}

Write-Host 'Applying debloat list...'
& (Join-Path $CleanYourTvPath 'tools\disable.ps1') -TvHost $TvHost (Join-Path $repo 'debloat.txt')

if ($EnablePrivateDns) {
    Write-Host 'Setting AdGuard Private DNS (dns.adguard-dns.com)...'
    $env:TV_HOST = $TvHost
    & $py -I (Join-Path $CleanYourTvPath 'tools\tv.py') 'settings put global private_dns_specifier dns.adguard-dns.com'
    & $py -I (Join-Path $CleanYourTvPath 'tools\tv.py') 'settings put global private_dns_mode hostname'
}

Write-Host 'Copying customized launcher config.xml...'
Copy-Item -Force (Join-Path $repo 'launcher-config\config.xml') (Join-Path $CleanYourTvPath 'launcher\app\src\main\res\values\config.xml')

Write-Host 'Building and installing launcher with HomeKeyService...'
& (Join-Path $CleanYourTvPath 'launcher\build-and-install.ps1') -TvHost $TvHost -HomeKeyService

Write-Host 'Done! Remember to turn USB debugging OFF, revoke authorizations, and reboot the TV.'
