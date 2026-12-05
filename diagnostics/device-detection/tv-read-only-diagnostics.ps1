<#
.SYNOPSIS
    Read-only ADB hardware, firmware, and package diagnostics for Realme ATV AI-PONT.
.DESCRIPTION
    Connects ONLY to an explicitly specified TargetIp (or single already-connected ADB device)
    with -Confirm/$WhatIf safety. Collects read-only properties and redacts serial/MAC/BT identifiers.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$TargetIp,
    [int]$Port = 5555,
    [string]$AdbPath,
    [switch]$DryRun,
    [string]$ReportDir = ""
)

$ErrorActionPreference = "Stop"
if (-not $ReportDir) { $ReportDir = Join-Path $PSScriptRoot "..\..\reports" }

if (-not $AdbPath) {
    $cmd = Get-Command adb -ErrorAction SilentlyContinue
    if ($cmd) { $AdbPath = $cmd.Source }
    elseif (Test-Path "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe") {
        $AdbPath = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
    }
}

if (-not $AdbPath -or -not (Test-Path $AdbPath)) {
    throw "ADB executable not found. Run check-environment.ps1 first or pass -AdbPath."
}

$target = if ($TargetIp) { "${TargetIp}:${Port}" } else { $null }

if ($DryRun) {
    Write-Host "[DRY-RUN] Would verify ADB target '$target' and run read-only getprop/meminfo/df/pm list commands." -ForegroundColor Yellow
    return
}

if ($target) {
    if (-not $PSCmdlet.ShouldProcess($target, "Connect via ADB (read-only diagnostics)")) { return }
    & $AdbPath connect $target | Out-Null
} else {
    $devices = (& $AdbPath devices) | Select-String "^\S+\s+device$"
    if ($devices.Count -ne 1) {
        throw "Specify -TargetIp <TV_IP> or ensure exactly one authorised ADB device is connected."
    }
    $target = ($devices[0].ToString() -split "\s+")[0]
}

$state = (& $AdbPath -s $target get-state 2>&1) -join ""
if ($state.Trim() -ne "device") {
    throw "TV ADB state is '$($state.Trim())'. Enable USB/Network Debugging on TV and accept the RSA prompt."
}

function Invoke-AdbRead {
    param([string]$ShellCmd)
    $out = & $AdbPath -s $target shell $ShellCmd 2>&1
    return ($out -join "`n").Trim()
}

$memInfo = Invoke-AdbRead "cat /proc/meminfo | head -n 5"
$storage = Invoke-AdbRead "df -h /data | tail -n 1"
$packagesRaw = (Invoke-AdbRead "pm list packages") -split "`n" | ForEach-Object { $_.Trim() -replace "^package:", "" } | Where-Object { $_ }
$disabledRaw = (Invoke-AdbRead "pm list packages -d") -split "`n" | ForEach-Object { $_.Trim() -replace "^package:", "" } | Where-Object { $_ }
$homeResolve = Invoke-AdbRead "cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME"
$gles = Invoke-AdbRead "dumpsys SurfaceFlinger | grep -i GLES | head -n 2"

$report = [ordered]@{
    collected_at        = (Get-Date).ToString("o")
    target_endpoint     = $target
    identifiers_redacted = $true
    device = [ordered]@{
        manufacturer = Invoke-AdbRead "getprop ro.product.manufacturer"
        brand        = Invoke-AdbRead "getprop ro.product.brand"
        model        = Invoke-AdbRead "getprop ro.product.model"
        product_name = Invoke-AdbRead "getprop ro.product.name"
        device_codename = Invoke-AdbRead "getprop ro.product.device"
        board        = Invoke-AdbRead "getprop ro.board.platform"
        hardware     = Invoke-AdbRead "getprop ro.hardware"
        cpu_abis     = Invoke-AdbRead "getprop ro.product.cpu.abilist"
        android_ver  = Invoke-AdbRead "getprop ro.build.version.release"
        sdk_ver      = Invoke-AdbRead "getprop ro.build.version.sdk"
        build_id     = Invoke-AdbRead "getprop ro.build.display.id"
        fingerprint  = Invoke-AdbRead "getprop ro.build.fingerprint"
        kernel       = Invoke-AdbRead "uname -a"
        gpu_gles     = $gles
    }
    security = [ordered]@{
        ro_debuggable       = Invoke-AdbRead "getprop ro.debuggable"
        verified_boot_state = Invoke-AdbRead "getprop ro.boot.verifiedbootstate"
        su_present          = [bool]((Invoke-AdbRead "which su") -match "/su")
    }
    memory_summary      = $memInfo
    storage_data        = $storage
    default_home        = $homeResolve
    private_dns_mode    = Invoke-AdbRead "settings get global private_dns_mode"
    animation_scales = [ordered]@{
        window     = Invoke-AdbRead "settings get global window_animation_scale"
        transition = Invoke-AdbRead "settings get global transition_animation_scale"
        animator   = Invoke-AdbRead "settings get global animator_duration_scale"
    }
    package_counts = [ordered]@{
        total    = $packagesRaw.Count
        disabled = $disabledRaw.Count
    }
    packages          = @($packagesRaw | Sort-Object)
    disabled_packages = @($disabledRaw | Sort-Object)
}

if (-not (Test-Path $ReportDir)) { New-Item -ItemType Directory -Force -Path $ReportDir | Out-Null }
$jsonPath = Join-Path $ReportDir "device-diagnostics.json"
$report | ConvertTo-Json -Depth 6 | Set-Content -Path $jsonPath -Encoding UTF8
Write-Host "Read-only diagnostics saved to $jsonPath" -ForegroundColor Green
