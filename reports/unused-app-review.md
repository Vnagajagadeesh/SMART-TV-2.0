# Unused & Unselected App Review — Realme AI PONT (Android TV 11)

This review covers every user-facing (`LEANBACK_LAUNCHER`, `LAUNCHER`, or user-installed `-3`) application **outside** your 7 selected priority apps.

- **7 Selected Apps (Retained & Verified)**:
  1. YouTube (`com.google.android.youtube.tv`)
  2. JioHotstar (`in.startv.hotstar`)
  3. NetMirror (`app.netmirror.newtv`)
  4. VLC (`org.videolan.vlc`)
  5. Google Play Store (`com.android.vending`)
  6. Settings (`com.android.tv.settings`)
  7. AI PONT / TV Features (`com.homwee.aipont`, `com.mediatek.wwtv.tvcenter`, `com.mediatek.tvinput`)

## Unselected User-Facing Apps

| App Name | Package | Type | Usage (24h) | Last Used | Enabled | Visible in Plume | Hide Shortcut Supported | Safe & Reversible Disable | Dependencies / Risks | Class |
|---|---|---|---|---|---|---|---|---|---|---|
| **Browser** | `com.internet.tvbrowser` | User (`-3`) | `00:15` (2) | `2026-12-05 14:38:01` | Yes | Yes (Leanback) | Yes (Plume hold OK -> Hide) | Yes (`pm disable-user`) | None; used recently | **B / Keep** |
| **Google Play Movies & TV** | `com.google.android.videos` | User-updated (`-3`) | `0` | N/A | Yes | Yes (Leanback) | Yes (Plume hold OK -> Hide) | Yes (`pm disable-user`) | None if unused | **C (Review)** |
| **How to Cast** | `com.homwee.howtocast` | System OEM | `0` | N/A | Yes | Yes (Leanback) | Yes (Plume hold OK -> Hide) | Moderate | Guides casting; low impact | **B (Hide)** |
| **File Explorer** | `com.homwee.mmp.fileexplorer` | System OEM | `0` | N/A | Yes | Yes (Leanback) | Yes (Plume hold OK -> Hide) | Moderate | USB media playback | **A (Keep)** |
| **TV Mirror / ScreenShare** | `com.homwee.multiscreenshare` | System OEM | `0` | N/A | Yes | Yes (Leanback) | Yes (Plume hold OK -> Hide) | Moderate | Wireless screen mirroring | **C (Review)** |
| **Clock** | `com.android.deskclock` | System | `0` | N/A | Yes | Only if non-Leanback shown | Yes | No (keep) | System alarms/timers | **D (Protected)** |
| **Files (DocumentsUI)** | `com.android.documentsui` | System | `0` | N/A | Yes | Only if non-Leanback shown | Yes | No (keep) | Android file picker | **D (Protected)** |
| **Live TV (TV Center)** | `com.mediatek.wwtv.tvcenter` | System SoC | `0` | N/A | Yes | Yes (Leanback) | Yes (Plume hold OK -> Hide) | **No** | HDMI/Tuner/Inputs | **D (Protected)** |
| **Stock Android TV Home** | `com.google.android.tvlauncher` | System | `06:10` (17) | `2026-12-05 14:35:58` | Yes | System Home | N/A | **No (Never disable)** | Boot & `HomeOverride` | **D (Protected)** |

## Summary Recommendations (No Package Changes Made)
- **Hide in Plume UI (No ADB Disable Needed)**: `com.homwee.howtocast`, `com.google.android.videos`, and optionally `com.homwee.multiscreenshare` (hold **OK** on the tile in Plume -> **Hide**).
- **Awaiting Your Decision (Class C — Review)**: `com.google.android.videos` and `com.homwee.multiscreenshare` (can be disabled reversibly via `pm disable-user --user 0` only if you confirm you never use them).
