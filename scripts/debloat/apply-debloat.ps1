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
    [switch]$AllowPublicIp,
    [switch]$Execute
)

$ErrorActionPreference = "Stop"

function Test-PrivateLanIp([string]$Ip) {
    return $Ip -match '^(10\.\d{1,3}\.\d{1,3}\.\d{1,3}|192\.168\.\d{1,3}\.\d{1,3}|172\.(1[6-9]|2\d|3[0-1])\.\d{1,3}\.\d{1,3}|127\.0\.0\.1)$'
}

$profile = Get-Content $ProfilePath -Raw | ConvertFrom-Json

$protected = [System.Collections.Generic.HashSet[string]]::new([string[]]@(
    "android",
    "com.android.systemui",
    "com.google.android.gms",
    "com.google.android.gsf",
    "com.android.vending",
    "com.android.tv.settings",
    "com.android.settings",
    "com.android.providers.tv",
    "com.google.android.tvlauncher",
    "com.google.android.apps.tv.launcherx",
    "com.google.android.permissioncontroller",
    "com.google.android.packageinstaller",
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

if ($profile.debloat.mode -eq "dry_run" -or -not $Execute) {
    Write-Host "[DRY-RUN] Would disable (user 0, reversible) $($safeQueue.Count) package(s):" -ForegroundColor Cyan
    $safeQueue | ForEach-Object { Write-Host "  pm disable-user --user 0 $_" }
    return
}

if (-not $TargetIp) { throw "-TargetIp is required when -Execute is specified." }
if (-not $AllowPublicIp -and -not (Test-PrivateLanIp $TargetIp)) {
    throw "Refusing to target non-RFC1918 IP '$TargetIp'. Pass -AllowPublicIp to override."
}
$target = "${TargetIp}:${Port}"
$state = (& $AdbPath -s $target get-state 2>&1) -join ""
if ($LASTEXITCODE -ne 0 -or $state.Trim() -ne "device") { throw "TV not authorised at $target." }

foreach ($pkg in $safeQueue) {
    if ($PSCmdlet.ShouldProcess($target, "pm disable-user --user 0 $pkg")) {
        & $AdbPath -s $target shell pm disable-user --user 0 $pkg
        if ($LASTEXITCODE -ne 0) { throw "adb failed while disabling $pkg (exit code $LASTEXITCODE)." }
    }
}
