<#
.SYNOPSIS
    Windows PowerShell setup & undo automation for Plume Launcher (dev.plume) on Android TV 11.
.DESCRIPTION
    Preserves the stock launcher, verifies optional APK SHA-256, grants WRITE_SECURE_SETTINGS
    for Plume's HomeOverride service, and supports -Undo and -DryRun.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true)]
    [string]$TargetIp,
    [int]$Port = 5555,
    [string]$AdbPath = "adb",
    [string]$ApkPath,
    [string]$ExpectedSha256,
    [switch]$Undo,
    [switch]$Execute
)

$ErrorActionPreference = "Stop"
$pkg = "dev.plume"
$service = "$pkg/$pkg.HomeOverride"
$grant = "android.permission.WRITE_SECURE_SETTINGS"
$target = "${TargetIp}:${Port}"

if ($ApkPath -and -not (Test-Path $ApkPath)) { throw "APK not found: $ApkPath" }
if ($ApkPath -and $ExpectedSha256) {
    $actual = (Get-FileHash -Path $ApkPath -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actual -ne $ExpectedSha256.ToLowerInvariant()) {
        throw "SHA-256 mismatch for $ApkPath! Expected $ExpectedSha256, got $actual."
    }
}

if (-not $Execute) {
    if ($Undo) {
        Write-Host "[DRY-RUN] Would revoke $grant from $pkg and disable $service on $target (stock launcher untouched)." -ForegroundColor Yellow
    } else {
        Write-Host "[DRY-RUN] Would install '$ApkPath' (if given), grant $grant to $pkg, and enable $service on $target (stock launcher preserved)." -ForegroundColor Cyan
    }
    return
}

$state = (& $AdbPath -s $target get-state 2>&1) -join ""
if ($state.Trim() -ne "device") { throw "TV not authorised at $target." }

if ($Undo) {
    if ($PSCmdlet.ShouldProcess($target, "Undo Plume HomeOverride and revoke $grant")) {
        $current = ((& $AdbPath -s $target shell settings get secure enabled_accessibility_services) -join "").Trim()
        if ($current -and $current -ne "null") {
            $filtered = ($current -split ":" | Where-Object { $_ -and $_ -ne $service }) -join ":"
            if ($filtered) {
                & $AdbPath -s $target shell settings put secure enabled_accessibility_services $filtered
            } else {
                & $AdbPath -s $target shell settings delete secure enabled_accessibility_services
            }
        }
        & $AdbPath -s $target shell pm revoke $pkg $grant
        Write-Host "Plume HomeOverride undone cleanly." -ForegroundColor Green
    }
    return
}

if ($ApkPath -and $PSCmdlet.ShouldProcess($target, "Install $ApkPath")) {
    & $AdbPath -s $target install -r $ApkPath
}
if ($PSCmdlet.ShouldProcess($target, "Grant $grant and enable $service")) {
    & $AdbPath -s $target shell pm grant $pkg $grant
    $existing = ((& $AdbPath -s $target shell settings get secure enabled_accessibility_services) -join "").Trim()
    $next = if (-not $existing -or $existing -eq "null") { $service }
            elseif (($existing -split ":") -contains $service) { $existing }
            else { "${existing}:${service}" }
    & $AdbPath -s $target shell settings put secure enabled_accessibility_services $next
    & $AdbPath -s $target shell settings put secure accessibility_enabled 1
    Write-Host "Plume Launcher configured. Stock launcher remains preserved." -ForegroundColor Green
}
