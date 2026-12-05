<#
.SYNOPSIS
    Reversible, dry-run-first debloat runner using pm disable-user --user 0.
.DESCRIPTION
    Reads a validated profile JSON, enforces a strict protected-package allowlist,
    and defaults to -DryRun unless -Execute is explicitly specified with user approval.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true)]
    [string]$ProfilePath,
    [string]$TargetIp,
    [int]$Port = 5555,
    [string]$AdbPath = "adb",
    [switch]$Execute
)

$ErrorActionPreference = "Stop"
$profile = Get-Content $ProfilePath -Raw | ConvertFrom-Json

$protected = [System.Collections.Generic.HashSet[string]]::new([string[]]@(
    "com.google.android.gms",
    "com.android.vending",
    "com.android.tv.settings",
    "com.android.settings",
    "com.android.providers.tv",
    "com.google.android.tvlauncher",
    "com.google.android.apps.tv.launcherx",
    "com.android.bluetooth",
    "com.android.networkstack"
))
foreach ($p in $profile.debloat.never_touch) { [void]$protected.Add($p) }

$candidates = @($profile.debloat.disable_candidates)
if ($candidates.Count -eq 0) {
    Write-Host "No disable_candidates defined in $ProfilePath. Run read-only diagnostics first to classify TV packages." -ForegroundColor Yellow
    return
}

$safeQueue = @()
foreach ($pkg in $candidates) {
    if ($protected.Contains($pkg)) {
        Write-Warning "BLOCKED protected package: $pkg"
    } else {
        $safeQueue += $pkg
    }
}

if (-not $Execute) {
    Write-Host "[DRY-RUN] Would disable (user 0, reversible) $($safeQueue.Count) package(s):" -ForegroundColor Cyan
    $safeQueue | ForEach-Object { Write-Host "  pm disable-user --user 0 $_" }
    return
}

if (-not $TargetIp) { throw "-TargetIp is required when -Execute is specified." }
$target = "${TargetIp}:${Port}"
$state = (& $AdbPath -s $target get-state 2>&1) -join ""
if ($state.Trim() -ne "device") { throw "TV not authorised at $target." }

foreach ($pkg in $safeQueue) {
    if ($PSCmdlet.ShouldProcess($target, "pm disable-user --user 0 $pkg")) {
        & $AdbPath -s $target shell pm disable-user --user 0 $pkg
    }
}
