<#
.SYNOPSIS
    Restores pre-change Home configuration (preserving unrelated accessibility services) and animation scales.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true)]
    [string]$TargetIp,
    [int]$Port = 5555,
    [string]$AdbPath = "adb",
    [switch]$AllowPublicIp,
    [switch]$Execute
)

$ErrorActionPreference = "Stop"
if (-not $AllowPublicIp -and $TargetIp -notmatch '^(10\.\d{1,3}\.\d{1,3}\.\d{1,3}|192\.168\.\d{1,3}\.\d{1,3}|172\.(1[6-9]|2\d|3[0-1])\.\d{1,3}\.\d{1,3}|127\.0\.0\.1)$') {
    throw "Refusing to target non-RFC1918 IP '$TargetIp'. Pass -AllowPublicIp to override."
}
$t = "${TargetIp}:${Port}"

if (-not $Execute) {
    Write-Host "[DRY-RUN] Would restore animation scales (1.0 / 1.0 / null), remove Plume HomeOverride, and revoke WRITE_SECURE_SETTINGS on $t." -ForegroundColor Yellow
    return
}

& $AdbPath connect $t | Out-Null
$state = (& $AdbPath -s $t get-state 2>&1) -join ""
if ($LASTEXITCODE -ne 0 -or $state.Trim() -ne "device") { throw "TV not authorised at $t." }

if ($PSCmdlet.ShouldProcess($t, "Restore stock Home behavior and animation scales")) {
    $currentAcc = ((& $AdbPath -s $t shell settings get secure enabled_accessibility_services 2>&1) -join "").Trim()
    $remaining = @()
    if ($currentAcc -and $currentAcc -ne "null") {
        $remaining = @($currentAcc -split ":" | Where-Object { $_ -and $_ -notlike "dev.plume/*" })
    }
    if ($remaining.Count -gt 0) {
        & $AdbPath -s $t shell settings put secure enabled_accessibility_services ($remaining -join ":")
        if ($LASTEXITCODE -ne 0) { throw "Failed to update enabled_accessibility_services." }
    } else {
        & $AdbPath -s $t shell settings delete secure enabled_accessibility_services
        & $AdbPath -s $t shell settings put secure accessibility_enabled 0
    }
    & $AdbPath -s $t shell pm revoke dev.plume android.permission.WRITE_SECURE_SETTINGS
    & $AdbPath -s $t shell settings put global window_animation_scale 1.0
    & $AdbPath -s $t shell settings put global transition_animation_scale 1.0
    & $AdbPath -s $t shell settings delete global animator_duration_scale
    if ($LASTEXITCODE -ne 0) { throw "Failed to restore animation scales." }
    Write-Host "Restored original Home behavior and animation scales on $t." -ForegroundColor Green
}
