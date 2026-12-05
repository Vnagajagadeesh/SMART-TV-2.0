<#
.SYNOPSIS
    Safe Windows-side network, DNS, latency, and packet-loss benchmark for SMART TV 2.0.
.DESCRIPTION
    Measures DNS resolution speed across ISP/Cloudflare/Google/Quad9 and ICMP ping latency/loss
    to streaming & CDN endpoints without modifying router or OS network settings.
#>
[CmdletBinding()]
param(
    [int]$PingCount = 6,
    [string]$ReportDir = ""
)

$ErrorActionPreference = "Continue"
if (-not $ReportDir) { $ReportDir = Join-Path $PSScriptRoot "..\..\reports" }

$dnsTargets = @("youtube.com", "googlevideo.com", "hotstar.com", "github.com")
$resolvers = @(
    @{ name = "System Default"; server = $null },
    @{ name = "Cloudflare";     server = "1.1.1.1" },
    @{ name = "Google";         server = "8.8.8.8" },
    @{ name = "Quad9";          server = "9.9.9.9" }
)

$dnsResults = @()
foreach ($r in $resolvers) {
    $times = @()
    $failures = 0
    foreach ($domain in $dnsTargets) {
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        try {
            if ($r.server) {
                Resolve-DnsName -Name $domain -Server $r.server -Type A -DnsOnly -QuickTimeout -ErrorAction Stop | Out-Null
            } else {
                Resolve-DnsName -Name $domain -Type A -DnsOnly -QuickTimeout -ErrorAction Stop | Out-Null
            }
            $sw.Stop()
            $times += [math]::Round($sw.Elapsed.TotalMilliseconds, 2)
        } catch {
            $sw.Stop()
            $failures++
        }
    }
    $avg = if ($times.Count -gt 0) { [math]::Round(($times | Measure-Object -Average).Average, 2) } else { $null }
    $dnsResults += [ordered]@{
        resolver    = $r.name
        server      = if ($r.server) { $r.server } else { "DHCP/System" }
        avg_ms      = $avg
        samples_ms  = $times
        failures    = $failures
    }
}

$gw = (Get-NetRoute -DestinationPrefix "0.0.0.0/0" -ErrorAction SilentlyContinue | Select-Object -First 1).NextHop
$pingHosts = @()
if ($gw) { $pingHosts += @{ label = "Default Gateway"; host = $gw } }
$pingHosts += @(
    @{ label = "Cloudflare DNS"; host = "1.1.1.1" },
    @{ label = "Google DNS";     host = "8.8.8.8" },
    @{ label = "YouTube";        host = "youtube.com" },
    @{ label = "JioHotstar";     host = "hotstar.com" }
)

$pingResults = @()
$pingSender = New-Object System.Net.NetworkInformation.Ping
foreach ($item in $pingHosts) {
    $rtts = @()
    $lost = 0
    for ($i = 0; $i -lt $PingCount; $i++) {
        try {
            $reply = $pingSender.Send($item.host, 2000)
            if ($reply.Status -eq [System.Net.NetworkInformation.IPStatus]::Success) {
                $rtts += $reply.RoundtripTime
            } else {
                $lost++
            }
        } catch {
            $lost++
        }
        Start-Sleep -Milliseconds 120
    }
    $avgRtt = if ($rtts.Count -gt 0) { [math]::Round(($rtts | Measure-Object -Average).Average, 2) } else { $null }
    $maxRtt = if ($rtts.Count -gt 0) { ($rtts | Measure-Object -Maximum).Maximum } else { $null }
    $minRtt = if ($rtts.Count -gt 0) { ($rtts | Measure-Object -Minimum).Minimum } else { $null }
    $lossPct = [math]::Round(($lost / $PingCount) * 100, 1)

    $pingResults += [ordered]@{
        label       = $item.label
        host        = $item.host
        sent        = $PingCount
        received    = $rtts.Count
        loss_pct    = $lossPct
        min_ms      = $minRtt
        avg_ms      = $avgRtt
        max_ms      = $maxRtt
    }
}

$output = [ordered]@{
    timestamp    = (Get-Date).ToString("o")
    dns_tests    = $dnsResults
    ping_tests   = $pingResults
    note         = "DNS changes can lower lookup latency and block ad domains; they do not increase ISP link bandwidth."
}

if (-not (Test-Path $ReportDir)) { New-Item -ItemType Directory -Force -Path $ReportDir | Out-Null }
$jsonPath = Join-Path $ReportDir "network-benchmark.json"
$output | ConvertTo-Json -Depth 6 | Set-Content -Path $jsonPath -Encoding UTF8

Write-Host "Network Benchmark Complete -> $jsonPath" -ForegroundColor Cyan
$dnsResults | Format-Table -AutoSize
$pingResults | Format-Table -AutoSize
