<#
.SYNOPSIS
    Restores pre-change Home configuration and animation scales on Realme AI PONT.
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
    Write-Host "[DRY-RUN] Would restore animation scales (1.0 / 1.0 / null), disable Plume HomeOverride, and revoke WRITE_SECURE_SETTINGS on $t." -ForegroundColor Yellow
    return
}

& $AdbPath connect $t | Out-Null
$state = (& $AdbPath -s $t get-state 2>&1) -join ""
if ($state.Trim() -ne "device") { throw "TV not authorised at $t." }

if ($PSCmdlet.ShouldProcess($t, "Restore stock Home behavior and animation scales")) {
    & $AdbPath -s $t shell settings delete secure enabled_accessibility_services
    & $AdbPath -s $t shell settings put secure accessibility_enabled 0
    & $AdbPath -s $t shell pm revoke dev.plume android.permission.WRITE_SECURE_SETTINGS
    & $AdbPath -s $t shell settings put global window_animation_scale 1.0
    & $AdbPath -s $t shell settings put global transition_animation_scale 1.0
    & $AdbPath -s $t shell settings delete global animator_duration_scale
    Write-Host "Restored original Home behavior and animation scales on $t." -ForegroundColor Green
}
