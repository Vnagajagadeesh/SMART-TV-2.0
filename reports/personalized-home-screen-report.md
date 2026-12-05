# Personalized Home Screen Configuration Report

- **Date**: 2026-12-05
- **Backup Created**: `D:\SMART-TV-2.0\backups\20261205-144945\`
- **Rollback Script**: [rollback-home-customization.ps1](file:///d:/SMART-TV-2.0/scripts/recovery/rollback-home-customization.ps1)
- **Unused App Review**: [unused-app-review.md](file:///d:/SMART-TV-2.0/reports/unused-app-review.md)

## 1. Seven Selected Apps Verified on TV

1. **YouTube**: `com.google.android.youtube.tv/com.google.android.apps.youtube.tv.activity.ShellActivity`
2. **JioHotstar**: `in.startv.hotstar/com.hotstar.MainActivity`
3. **NetMirror**: `app.netmirror.newtv/.MainActivity`
4. **VLC**: `org.videolan.vlc/.StartActivity`
5. **Google Play Store**: `com.android.vending/com.google.android.finsky.tvmainactivity.TvMainActivity`
6. **Settings**: `com.android.tv.settings` (also on Plume's top bar)
7. **AI PONT / TV Features**: `com.homwee.aipont`, `com.mediatek.wwtv.tvcenter`, `com.mediatek.tvinput`

## 2. Plume Internal Configuration & Sandbox Note

- `run-as dev.plume` returned `run-as: package not debuggable: dev.plume` (expected for an official release APK on unrooted Android 11).
- Plume's **Clock & Date** and **Bing Wallpaper** are enabled by default in Plume `v1.8` (`Bing.kt`, `ClockFormat.kt`).
- Because Android's sandbox protects Plume's private `home.xml` from unrooted ADB, hiding/reordering individual tiles in Plume is performed directly on-TV via **long-press OK on any tile -> Hide / Move**.

## 3. Verification Results

- **Launch & 5s Home Return**: YouTube, JioHotstar (`2048 ms`), NetMirror (`1292 ms`), and VLC (`1591 ms`) all launched cleanly and returned to **`dev.plume/.MainActivity`** 5 seconds after `KEYCODE_HOME`.
- **D-Pad Navigation**: Tested (`DPAD_RIGHT`, `DPAD_LEFT`, `DPAD_DOWN`) — stable.
- **Invariants**: `HomeOverride` enabled (`enabled=1`), stock launcher `com.google.android.tvlauncher` enabled, animation scales `0.5 / 0.5 / 0.5`, disabled package count unchanged at `11`.
