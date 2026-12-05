# Plume Launcher Implementation Readiness Report

- **Date**: 2026-12-05
- **Target Device**: Realme AI PONT (`DVB91RM` / `ikebukuro`), Android TV 11 (`RTO2.250804.001`), `10.237.133.25:5555`
- **Stock Launcher (To Preserve)**: `com.google.android.tvlauncher/.MainActivity`

## Check Result: Missing Verified Official APK

- No `.apk` file exists in `D:\SMART-TV-2.0\`.
- **Official Release Identified**:
  - Repository: `https://github.com/aradhyas8/Plume_Launcher`
  - Release Tag: `v1.8`
  - Official Asset URL: `https://github.com/aradhyas8/Plume_Launcher/releases/download/v1.8/Plume-1.8.apk` (`576,762` bytes)

## Prepared Scripts (Not Executed)

1. **Backup**: `scripts/backup/backup-tv-state.ps1` (saves package list, settings, default Home, and generates `rollback.ps1`).
2. **Install & Setup**: `launcher/plume-setup.ps1` (installs APK, grants `WRITE_SECURE_SETTINGS`, enables `dev.plume/dev.plume.HomeOverride`, preserves `com.google.android.tvlauncher`).
3. **Rollback**: `launcher/plume-setup.ps1 -Undo -Execute` (revokes grant, disables `HomeOverride`, keeps stock launcher intact).

## Required Next Approval

Approve downloading `Plume-1.8.apk` from the official GitHub release above into `D:\SMART-TV-2.0\launcher\Plume-1.8.apk`, running the pre-change backup, and installing/configuring Plume Launcher.
