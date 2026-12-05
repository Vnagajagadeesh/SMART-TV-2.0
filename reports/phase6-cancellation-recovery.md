# Phase 6 Cancellation Recovery & Audit Report

- **Date**: 2026-12-05
- **Canceled Task**: `task-354` (`arrange_plume.py`)
- **Active Background Tasks**: None (`manage_task list` confirmed 0 running)
- **Overall TV State**: **Safe, Clean, and Functional**

## 1. What Changed Before Cancellation (Compared to `backups/20261205-144945/`)

- **Plume `appRow` Tiles Removed (Reversible, Apps Still Installed)**:
  `BROWSER`, `How to Cast`, `Media`, `Multi-Screen Share`, `Play Movies & TV` were removed from Plume's home row (`Remove from row` — all remain installed, enabled, and accessible in Plume's `All apps` drawer).
- **Plume `appRow` Current Verified Order (7 Tiles + Top-Bar Settings)**:
  1. `YouTube`
  2. `JioHotstar`
  3. `NetMirrorTV`
  4. `Live TV`
  5. `AI PONT`
  6. `VLC`
  7. `Play Store`
  *(Plus `Settings`, `All apps`, `Sources`, `Network settings`, `Plume settings` on the top bar.)*

## 2. What Remained Unchanged (All Safety Invariants Verified)

- **All 7 Selected Apps Installed & Enabled**: `com.google.android.youtube.tv`, `in.startv.hotstar`, `app.netmirror.newtv`, `org.videolan.vlc`, `com.android.vending`, `com.android.tv.settings`, `com.homwee.aipont`, `com.mediatek.wwtv.tvcenter`.
- **`HomeOverride`**: `dev.plume/dev.plume.HomeOverride (enabled=1)` — intact.
- **Stock Launcher**: `com.google.android.tvlauncher` — enabled and preserved.
- **Animation Scales**: `0.5 / 0.5 / 0.5` — intact.
- **Disabled Packages**: Exact same `11` packages (`5` pre-existing + `6` project-disabled; see [disabled-package-reconciliation.md](file:///d:/SMART-TV-2.0/reports/disabled-package-reconciliation.md)).

## 3. Code Audit of `arrange_plume.py` (Not Re-Executed)

- **Safety**: Strictly targets `REMOVE_LABELS` and explicitly checks `"Remove from row" in texts` before pressing `DPAD_CENTER`. Never clicks `Uninstall` or `App info`.
- **Looping / Performance Issue**: Calls `scan_row()` (up to 15 `uiautomator dump` + `adb pull` cycles each) inside the `DESIRED_ORDER` loop, causing ~150+ Wi-Fi ADB roundtrips and multi-minute execution time.
- **Cancellation Handling**: Lacks a `try/finally` block to send `KEYCODE_BACK` or exit `Move` mode on interrupt. (No menu or Move mode was left stuck on the TV.)
