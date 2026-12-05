# Personalized Optimization Report — Realme AI PONT (Android TV 11)

- **Date**: 2026-12-05
- **Profile**: [my-personal-tv-profile.json](file:///d:/SMART-TV-2.0/cloud/profiles/my-personal-tv-profile.json)
- **Pre-Change Backup**: `D:\SMART-TV-2.0\backups\20261205-144121\`
- **Rollback Script**: [rollback-personal-opt.ps1](file:///d:/SMART-TV-2.0/scripts/recovery/rollback-personal-opt.ps1)
- **Updated Project Completion**: **~90%** *(remaining ~10% is optional DNS/Wi-Fi tuning & optional cloud sync)*

## 1. Preserved Apps (All Recorded Usage & Streaming)
- YouTube (`com.google.android.youtube.tv`), NetMirror (`app.netmirror.newtv`), JioHotstar (`in.startv.hotstar`), VLC (`org.videolan.vlc`), MX Player, Browser (`com.internet.tvbrowser`), AI PONT (`com.homwee.aipont`), Play Store (`com.android.vending`), Plume (`dev.plume`), and Stock Home (`com.google.android.tvlauncher`).

## 2. Safely Disabled Packages (`pm disable-user --user 0`, Reversible)
1. `tv.anoki.acr.controller` (`17,032 KB` RSS background ACR service)
2. `com.google.android.tvrecommendations` (`29,552 KB` RSS stock Home feed)
3. `com.homwee.store`
4. `com.homwee.help`
5. `com.google.android.feedback`
6. `com.google.android.play.games`

## 3. Measured Before vs. After Comparison
- **Available RAM (`MemAvailable`)**: `248,072 kB` (~242.3 MiB) -> **`258,096 kB` (~252.0 MiB)** (`+10,024 kB` / `+9.8 MiB`)
- **Cached RAM**: `220,212 kB` -> `234,636 kB`
- **Process Count**: `429` -> `429`
- **Animation Scales**: `0.5` / `0.5` / `0.5` verified
- **Home Navigation**: `KEYCODE_HOME` from YouTube landed on `dev.plume/.MainActivity`. On the 2-second VLC test, `com.google.android.tvlauncher/.MainActivity` was still in focus (consistent with `HomeOverride`'s ~1s delayed redirect when `tvlauncher` is intercepted).
- **Stock Launcher**: `com.google.android.tvlauncher` remains enabled and recoverable.
