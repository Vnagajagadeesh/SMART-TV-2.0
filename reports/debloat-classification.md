# Safe Debloating Classification — Realme AI PONT (`DVB91RM` / Android TV 11)

Total packages inventoried before Plume install: **122** (`5` already disabled).
**Policy**: Reversible `pm disable-user --user 0` only, **never** applied without explicit approval.

## 1. Essential System Packages (Never Modify)
- Core framework & UI: `android`, `com.android.systemui`, `com.android.tv.settings`, `com.android.tv.overlay.lowram`, `com.android.providers.settings`, `com.android.providers.tv`, `com.android.providers.media*`, `com.android.providers.downloads`, `com.android.externalstorage`, `com.android.documentsui`, `com.android.inputdevices`, `com.android.keychain`, `com.android.se`
- Connectivity & Permissions: `com.android.bluetooth*`, `com.android.networkstack.*`, `com.android.wifi.resources*`, `com.android.captiveportallogin`, `com.google.android.permissioncontroller`, `com.google.android.packageinstaller`, `com.google.android.webview`

## 2. Important Google / Android TV Services (Preserve)
- `com.google.android.gms` (Play Services), `com.google.android.gsf` (Services Framework), `com.android.vending` (Play Store)
- `com.google.android.tvlauncher` (Stock Home — **preserve** per Plume guidance)
- `com.google.android.apps.mediashell` (Chromecast built-in)
- `com.google.android.tv.remote.service` (Android TV Remote Service)
- `com.google.android.katniss` (Google Assistant), `com.google.android.tts`, `com.google.android.inputmethod.latin`
- `com.google.android.backdrop` (Ambient mode), `com.google.android.tungsten.setupwraith`

## 3. Manufacturer / SoC Services (MediaTek / Changhong / Homwee — Preserve)
- `com.mediatek.tvinput`, `com.mediatek.tv.service`, `com.mediatek.wwtv.tvcenter`, `com.mediatek.wwtv.setupwizard`, `com.mediatek.autopair`, `com.mediatek.network`, `com.mediatek.testpq`, `com.mediatek.overlay.*`, `com.mediatek.tv.oneworld.tvcenteroverlay`
- `com.homwee.aipont`, `com.homwee.synckey`, `com.homwee.dmt.upgrade`, `com.homwee.factory`, `com.homwee.overlay.tvservice`, `com.mstar.android.tv.disclaimercustomization`

## 4. Optional User & Streaming Applications (Keep Unless User Requests Removal)
- **Streaming & Media**: `com.google.android.youtube.tv`, `in.startv.hotstar` (JioHotstar), `org.videolan.vlc`, `com.mxtech.videoplayer.television`, `com.google.android.videos`, `app.netmirror.newtv`, `com.internet.tvbrowser`
- **OEM Cast/Media**: `com.homwee.howtocast`, `com.homwee.mmp.fileexplorer`, `com.homwee.mmp.imageplayer`, `com.homwee.mmp.screenshare`, `com.homwee.multiscreenshare`
- **User-Installed Utilities/Games**: `me.turbovpn.vpn`, `cm.aptoide.pt`, `com.vectorunit.purple.googleplay` (Beach Buggy Racing)
- **Already Disabled (5)**: `com.amazon.amazonvideo.livingroom`, `com.cltv.fast`, `com.google.android.marvin.talkback`, `com.google.android.youtube.tvmusic`, `com.netflix.ninja`

## 5. Potentially Removable / Safe Disable Candidates (Awaiting Approval)

| Package | Purpose | Observed Impact | Recommendation |
|---|---|---|---|
| `tv.anoki.acr.controller` | Automatic Content Recognition (ACR) | ~11.4 MB RSS running in background | **Disable (`--user 0`)** |
| `com.google.android.feedback` | Google Feedback agent | Background telemetry | **Disable (`--user 0`)** |
| `com.google.android.play.games` | Google Play Games | Unused if no Play Games | **Disable (`--user 0`)** |
| `com.homwee.store` | OEM App Store | Redundant with Play Store | **Disable (`--user 0`)** |
| `com.homwee.help` | OEM Help app | Unused | **Disable (`--user 0`)** |
| `com.google.android.tvrecommendations` | Stock Home recommendations | ~24.9 MB RSS in background | **Optional** (only if using Plume) |
