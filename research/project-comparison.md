# Project Comparison Matrix

| Dimension | CleanYourTV (`v3.6.0`) | DumbTV (`launcher-v1.13`) | Plume Launcher (`v1.8`) |
|---|---|---|---|
| **Primary Purpose** | Android TV/Google TV debloat + custom launcher | Fire TV debloat + minimal launcher + DNS filter | Dedicated minimal ad-free Android TV/Google TV launcher |
| **Android TV 11 Support** | Yes (general Android TV + PowerShell tools) | Partial (Fire OS primary; AI-PONT note is Android 14) | **Yes (`minSdk = 26`, target Android 8.0–16)** |
| **APK Size** | ~575 KB (requires JDK 17–22 + Android SDK 34 to build) | ~144 KB (`dumbtv-home.apk` release) | **~563 KB (`Plume-1.8.apk` official release)** |
| **UI / Aesthetics** | Apple TV-style pitch black, top-shelf glow, themes | Ultra-minimalist (clock, Apps row, Inputs row) | **Premium dark/light, frosted/clear glass, Aerial wallpapers, Watch Next** |
| **Stock Launcher Handling** | Replaces Home; notes some TVs need stock disabled, others don't | Disables stock launcher in manual Android 14 note | **Preserves stock launcher; uses `HomeOverride` or default Home role** |
| **Windows 11 Tooling** | Native PowerShell (`disable.ps1`, `restore.ps1`, `theme.ps1`) | POSIX `.sh` scripts (requires WSL/Git Bash) | POSIX `plume-install.sh` (easily ported to PowerShell) |
| **Rollback Safety** | High (`pm disable-user` + `restore.ps1`) | High for Fire OS (`restore.sh`); unverified for AI-PONT Android 11 | **High (`--undo` flag + stock launcher untouched)** |

## Strategic Decision for SMART TV 2.0

1. **Launcher**: Adopt **Plume Launcher (`v1.8`)** as the primary candidate. It installs cleanly from an official GitHub release APK without needing a local Android SDK build chain, preserves the stock launcher, and matches the exact dark glass aesthetic requested.
2. **Debloating**: Adopt **CleanYourTV's reversible Windows/PowerShell `pm disable-user --user 0` + auto-restore pattern**, **never** applying Fire OS lists from DumbTV or unverified Android 14 AI-PONT lists blindly.
3. **DNS & Verification**: Adopt **DumbTV's DNS verification pattern** (testing ad-domain blocking vs streaming-domain reachability) using safe DNS/router or TV Private DNS checks.
