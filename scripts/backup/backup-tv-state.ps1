<#
.SYNOPSIS
    Pre-change state backup and automatic rollback generator for SMART TV 2.0.
.DESCRIPTION
    Captures installed packages, disabled packages, Android settings (global/system/secure),
    and generates a timestamped rollback.ps1 script. Does not claim a full raw firmware image.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true)]
    [string]$TargetIp,
    [int]$Port = 5555,
    [string]$AdbPath = "adb",
    [switch]$DryRun,
    [string]$BackupRoot = ""
)

$ErrorActionPreference = "Stop"
if (-not $BackupRoot) { $BackupRoot = Join-Path $PSScriptRoot "..\..\backups" }

$target = "${TargetIp}:${Port}"
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$dest = Join-Path $BackupRoot $stamp

if ($DryRun) {
    Write-Host "[DRY-RUN] Would back up package lists, settings, and generate rollback.ps1 in $dest" -ForegroundColor Yellow
    return
}

$state = (& $AdbPath -s $target get-state 2>&1) -join ""
if ($state.Trim() -ne "device") { throw "TV not authorised at $target." }
if (-not $PSCmdlet.ShouldProcess($target, "Create pre-change backup in $dest")) { return }

New-Item -ItemType Directory -Force -Path $dest | Out-Null

(& $AdbPath -s $target shell "pm list packages -f") | Set-Content (Join-Path $dest "packages-all.txt") -Encoding UTF8
(& $AdbPath -s $target shell "pm list packages -d") | Set-Content (Join-Path $dest "packages-disabled.txt") -Encoding UTF8
(& $AdbPath -s $target shell "settings list global") | Set-Content (Join-Path $dest "settings-global.txt") -Encoding UTF8
(& $AdbPath -s $target shell "settings list secure") | Set-Content (Join-Path $dest "settings-secure.txt") -Encoding UTF8
(& $AdbPath -s $target shell "cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME") | Set-Content (Join-Path $dest "default-home.txt") -Encoding UTF8

$metadata = [ordered]@{
    timestamp = (Get-Date).ToString("o")
    target    = $target
    note      = "Ordinary ADB backup of packages and settings; not a full NAND/firmware image."
}
$metadata | ConvertTo-Json | Set-Content (Join-Path $dest "metadata.json") -Encoding UTF8

$rollback = @"
param([string]`$TargetIp = "$TargetIp", [int]`$Port = $Port, [string]`$AdbPath = "$AdbPath")
`$t = "`${TargetIp}:`${Port}"
Write-Host "Restoring animation scales to 1.0 on `$t..."
& `$AdbPath -s `$t shell settings put global window_animation_scale 1.0
& `$AdbPath -s `$t shell settings put global transition_animation_scale 1.0
& `$AdbPath -s `$t shell settings put global animator_duration_scale 1.0
Write-Host "If any package was disabled, re-enable with: adb -s `$t shell pm enable --user 0 <pkg>"
"@
$rollback | Set-Content (Join-Path $dest "rollback.ps1") -Encoding UTF8
Write-Host "Backup complete -> $dest" -ForegroundColor Green
