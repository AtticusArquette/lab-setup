#Requires -RunAsAdministrator
# 1. Chocolatey
if (-not (Get-Command choco -ErrorAction SilentlyContinue)) {
  Set-ExecutionPolicy Bypass -Scope Process -Force
  [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
  iex ((New-Object Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
}
# 2. Apps (PowerShell 7 needs --ignore-dependencies on Win11)
choco install "$PSScriptRoot\packages.config" -y --ignore-dependencies
# 3. WSL config + Ubuntu
Copy-Item "$PSScriptRoot\wslconfig" "$env:USERPROFILE\.wslconfig" -Force
wsl --install -d Ubuntu-26.04
# 4. OneDrive block
New-Item 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\OneDrive' -Force | Out-Null
Set-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\OneDrive' DisableFileSyncNGSC 1 -Type DWord
Write-Host "Done. Install Surfshark with winget (non-admin): winget install -e --id Surfshark.Surfshark"
