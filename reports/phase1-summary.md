# Phase 1 Read-Only TV Diagnostics Summary

- **Collected At**: 2026-12-05
- **Target**: `10.237.133.25:5555` *(serial/MAC/BT identifiers excluded)*
- **Raw Output**: [phase1-tv-diagnostics.txt](file:///d:/SMART-TV-2.0/reports/phase1-tv-diagnostics.txt)
- **Command Status**: **All 7 read-only diagnostic groups succeeded** (0 failed commands).

## 1. System & Hardware Profile

| Property | Observed Value |
|---|---|
| **Manufacturer (ODM) / Brand** | `Changhong` / `Realme` |
| **Model / Product / Device** | `AI PONT` / `DVB91RM` / `ikebukuro` |
| **Android / SDK** | Android `11` (SDK `30`) |
| **Build ID** | `RTO2.250804.001` |
| **Fingerprint** | `Realme/DVB91RM/ikebukuro:11/RTO2.250804.001/13882904:user/release-keys` |
| **Security** | `ro.debuggable=0`, `verifiedbootstate=green` |
| **SoC / Platform** | `m5621` (MediaTek / MStar), Quad-core ARMv7 (`armeabi-v7a,armeabi`, 32-bit) |
| **Kernel** | `Linux 4.9.243+ #2 SMP PREEMPT Fri Jun 20 16:55:28 CST 2025 armv7l` |
| **Display** | `1280x720` (720p), `213 dpi`, `60.00 Hz` |

## 2. Memory (RAM) & Storage

- **Total RAM (`MemTotal`)**: `929,000 kB` (~907 MiB — 1 GB low-RAM class; `com.android.tv.overlay.lowram` & `mtk_lmkd` active)
- **Free / Available RAM**: `41,860 kB` (~40.9 MiB) free / `158,104 kB` (~154.4 MiB) available
- **Swap (zRAM)**: `511,996 kB` total / `162,300 kB` free
- **Internal Storage (`/data`)**: `4.2G` total, `2.7G` used (`67%`), **`1.3G` available**

## 3. Default Launcher, Packages & Notable Processes

- **Default Home**: `com.google.android.tvlauncher/.MainActivity` (standard Android TV Home)
- **Total Packages**: `122` (`5` disabled: `com.amazon.amazonvideo.livingroom`, `com.cltv.fast`, `com.google.android.marvin.talkback`, `com.google.android.youtube.tvmusic`, `com.netflix.ninja`)
- **Notable Background Processes**:
  - `tv.anoki.acr.controller` (~11.4 MB RSS — ACR service)
  - `com.google.android.tvrecommendations` (~24.9 MB RSS)
  - `com.google.android.tvlauncher` (~22.7 MB RSS)
  - `com.google.android.katniss:search` + `:interactor` (~29.6 MB combined RSS)
  - `com.google.android.gms.persistent` (~41.7 MB RSS)
  - `com.android.vending` + `:background` (~146.7 MB combined RSS during snapshot)

## 4. Key Compatibility Takeaways

1. **1 GB RAM / 32-bit ARMv7 (`m5621`)**: Keeping memory overhead tiny is critical. **Plume Launcher v1.8** (~0.56 MB APK, zero third-party libraries) is an ideal fit, and **no heavy visual effects** should be enabled.
2. **Stock Launcher**: `com.google.android.tvlauncher` should be preserved (per Plume's safety guidance), using Plume's `HomeOverride` or default Home role only after testing.
3. **Safe Debloat Candidates to Review Next**: `tv.anoki.acr.controller`, `com.google.android.feedback`, `com.google.android.play.games`, and unused OEM/bloat apps (`com.homwee.store`, `com.homwee.help`, etc.) — **awaiting explicit user review and approval before any backup or change**.
