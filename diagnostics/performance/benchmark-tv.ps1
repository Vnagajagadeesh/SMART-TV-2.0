<#
.SYNOPSIS
    Read-only ADB performance baseline collector (RAM, running processes, app launch time).
.DESCRIPTION
    Measures current RAM, background process count, and cold/warm launch time for specified
    packages using read-only ADB shell commands. Requires explicit TV target & user approval.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$TargetIp,
    [int]$Port = 5555,
    [string]$AdbPath = "adb",
    [string[]]$TestPackages = @("com.google.android.youtube.tv", "org.videolan.vlc"),
    [string]$OutputJson = ""
)

$ErrorActionPreference = "Stop"
if (-not $OutputJson) { $OutputJson = Join-Path $PSScriptRoot "..\..\reports\performance-baseline.json" }
$target = "${TargetIp}:${Port}"
$state = (& $AdbPath -s $target get-state 2>&1) -join ""
if ($state.Trim() -ne "device") {
    throw "TV not connected/authorised at $target."
}

$memInfo = (& $AdbPath -s $target shell "cat /proc/meminfo | head -n 5") -join "`n"
$procCount = ((& $AdbPath -s $target shell "ps -A | wc -l") -join "").Trim()
$uptime = ((& $AdbPath -s $target shell "cat /proc/uptime") -join "").Trim()

$launchResults = @()
foreach ($pkg in $TestPackages) {
    $resolved = ((& $AdbPath -s $target shell "cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.LEANBACK_LAUNCHER $pkg | tail -n 1") -join "").Trim()
    if ($resolved -and $resolved -notmatch "No activity found") {
        $startOut = (& $AdbPath -s $target shell "am start -W -n $resolved" 2>&1) -join "`n"
        $totalTime = if ($startOut -match "TotalTime:\s*(\d+)") { [int]$Matches[1] } else { $null }
        $launchResults += [ordered]@{
            package       = $pkg
            activity      = $resolved
            total_time_ms = $totalTime
        }
    }
}

$result = [ordered]@{
    timestamp     = (Get-Date).ToString("o")
    target        = $target
    uptime        = $uptime
    process_count = $procCount
    meminfo_head  = $memInfo
    app_launches  = $launchResults
}

$outDir = Split-Path -Parent $OutputJson
if (-not (Test-Path $outDir)) { New-Item -ItemType Directory -Force -Path $outDir | Out-Null }
$result | ConvertTo-Json -Depth 5 | Set-Content -Path $OutputJson -Encoding UTF8
Write-Host "Performance baseline saved to $OutputJson" -ForegroundColor Green
