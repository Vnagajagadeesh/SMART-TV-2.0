# Plume Home Integration & Performance Final Report

- **Date**: 2026-12-05
- **Device**: Realme AI PONT (`DVB91RM` / `ikebukuro`), Android TV `11` (`RTO2.250804.001`)
- **Endpoint**: `10.237.133.25:5555`
- **Updated Project Completion**: **~85%** *(remaining ~15% is optional debloating, DNS/Wi-Fi tuning, and cloud deployment)*

## 1. Actions Completed

1. **Pre-Checks**: Verified authenticated ADB (`device`), `dev.plume` installed, stock launcher `com.google.android.tvlauncher` installed and enabled, and pre-change backup at `backups/20261205-142838/`.
2. **Manifest & Code Inspection**: Verified `dev.plume/.HomeOverride` (`BIND_ACCESSIBILITY_SERVICE`, `AccessibilityService`) and `WRITE_SECURE_SETTINGS` in `AndroidManifest.xml`, `HomeOverride.kt`, and on-device `dumpsys package dev.plume`.
3. **Plume Home Integration**: Executed [plume-setup.ps1](file:///d:/SMART-TV-2.0/launcher/plume-setup.ps1) (`-Execute`) to grant `WRITE_SECURE_SETTINGS` and enable `dev.plume/dev.plume.HomeOverride`.
4. **Animation Tuning**: Executed [tune-animations.ps1](file:///d:/SMART-TV-2.0/scripts/performance/tune-animations.ps1) (`-Scale 0.5 -Execute`).
5. **Recovery Verification**: Verified stock launcher `com.google.android.tvlauncher` remains enabled and created [rollback-plume-and-animations.ps1](file:///d:/SMART-TV-2.0/scripts/recovery/rollback-plume-and-animations.ps1).

## 2. Actual Home-Button Test Result

- `dumpsys accessibility` confirmed `Bound services: {Service[label=Plume: Home button, ...]}` and `Enabled services: {{dev.plume/dev.plume.HomeOverride}}`.
- Pressing `KEYCODE_HOME` from an active app (`org.videolan.vlc/.StartActivity`) was intercepted by `HomeOverride` and resolved `mResumedActivity` to **`dev.plume/.MainActivity`**.
- *Note*: Pressing `KEYCODE_HOME` while already sitting on `com.google.android.tvlauncher/.MainActivity` does not trigger `TYPE_WINDOW_STATE_CHANGED`; from any app (or physical remote Home press), `HomeOverride` redirects to Plume.

## 3. Animation Values (Before vs. After)

| Setting (`settings global`) | Before | After |
|---|---|---|
| `window_animation_scale` | `1.0` | **`0.5`** |
| `transition_animation_scale` | `1.0` | **`0.5`** |
| `animator_duration_scale` | `null` (1.0 default) | **`0.5`** |

## 4. Permissions Granted

- `dev.plume`: **`android.permission.WRITE_SECURE_SETTINGS: granted=true`** (no other permissions granted).
- `enabled_accessibility_services`: `dev.plume/dev.plume.HomeOverride` (`accessibility_enabled: 1`).

## 5. Stock Launcher & Rollback Verification

- `pm list packages -e com.google.android.tvlauncher` -> **`package:com.google.android.tvlauncher`** (preserved and enabled).
- Full reversible rollback script: [rollback-plume-and-animations.ps1](file:///d:/SMART-TV-2.0/scripts/recovery/rollback-plume-and-animations.ps1) (`-Execute`).

## 6. Remaining Manual TV Prompts / Optional Next Steps

- On first launch of Plume, accept the on-screen **TV listings (`READ_TV_LISTINGS`)** permission prompt if you want Continue Watching / Watch Next rows populated.
- **Not Executed (Per Strict Restrictions)**: Debloating (`pm disable-user`), DNS/router changes, cloud deployment, and TV reboot.
