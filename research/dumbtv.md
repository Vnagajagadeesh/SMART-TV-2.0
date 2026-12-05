# Research Report: DumbTV

- **Repository**: `https://github.com/humblemuzzu/dumbtv`
- **Latest Release Inspected**: `launcher-v1.13` (2026-11-30) — `dumbtv-home.apk` (144,413 bytes) + `.sha256`
- **License**: MIT (`LICENSE`)

## Architecture & Components

- **Primary Target**: Fire TV / Fire OS (Fire TV Stick, Cube, Fire TV Edition) via POSIX shell scripts (`scripts/all.sh`, `preflight.sh`, `debloat.sh`, `restore.sh`, `verify.sh`, `dnsfilter.sh`).
- **Launcher**: `dumbtv-home.apk` (144 KB, zero internet access, minimal clock + Apps row + Inputs row).
- **DNS Filtering**: `scripts/dnsfilter.sh` — on-device DNS filter / Private DNS validation (`verify-blocked.txt`, `verify-allowed.txt`).
- **Device Catalog**: `catalog/devices/*.yaml` with JSON schema validation (`catalog/schema.json`, `catalog/validate.py`).

## Compatibility with Realme ATV AI-PONT (Android TV 11, V2.00048)

- **Matches Found in Repo**: `catalog/devices/androidtv-changhong-ai-pont.yaml` — *"Changhong AI PONT (Google TV, Android 14)"*, `status: partial`, `tested_on: UKNV.260603.001`.
- **Critical Caveats**:
  - The YAML file itself explicitly states: `quirks: "Android 14 SDK 34. Fire OS scripts are inappropriate. No verified debloat profile exists for this model."`
  - It is a partial manual session on **Android 14**, NOT Android TV 11 (`V2.00048`).
  - During that session, Wi-Fi settings were unexpectedly lost (cause not established) and Play Protect prompted on older target SDK.
  - DumbTV's `all.sh` and Fire OS scripts are **incompatible** with Android TV 11 and must **not** be run on this TV.

## Verdict

- **Reusable**: Checksum-verified release pattern (`.sha256`), preflight read-only check concept (`preflight.sh`), YAML/JSON schema validation (`catalog/validate.py`), and DNS blocklist verification (`verify-blocked` / `verify-allowed` test domains).
- **Not Reusable**: Fire OS scripts (`all.sh`, `debloat.sh`), Fire OS package lists, and unverified Android 14 AI-PONT assumptions.
