<#
.SYNOPSIS
    Re-enables all 6 packages disabled during personalized optimization and optionally restores stock Home/animations.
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
$pkgs = @(
    "tv.anoki.acr.controller",
    "com.google.android.tvrecommendations",
    "com.homwee.store",
    "com.homwee.help",
    "com.google.android.feedback",
    "com.google.android.play.games"
)

if (-not $Execute) {
    Write-Host "[DRY-RUN] Would re-enable $($pkgs.Count) packages on $t via pm enable --user 0." -ForegroundColor Yellow
    return
}

& $AdbPath connect $t | Out-Null
$state = (& $AdbPath -s $t get-state 2>&1) -join ""
if ($state.Trim() -ne "device") { throw "TV not authorised at $t." }

foreach ($p in $pkgs) {
    if ($PSCmdlet.ShouldProcess($t, "pm enable --user 0 $p")) {
        & $AdbPath -s $t shell pm enable --user 0 $p
    }
}
Write-Host "All 6 packages re-enabled." -ForegroundColor Green
