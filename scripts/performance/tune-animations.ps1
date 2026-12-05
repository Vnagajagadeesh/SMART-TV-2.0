<#
.SYNOPSIS
    Safe animation scale tuner for snappier Android TV 11 navigation (with rollback).
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true)]
    [string]$TargetIp,
    [int]$Port = 5555,
    [string]$AdbPath = "adb",
    [ValidateRange(0.0, 1.0)]
    [double]$Scale = 0.5,
    [switch]$RestoreDefaults,
    [switch]$Execute
)

$ErrorActionPreference = "Stop"
$val = if ($RestoreDefaults) { 1.0 } else { $Scale }
$target = "${TargetIp}:${Port}"

if (-not $Execute) {
    Write-Host "[DRY-RUN] Would set window/transition/animator scales to $val on $target" -ForegroundColor Yellow
    return
}

$state = (& $AdbPath -s $target get-state 2>&1) -join ""
if ($state.Trim() -ne "device") { throw "TV not authorised at $target." }

if ($PSCmdlet.ShouldProcess($target, "Set animation scales to $val")) {
    & $AdbPath -s $target shell settings put global window_animation_scale $val
    & $AdbPath -s $target shell settings put global transition_animation_scale $val
    & $AdbPath -s $target shell settings put global animator_duration_scale $val
    Write-Host "Animation scales updated to $val on $target." -ForegroundColor Green
}
