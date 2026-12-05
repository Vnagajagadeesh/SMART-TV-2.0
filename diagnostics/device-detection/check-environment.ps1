<#
.SYNOPSIS
    Read-only Windows 11 environment and ADB readiness check for SMART TV 2.0.
.DESCRIPTION
    Checks PowerShell, Python, Git, ADB binary availability, and active Wi-Fi/LAN adapter
    without modifying system state or scanning arbitrary network hosts.
#>
[CmdletBinding()]
param(
    [string]$OutputJson = ""
)

$ErrorActionPreference = "Stop"
if (-not $OutputJson) { $OutputJson = Join-Path $PSScriptRoot "..\..\reports\environment-check.json" }

function Find-AdbPath {
    $cmd = Get-Command adb -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }

    $candidates = @(
        (Join-Path $env:LOCALAPPDATA "Android\Sdk\platform-tools\adb.exe"),
        "C:\platform-tools\adb.exe",
        "C:\adb\adb.exe",
        (Join-Path $PSScriptRoot "..\..\tools\platform-tools\adb.exe")
    )
    foreach ($p in $candidates) {
        if (Test-Path $p) { return $p }
    }
    return $null
}

$adbPath = Find-AdbPath
$adbVersion = $null
if ($adbPath) {
    $adbVersion = (& $adbPath version 2>&1 | Select-Object -First 1) -as [string]
}

$wifiAdapters = Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue |
    Where-Object { $_.IPAddress -notlike "127.*" -and $_.IPAddress -notlike "169.254.*" } |
    Select-Object InterfaceAlias, IPAddress, PrefixLength

$result = [ordered]@{
    timestamp        = (Get-Date).ToString("o")
    os               = [System.Environment]::OSVersion.VersionString
    powershell       = $PSVersionTable.PSVersion.ToString()
    python_available = [bool](Get-Command python -ErrorAction SilentlyContinue)
    git_available    = [bool](Get-Command git -ErrorAction SilentlyContinue)
    adb_found        = [bool]$adbPath
    adb_path         = $adbPath
    adb_version      = $adbVersion
    active_ipv4      = @($wifiAdapters)
    status           = if ($adbPath) { "READY" } else { "ADB_MISSING" }
    guidance         = if ($adbPath) {
        "ADB is available. Obtain user approval before connecting to the TV."
    } else {
        "ADB not found. Install official Android Platform Tools (https://developer.android.com/tools/releases/platform-tools) with user approval."
    }
}

$outDir = Split-Path -Parent $OutputJson
if (-not (Test-Path $outDir)) { New-Item -ItemType Directory -Force -Path $outDir | Out-Null }
$result | ConvertTo-Json -Depth 5 | Set-Content -Path $OutputJson -Encoding UTF8

Write-Host "Environment Check Complete -> $OutputJson" -ForegroundColor Cyan
$result | Format-List
