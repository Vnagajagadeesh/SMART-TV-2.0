# Research Report: Plume Launcher

- **Repository**: `https://github.com/aradhyas8/Plume_Launcher`
- **Website**: `https://plumelauncher.xyz/`
- **Latest Release Inspected**: `v1.8` (2026-11-23) — `Plume-1.8.apk` (576,762 bytes / ~0.56 MB)
- **License**: GPL-3.0 (`LICENSE`)

## Technical Inspection (`app/build.gradle.kts` & `AndroidManifest.xml`)

- **Package ID**: `dev.plume`
- **SDK Compatibility**: `minSdk = 26` (Android 8.0 Oreo), `targetSdk = 36`, `compileSdk = 36`.
  - **Android TV 11 is API/SDK 30** — cleanly supported without compatibility shims.
- **Dependencies**: **Zero third-party libraries** (`dependencies { testImplementation("junit:junit:4.13.2") }` only). Uses pure Android framework `Views` to minimize APK size and RAM footprint.
- **Reported Memory Footprint** (per project README on a 1.8 GB RAM Hisense Google TV): ~50–70 MB RAM while running (vs ~93 MB + 22 MB helper for Google TV launcher), ~95 ms return-to-home. *(Must be benchmarked on our actual realme AI-PONT hardware.)*
- **Features**:
  - Dark & Light themes, **Clear** and **Frosted** glass tiles, focus lift & edge highlight animations.
  - Built-in wallpapers (Bing daily, 4K pack, local folder/USB, QR phone upload, Aerial Views) + `GalleryDream` screensaver.
  - **Continue Watching** via Android TV `Watch Next` (`READ_TV_LISTINGS`, `READ_EPG_DATA`).
  - Remote key remapping & HDMI Sources switching from the top bar.
- **Permissions**:
  - `INTERNET`, `ACCESS_NETWORK_STATE`, `REQUEST_INSTALL_PACKAGES` (GitHub self-updates), `REQUEST_DELETE_PACKAGES` (uninstall from hold menu).
  - `READ_TV_LISTINGS`, `READ_EPG_DATA` (Watch Next).
  - `READ_MEDIA_IMAGES` / `READ_EXTERNAL_STORAGE` (only if folder wallpaper selected).
  - `SYSTEM_ALERT_WINDOW` (optional, off by default).
  - `WRITE_SECURE_SETTINGS` (optional one-time ADB grant `pm grant dev.plume android.permission.WRITE_SECURE_SETTINGS` so Plume can keep its `HomeOverride` accessibility service active without disabling the stock launcher).

## Home Button Strategy & Safety

Plume's `README.md` and `tools/plume-install.sh` explicitly advise:
- **Do NOT disable the stock launcher** on Android TV / Google TV, as it can break setup screens, HDMI input switching, or boot on some vendor builds.
- Instead, Plume supports either setting it as the default `Home` app or using its `HomeOverride` Accessibility service (`dev.plume/dev.plume.HomeOverride`), with `--undo` support in `plume-install.sh`.

## Verdict

**Primary Recommended Launcher.** Verified Android 11 compatibility (`minSdk 26 <= 30`), official GitHub release APK (~563 KB), zero third-party bloat, matches all user UI/UX requirements (dark mode, frosted/clear glass, smooth focus animations, minimal recommendations, no ads).
