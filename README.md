# SMART TV 2.0 — Realme AI-PONT (Android TV 11)

A safe, reversible, Windows 11-automated software transformation toolkit for **realme ATV AI-PONT** (`Changhong` / `DVB91RM` / `ikebukuro`, **Android TV OS 11**, Build `RTO2.250804.001`).

## Overview & Features Implemented

- **Read-Only Hardware, Storage & Network Diagnostics**: Collects SoC, RAM, storage, display, package inventory, and DNS/ping benchmarks without modifying the TV.
- **Plume Launcher (`v1.8`, `dev.plume`)**: Lightweight (~0.56 MB APK, ~34.2 MB PSS RAM) ad-free dark glass launcher with `HomeOverride` accessibility integration, Clock & Date, Bing/Aerial wallpapers, and Continue Watching.
- **Preserved Stock Launcher**: `com.google.android.tvlauncher` remains installed and enabled as the recovery fallback.
- **Conservative Performance Tuning**: Reversible `0.5x` animation scales (`window`, `transition`, `animator`).
- **Personalized Reversible Debloating**: Disabled 6 zero-user-activity nonessential packages via `pm disable-user --user 0` (`tv.anoki.acr.controller`, `com.google.android.tvrecommendations`, `com.homwee.store`, `com.homwee.help`, `com.google.android.feedback`, `com.google.android.play.games`).
- **Pre-Change Backups & Rollback Scripts**: Automated package/settings snapshots with dedicated PowerShell rollback scripts.
- **Local Management Dashboard**: Read-only glassmorphic UI served locally at `http://127.0.0.1:8765/dashboard/`.

## Device Compatibility

| Property | Verified Value |
|---|---|
| Brand / ODM | `Realme` / `Changhong` |
| Model / Product / Device | `AI PONT` / `DVB91RM` / `ikebukuro` |
| SoC / CPU | MediaTek/MStar `m5621`, Quad-core ARMv7 (`armeabi-v7a`) |
| GPU / Display | ARM Mali-470 MP, `1280x720` @ `60 Hz` |
| RAM / Storage | `929,000 kB` (~907 MiB RAM) + `511,996 kB` zRAM; `4.2 GiB` `/data` |
| OS / Security | Android TV `11` (SDK `30`), `ro.debuggable=0`, `verifiedbootstate=green` |

## Architecture Overview

- **Local-First Control**: All ADB communication runs strictly over local LAN from Windows 11. ADB (`5555`) is never exposed to the public internet.
- **Cloud Config Schema (`cloud/`)**: Pull-only declarative JSON profiles validated against `cloud/config.schema.json`.

```
SMART-TV-2.0/
├── README.md                 # Project overview & instructions
├── PROJECT_STATUS.md         # Phase tracker & verification status
├── CHANGELOG.md              # Versioned change history
├── docs/                     # Architecture, security, compatibility & recovery plans
├── research/                 # Source-level audits (CleanYourTV, DumbTV, Plume Launcher)
├── diagnostics/              # Read-only Windows, ADB, network & performance checks
├── scripts/                  # Dry-run-first backup, debloat, performance & rollback scripts
├── launcher/                 # Plume setup & undo automation (APK excluded from Git)
├── network/                  # DNS & Wi-Fi benchmark analysis
├── cloud/                    # Config schema & template/verified profiles
├── dashboard/                # Local-only web dashboard (127.0.0.1)
├── reports/                  # Audit & verification reports (sensitive dumps gitignored)
└── tests/                    # Automated workspace & schema validation tests
```

## Setup Requirements & Installation

1. **Windows 11 Laptop**: PowerShell 5.1+, Python 3.10+, and official [Android SDK Platform-Tools](https://developer.android.com/tools/releases/platform-tools) extracted to `tools/platform-tools/` (excluded from Git).
2. **Official Plume Launcher APK**: Download `Plume-1.8.apk` from [Plume Launcher Releases](https://github.com/aradhyas8/Plume_Launcher/releases/tag/v1.8) into `launcher/Plume-1.8.apk` and verify SHA-256 (`dec44bc1e0b3bcf97063bb4f3b0a1f920356148fc4b3693e5d4a8ca21ef1ca93`).
3. **TV Debugging**: Enable Developer Options & USB/Network Debugging on the TV and accept the RSA prompt.
4. **Run Diagnostics & Backup**:
   ```powershell
   .\diagnostics\device-detection\check-environment.ps1
   .\diagnostics\device-detection\tv-read-only-diagnostics.ps1 -TargetIp <TV_IP> -AdbPath .\tools\platform-tools\adb.exe
   .\scripts\backup\backup-tv-state.ps1 -TargetIp <TV_IP> -AdbPath .\tools\platform-tools\adb.exe
   ```
5. **Configure Plume & Animations (Dry-Run First)**:
   ```powershell
   .\launcher\plume-setup.ps1 -TargetIp <TV_IP> -AdbPath .\tools\platform-tools\adb.exe -ApkPath .\launcher\Plume-1.8.apk -ExpectedSha256 dec44bc1e0b3bcf97063bb4f3b0a1f920356148fc4b3693e5d4a8ca21ef1ca93
   .\scripts\performance\tune-animations.ps1 -TargetIp <TV_IP> -AdbPath .\tools\platform-tools\adb.exe -Scale 0.5
   ```
   Add `-Execute` only after reviewing the dry-run output.

## Backup & Recovery Procedures

- **Re-enable disabled packages**: `.\scripts\recovery\rollback-personal-opt.ps1 -TargetIp <TV_IP> -Execute`
- **Revert Plume HomeOverride & animations**: `.\scripts\recovery\rollback-plume-and-animations.ps1 -TargetIp <TV_IP> -Execute`
- **Emergency TV-side recovery**: Use the TV remote Settings button -> **Apps** -> **See all apps** -> **Show system apps** to re-enable any app or uninstall Plume.

## Safety Warnings & Known Limitations

- **Never disable `com.google.android.tvlauncher`** on this firmware; `HomeOverride` requires it to stay enabled.
- **No root / no firmware flashing**: Ordinary ADB cannot create a raw NAND/firmware image.
- **24-hour `usagestats` window**: On-device in-memory usage history only retained ~24 hours.
- **1 GB RAM class**: Heavy apps can still trigger `mtk_lmkd` background kills if multiple heavy apps remain open.

## Project Status & Attributions

- Current status: See [PROJECT_STATUS.md](PROJECT_STATUS.md) (~90%+ complete; local TV transformation verified).
- **Plume Launcher**: [aradhyas8/Plume_Launcher](https://github.com/aradhyas8/Plume_Launcher) (GPL-3.0).
- **CleanYourTV**: [Gathin23/cleanyourtv](https://github.com/Gathin23/cleanyourtv) (referenced for reversible `pm disable-user` methodology).
- **DumbTV**: [humblemuzzu/dumbtv](https://github.com/humblemuzzu/dumbtv) (MIT; referenced for DNS verification & schema validation concepts).
