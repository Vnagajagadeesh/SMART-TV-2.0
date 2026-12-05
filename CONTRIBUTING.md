# Contributing to SMART TV 2.0

1. Never commit personal TV LAN IPs, device serial numbers, MAC addresses, or raw `adb` dumps (`backups/`, `reports/*.json`, `*.apk` are excluded in `.gitignore`).
2. Every mutating PowerShell script must support `-WhatIf` / `SupportsShouldProcess`, default to dry-run without `-Execute`, validate RFC1918 private IPs, and check `$LASTEXITCODE`.
3. Run the workspace and dry-run safety tests before opening a pull request:

```powershell
python -B tests/test_workspace.py -v
powershell -ExecutionPolicy Bypass -File tests/test_scripts_dryrun.ps1
```
