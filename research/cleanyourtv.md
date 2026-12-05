# Research Report: CleanYourTV

- **Repository**: `https://github.com/Gathin23/cleanyourtv`
- **Website**: `https://cleanyour.tv/`
- **Latest Release Inspected**: `v3.6.0` (2026-11-20)
- **License**: Inspected in repository (`LICENSE`)

## Architecture & Components

- **Debloat & Restore Scripts**: `tools/disable.sh`, `tools/disable.ps1`, `tools/restore.sh`, `tools/restore.ps1`. Uses `pm disable-user --user 0` (reversible) rather than permanent uninstallation, and logs every disabled package for rollback.
- **Custom Launcher**: `launcher/` — native Android TV launcher (~575 KB), Apple TV-inspired pitch-black UI, top shelf ambient glow, frosted/clear pills, dock + app grid, Inputs popup, Clock screensaver, and JSON-driven themes (`themes/`, `tools/theme.sh`, `tools/theme.ps1`). Requires JDK 17–22 + Android SDK 34 to build from source (`launcher/build-and-install.sh`).
- **Diagnostics & Benchmarking**: `tools/bench.py`, `tools/trace.py`, `tools/flamechart.py`, `tools/screendiff.py`, `tools/adb-closed.py`, `tools/privacy.py`.

## Compatibility with Realme ATV AI-PONT (Android TV 11, V2.00048)

- **Matches Found in Repo**:
  - `docs/devices/hyundai-ai-pont-co-osaka.md` (Changhong `osaka`, Android 14 / API 34, MediaTek `mt5867`)
  - `docs/devices/changhong-58d4p.md` (China-market Changhong `MT9632`, Android 9)
  - **No exact `realme ATV AI-PONT` Android TV 11 (`V2.00048`) device profile exists.**
- **Key Findings**:
  - CleanYourTV's PowerShell tooling (`disable.ps1`, `restore.ps1`, `theme.ps1`) is directly relevant to Windows 11.
  - Its `hyundai-ai-pont-co-osaka.md` note explicitly warns: *not a tested or reusable debloat list*, and notes that disabling Google TV's stock launcher was avoided because it is part of the working TV/setup stack.
  - Its `changhong-58d4p.md` note warns that on low-RAM (1 GB) MediaTek/Mstar boards, aggressive userspace `lmkd` can kill backgrounded third-party launchers if not accounted for.

## Verdict

- **Reusable**: Reversible `pm disable-user --user 0` pattern, Windows PowerShell backup/restore workflow, and post-session ADB security verification (`adb-closed.py` pattern).
- **Not Directly Reusable Blindly**: Any Android 14 or Android 9 AI-PONT package list—we must inspect our TV's actual `pm list packages` output first.
