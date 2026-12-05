# CHANGELOG

## [0.5.0] - 2026-12-05
### Verified & Documented
- Verified all 7 priority apps (YouTube, JioHotstar, NetMirror, VLC, Play Store, Settings, AI PONT/TV) and 4/4 launch + 5s Home return to `dev.plume/.MainActivity`.
- Created `reports/unused-app-review.md`, `reports/personalized-home-screen-report.md`, `reports/home-screen-before-after.json`, and `scripts/recovery/rollback-home-customization.ps1`.
- Preserved all 11 existing disabled packages without disabling or uninstalling anything new.

## [0.4.0] - 2026-12-05
### Added & Optimized
- Analyzed TV `usagestats` (`reports/personal-usage-analysis.md`) and created `cloud/profiles/my-personal-tv-profile.json`.
- Created pre-optimization backup (`backups/20261205-144121/`) and `scripts/recovery/rollback-personal-opt.ps1`.
- Safely disabled 6 zero-user-activity nonessential packages (`tv.anoki.acr.controller`, `com.google.android.tvrecommendations`, `com.homwee.store`, `com.homwee.help`, `com.google.android.feedback`, `com.google.android.play.games`) via `pm disable-user --user 0`.
- Recorded before/after metrics (`reports/performance-before-after.json`, `reports/personalized-optimization-report.md`).

## [0.3.0] - 2026-12-05
### Changed & Verified
- Enabled Plume `HomeOverride` (`WRITE_SECURE_SETTINGS` + accessibility service) and verified `KEYCODE_HOME` from VLC lands on `dev.plume/.MainActivity` while preserving `com.google.android.tvlauncher`.
- Applied and verified `0.5x` animation scales (`window`, `transition`, `animator`).
- Added `scripts/recovery/rollback-plume-and-animations.ps1` and `reports/plume-home-and-performance-final.md`.

## [0.2.0] - 2026-12-05
### Added & Tested
- Collected full Phase 1 TV hardware/software/storage/Wi-Fi diagnostics (`reports/device-diagnostics.json`, `reports/performance-baseline.json`).
- Created pre-install backup (`backups/20261205-142838/`).
- Installed and launch-tested verified `Plume-1.8.apk` (`dev.plume`, `34.2 MB` PSS) while preserving stock launcher (`com.google.android.tvlauncher`).
- Classified all 122 TV packages (`reports/debloat-classification.md`, `cloud/profiles/realme-ai-pont-tv11.verified.json`).
- Generated `reports/final-implementation-report.md`.

## [0.1.1] - 2026-12-05
### Added
- Installed official Google Android SDK Platform-Tools (`37.0.3-16887417`) into `tools/platform-tools/`.
- Verified `adb.exe` locally (`adb version`, `adb server-status`) without modifying system `PATH` or contacting the TV.
- Generated `reports/adb-installation-report.md` and updated `reports/environment-check.json` (`READY`).

## [0.1.0] - 2026-12-05
### Added
- Initialised `SMART-TV-2.0` workspace directory structure.
- Added core documentation (`README.md`, `PROJECT_STATUS.md`, `docs/*`).
- Initiated source-code audits for CleanYourTV, DumbTV, and Plume Launcher.
- Created read-only Windows/ADB diagnostic toolkit, network benchmark suite, backup/recovery templates, cloud architecture, and local management dashboard foundation.
