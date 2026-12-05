# Plume Launcher Download & Pre-Install Backup Report

- **Date**: 2026-12-05
- **Target Device**: `10.237.133.25:5555` (Realme AI PONT, Android TV 11)

## 1. Official APK Download & Verification

- **Source URL**: `https://github.com/aradhyas8/Plume_Launcher/releases/download/v1.8/Plume-1.8.apk`
- **Local Path**: [Plume-1.8.apk](file:///d:/SMART-TV-2.0/launcher/Plume-1.8.apk)
- **File Size**: `576,762` bytes (matches GitHub Release asset size `576,762` bytes)
- **Local SHA-256**: `dec44bc1e0b3bcf97063bb4f3b0a1f920356148fc4b3693e5d4a8ca21ef1ca93`
- **GitHub Release API Digest**: `sha256:dec44bc1e0b3bcf97063bb4f3b0a1f920356148fc4b3693e5d4a8ca21ef1ca93` (**Exact Match**)

## 2. Pre-Install Read-Only Backup

- **Backup Script Reviewed**: [backup-tv-state.ps1](file:///d:/SMART-TV-2.0/scripts/backup/backup-tv-state.ps1) (confirmed read-only ADB collection only).
- **Backup Directory**: `D:\SMART-TV-2.0\backups\20261205-142838`
- **Captured Artifacts**:
  - `default-home.txt` (124 B)
  - `metadata.json` (197 B)
  - `packages-all.txt` (12,457 B)
  - `packages-disabled.txt` (184 B)
  - `settings-global.txt` (12,348 B)
  - `settings-secure.txt` (6,967 B)
  - `rollback.ps1` (530 B)

## 3. Safety Confirmation

- APK was **not** installed.
- `WRITE_SECURE_SETTINGS` was **not** granted.
- Accessibility services, default launcher, stock launcher, system packages, TV power state, network settings, and cloud settings were **not** modified.
