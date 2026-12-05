# Compatibility Report — Realme ATV AI-PONT (Android TV 11, V2.00048)

## Status: Preliminary (Pending Live Read-Only ADB Diagnostics)

| Component | Compatibility Status | Evidence & Notes |
|---|---|---|
| **Plume Launcher v1.8 (`dev.plume`)** | **Verified Compatible (Software)** | `minSdk = 26` (Android 8.0) <= TV's Android TV 11 (`SDK 30`). Leanback-native. RAM/render smoothness to be measured on-device. |
| **CleanYourTV PowerShell Pattern** | **Compatible (Methodology)** | `pm disable-user --user 0` and `pm enable` are standard Android 11 ADB shell commands. Specific package lists require live TV `pm list packages` inspection. |
| **DumbTV Fire OS Scripts** | **Incompatible** | Targets Fire OS (`amazon.hardware.fire_tv`). Must not be executed on Android TV 11. |
| **Community AI-PONT Android 14 Notes** | **Not Directly Applicable** | Both `dumbtv` (`androidtv-changhong-ai-pont.yaml`) and `cleanyourtv` (`hyundai-ai-pont-co-osaka.md`) document **Android 14 (SDK 34)** ODM boards, whereas this TV runs **Android TV 11 (`V2.00048`)**. |
| **Private DNS (`dns_mode`)** | **Needs Verification** | Android TV 11 often hides Private DNS in Settings UI, though `settings get/put global private_dns_mode` may work via ADB depending on vendor build. |

## Known Unknowns Blocking Final Sign-Off

1. Exact SoC / board (`ro.board.platform`, `ro.hardware`) and RAM capacity (`MemTotal`).
2. Whether `AI PONT` is a vendor-customised launcher or standard `com.google.android.tvlauncher` + OEM apps.
3. Whether Network ADB (`5555`) is available in Developer Options on `V2.00048`.
4. Available internal storage and userspace `lmkd` aggressiveness.
