# Final Stability & Personalization Validation Report

- **Date**: 2026-12-05
- **Device**: Realme AI PONT (`DVB91RM` / `ikebukuro`), Android TV `11` (`RTO2.250804.001`)
- **Endpoint**: `10.237.133.25:5555`
- **Profile Verified**: [my-personal-tv-profile.json](file:///d:/SMART-TV-2.0/cloud/profiles/my-personal-tv-profile.json) (accurately reflects the 24-hour `usagestats` limitation and all 6 disabled packages)

## 1. Home Navigation Validation (5-Second Settle Wait) — 4/4 Passed

| Source App | Launch Status | Resumed Activity 5s After `KEYCODE_HOME` |
|---|---|---|
| **VLC** (`org.videolan.vlc/.StartActivity`) | `Status: ok` (`482 ms`) | `dev.plume/.MainActivity` |
| **YouTube** (`com.google.android.youtube.tv`) | `Status: ok` | `dev.plume/.MainActivity` |
| **Browser** (`com.internet.tvbrowser/.MainActivity`) | `Status: ok` (`1535 ms`) | `dev.plume/.MainActivity` |
| **NetMirror** (`app.netmirror.newtv/.MainActivity`) | `Status: ok` | `dev.plume/.MainActivity` |

### Why VLC Showed Stock Launcher at the Earlier 2-Second Check
- `adb shell input keyevent KEYCODE_HOME` injects a virtual key event that opens `com.google.android.tvlauncher` first, and Plume's `HomeOverride` (`HomeWatch.opened()`) uses a ~1-second delayed redirect (`handler.postDelayed(jump, ...)`). At 2 seconds while VLC was still finishing its own startup transition, the redirect had not completed yet; at 5 seconds, VLC -> Home consistently lands on `dev.plume/.MainActivity`. No `HomeOverride` changes are needed.

## 2. App Switching & Plume D-Pad Navigation
- **Switching (`YouTube` -> `VLC` -> `Browser`)**: All 3 launched and resumed cleanly (`VLC`: `2212 ms`, `Browser`: `1764 ms`).
- **D-Pad Navigation (`DPAD_RIGHT`, `DPAD_LEFT`, `DPAD_DOWN`)**: `dev.plume/.MainActivity` remained stable in foreground with no crashes or freezes.

## 3. Three Comparable RAM Measurements (No Cache Clear / No Process Kill)

| Sample | `MemTotal` | `MemFree` | `MemAvailable` | `Cached` |
|---|---|---|---|---|
| Sample 1 | `929,000 kB` | `53,712 kB` | `253,548 kB` | `235,936 kB` |
| Sample 2 | `929,000 kB` | `48,400 kB` | `251,104 kB` | `232,972 kB` |
| Sample 3 | `929,000 kB` | `54,184 kB` | `253,484 kB` | `230,708 kB` |
| **Median** | `929,000 kB` | **`53,712 kB`** | **`253,484 kB`** (~247.5 MiB) | `232,972 kB` |

## 4. Disabled Packages (6) & Individual Restoration Commands

1. `tv.anoki.acr.controller` -> `adb -s 10.237.133.25:5555 shell pm enable --user 0 tv.anoki.acr.controller`
2. `com.google.android.tvrecommendations` -> `adb -s 10.237.133.25:5555 shell pm enable --user 0 com.google.android.tvrecommendations`
3. `com.homwee.store` -> `adb -s 10.237.133.25:5555 shell pm enable --user 0 com.homwee.store`
4. `com.homwee.help` -> `adb -s 10.237.133.25:5555 shell pm enable --user 0 com.homwee.help`
5. `com.google.android.feedback` -> `adb -s 10.237.133.25:5555 shell pm enable --user 0 com.google.android.feedback`
6. `com.google.android.play.games` -> `adb -s 10.237.133.25:5555 shell pm enable --user 0 com.google.android.play.games`

Full rollback scripts:
- [rollback-personal-opt.ps1](file:///d:/SMART-TV-2.0/scripts/recovery/rollback-personal-opt.ps1) (`-Execute`)
- [rollback-plume-and-animations.ps1](file:///d:/SMART-TV-2.0/scripts/recovery/rollback-plume-and-animations.ps1) (`-Execute`)

## 5. Stock Launcher & Animation Scales
- `com.google.android.tvlauncher`: **Enabled & Preserved** (`package:com.google.android.tvlauncher`).
- Animation scales: `window = 0.5`, `transition = 0.5`, `animator = 0.5`.
