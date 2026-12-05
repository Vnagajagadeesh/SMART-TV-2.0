# Final Plume Tile Ordering Report

- **Date**: 2026-12-05
- **Target**: `10.237.133.25:5555` (Realme AI PONT, Android TV 11)
- **Pre-Ordering Backup**: `D:\SMART-TV-2.0\backups\20261205-150851\`
- **Method**: Lightweight single-pass UIAutomator + ADB D-pad `Move` with `try/finally` interrupt cleanup (`order_plume_lightweight.py`)

## Before & After `appRow` Order (Verified by Fresh UI Hierarchy Dumps)

| Position | Before | After (Verified) |
|---|---|---|
| 1 | `YouTube` | **`YouTube`** *(focused)* |
| 2 | `JioHotstar` | **`JioHotstar`** |
| 3 | `NetMirrorTV` | **`NetMirrorTV`** |
| 4 | `Live TV` | **`VLC`** |
| 5 | `AI PONT` | **`Play Store`** |
| 6 | `VLC` | **`AI PONT`** |
| 7 | `Play Store` | **`Live TV`** |

*(Plus `Settings`, `All apps`, `Sources`, `Network settings`, and `Plume settings` on Plume's top bar.)*

## Operations Executed
- `Moved VLC: 5 -> 3`
- `Moved Play Store: 6 -> 4`
- `Moved AI PONT: 6 -> 5`
- Captured screenshot: [plume-home-after.png](file:///d:/SMART-TV-2.0/reports/plume-home-after.png)

## Safety & Invariants Preserved
- No packages disabled or uninstalled (`11` disabled count unchanged).
- `HomeOverride`, stock launcher (`com.google.android.tvlauncher`), `0.5x` animation scales, DNS, and network settings untouched.
