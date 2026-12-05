# SMART TV 2.0 — Final Implementation Report

- **Date**: 2026-12-05
- **Target Device**: Realme AI PONT (`Changhong` / `DVB91RM` / `ikebukuro`), Android TV `11` (SDK `30`), Build `RTO2.250804.001`
- **Endpoint**: `10.237.133.25:5555` (Wi-Fi)

## 1. Status Breakdown (Completed vs. Pending Approval)

| Area | Status | Details |
|---|---|---|
| **Workspace, Docs & Research** | **Completed & Tested** | Audited CleanYourTV `v3.6.0`, DumbTV `v1.13`, Plume `v1.8`; 3/3 unit tests & 8/8 script syntax checks pass |
| **Official ADB & Diagnostics** | **Completed & Tested** | Platform Tools `37.0.3-16887417` installed locally; full read-only hardware/software/disk/Wi-Fi diagnostics collected |
| **Pre-Change Backup** | **Completed** | Snapshot at `backups/20261205-142838/` with `rollback.ps1` |
| **Plume Launcher v1.8** | **Installed & Launch-Tested** | Verified SHA-256 `dec44bc...`, installed (`Success`), cold-launched (`7562 ms`, `34.2 MB` PSS), stock Home preserved |
| **Home Button Integration** | **Prepared, Not Applied** | Requires approval for `WRITE_SECURE_SETTINGS` + `HomeOverride` Accessibility service |
| **Safe Debloating** | **Prepared, Not Applied** | 122 packages classified; 5–6 safe `--user 0` candidates ready in dry-run profile |
| **Animation Tuning (`0.5x`)** | **Prepared, Not Applied** | `tune-animations.ps1` ready with `-RestoreDefaults` |
| **Network / DNS Optimisation** | **Measured, Not Applied** | ISP DNS `673.6 ms` avg vs Quad9 `71.06 ms` / Google `71.9 ms`; requires router/DNS approval |
| **Cloud Deployment** | **Designed, Not Deployed** | Pull-only local-agent schema & local dashboard (`http://127.0.0.1:8765/dashboard/`) ready |

## 2. Measured Hardware, Performance, Storage & Network Findings

- **Hardware**: MediaTek/MStar `m5621` quad-core ARMv7 (`armeabi-v7a`), Mali-470 MP GPU, `1280x720` @ `60 Hz`, `ro.debuggable=0`, `verifiedbootstate=green`.
- **RAM**: `929,000 kB` (~907 MiB total — 1 GB low-RAM class) + `511,996 kB` zRAM swap. Free/Available RAM fluctuates around `36–91 MiB` free / `158–269 MiB` available; **428** total processes (kernel + userspace) observed.
- **Storage**: `/data` is `4.2 GiB` total, `1.3–1.4 GiB` (`32%`) free. `dumpsys diskstats` shows `1,895 MB` App Size, `1,173 MB` App Data, and **`381.6 MB` App Cache**.
- **Plume Launcher Footprint**: **`35,028 kB` (~34.2 MB) Total PSS**, `15,096 kB` (~14.7 MB) Private Dirty.
- **Network**: TV is on **2.4 GHz Wi-Fi** (`2467 MHz`, `144 Mbps` link speed, `-50` to `-58 dBm` RSSI). Windows-side DNS benchmark showed local DHCP/ISP DNS averaged **`673.6 ms`** (with a `2577.12 ms` spike on `youtube.com`), compared to **`71.06 ms`** (Quad9) and **`71.90 ms`** (Google DNS), with `0%` ping loss.

## 3. Consolidated Approval Request (Next Steps)

1. **Plume Home Button Integration**: Grant `WRITE_SECURE_SETTINGS` to `dev.plume` and enable `dev.plume/dev.plume.HomeOverride` (or set Plume as default Home) while keeping `com.google.android.tvlauncher` intact.
2. **Safe Reversible Debloating**: Run `pm disable-user --user 0` on the 5–6 classified candidates (`tv.anoki.acr.controller`, `com.google.android.feedback`, `com.google.android.play.games`, `com.homwee.store`, `com.homwee.help`, and optionally `com.google.android.tvrecommendations`).
3. **Conservative Animation Tuning**: Set `window_animation_scale`, `transition_animation_scale`, and `animator_duration_scale` to `0.5`.
4. **DNS / Wi-Fi Optimisation**: Switch TV/router DNS to `9.9.9.9` / `8.8.8.8` (and 5 GHz Wi-Fi if supported by your router/TV).
