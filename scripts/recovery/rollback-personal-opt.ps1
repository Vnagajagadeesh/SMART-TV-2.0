<#
.SYNOPSIS
    Re-enables all 6 packages disabled during personalized optimization via pm enable --user 0.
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
if ($LASTEXITCODE -ne 0 -or $state.Trim() -ne "device") { throw "TV not authorised at $t." }

foreach ($p in $pkgs) {
    if ($PSCmdlet.ShouldProcess($t, "pm enable --user 0 $p")) {
        & $AdbPath -s $t shell pm enable --user 0 $p
        if ($LASTEXITCODE -ne 0) { throw "Failed to re-enable $p (exit code $LASTEXITCODE)." }
    }
}
Write-Host "All 6 packages re-enabled." -ForegroundColor Green
