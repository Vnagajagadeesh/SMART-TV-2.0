$ErrorActionPreference = "Stop"
$repo = Split-Path -Parent $PSScriptRoot

# 1. Dry-run debloat test on verified profile (must never fail or execute ADB)
$debloatOut = & (Join-Path $repo "scripts\debloat\apply-debloat.ps1") `
    -ProfilePath (Join-Path $repo "cloud\profiles\realme-ai-pont-tv11.verified.json") `
    -TargetIp "192.168.1.50" *>&1 | Out-String
if ($debloatOut -notmatch "DRY-RUN") {
    throw "Expected [DRY-RUN] output from apply-debloat.ps1"
}

# 2. RFC1918 public-IP guard test (must throw when -Execute targets public IP)
$publicBlocked = $false
try {
    & (Join-Path $repo "scripts\recovery\rollback-personal-opt.ps1") -TargetIp "8.8.8.8" 2>&1 | Out-Null
} catch {
    $publicBlocked = $true
}
if (-not $publicBlocked) {
    throw "Expected RFC1918 guard to block public IP 8.8.8.8"
}

# 3. Recovery scripts dry-run on private IP
foreach ($script in @("rollback-home-customization.ps1", "rollback-personal-opt.ps1", "rollback-plume-and-animations.ps1")) {
    $out = & (Join-Path $repo "scripts\recovery\$script") -TargetIp "192.168.1.50" *>&1 | Out-String
    if ($out -notmatch "DRY-RUN") {
        throw "Expected [DRY-RUN] output from $script"
    }
}

Write-Host "ALL SMART-TV-2.0 DRY-RUN & SAFETY FIXTURE TESTS PASSED." -ForegroundColor Green
