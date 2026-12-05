<#
.SYNOPSIS
    Dedicated rollback script for Plume Home customization (preserves stock launcher & existing backups).
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$TargetIp = "10.237.133.25",
    [int]$Port = 5555,
    [string]$AdbPath = "D:\SMART-TV-2.0\tools\platform-tools\adb.exe",
    [switch]$Execute
)

$ErrorActionPreference = "Stop"
$t = "${TargetIp}:${Port}"

if (-not $Execute) {
    Write-Host "[DRY-RUN] Would disable Plume HomeOverride, revoke WRITE_SECURE_SETTINGS, and leave stock launcher (com.google.android.tvlauncher) active on $t." -ForegroundColor Yellow
    return
}

& $AdbPath connect $t | Out-Null
$state = (& $AdbPath -s $t get-state 2>&1) -join ""
if ($state.Trim() -ne "device") { throw "TV not authorised at $t." }

if ($PSCmdlet.ShouldProcess($t, "Revert Plume HomeOverride to stock launcher")) {
    & $AdbPath -s $t shell settings delete secure enabled_accessibility_services
    & $AdbPath -s $t shell settings put secure accessibility_enabled 0
    & $AdbPath -s $t shell pm revoke dev.plume android.permission.WRITE_SECURE_SETTINGS
    & $AdbPath -s $t shell cmd package set-home-activity com.google.android.tvlauncher/.MainActivity
    Write-Host "Reverted Home to com.google.android.tvlauncher/.MainActivity." -ForegroundColor Green
}
