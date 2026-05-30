# ============================================================
# Build script: compile install-agent.ps1 into a standalone .exe
# Requires: Install-Module -Name ps2exe -Scope CurrentUser
# ============================================================

param(
    [string]$OutputName = "AgentInstaller.exe"
)

$ErrorActionPreference = "Stop"

# Check ps2exe
if (!(Get-Module -ListAvailable -Name ps2exe)) {
    Write-Host "[!] ps2exe not found. Installing..." -ForegroundColor Yellow
    Install-Module -Name ps2exe -Scope CurrentUser -Force -SkipPublisherCheck
}
Import-Module ps2exe

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$source = Join-Path $scriptDir "install-agent.ps1"
$output = Join-Path $scriptDir $OutputName

if (!(Test-Path $source)) {
    Write-Host "[X] install-agent.ps1 not found in current directory" -ForegroundColor Red
    exit 1
}

Write-Host "[*] Building $OutputName ..." -ForegroundColor Cyan

Invoke-PS2EXE `
    -InputFile $source `
    -OutputFile $output `
    -Title "Agent Installer" `
    -Description "One-click Claude Code + Hermes Agent installer" `
    -Company "goujianghai" `
    -Version "2.0.0" `
    -RequireAdmin `
    -NoConsole `
    -Icon ""

if (Test-Path $output) {
    $sizeMB = [math]::Round((Get-Item $output).Length / 1MB, 2)
    Write-Host "[OK] Built: $output ($sizeMB MB)" -ForegroundColor Green
} else {
    Write-Host "[X] Build failed" -ForegroundColor Red
    exit 1
}
