# Recovery & Rollback Plan

## Principle: Every Change Must Be Reversible

Before any modification is executed on the TV:
1. A timestamped backup snapshot is created under `backups/<timestamp>/`.
2. A matching `rollback.ps1` script is generated from the pre-change state.
3. The original stock launcher package is **never** uninstalled or disabled until the replacement launcher is installed, tested, and confirmed working with the physical remote.

## Rollback Procedures

### 1. Restore a Disabled Package
```powershell
adb -s <TV_IP>:5555 shell pm enable <package_name>
# Or if disabled for user 0:
adb -s <TV_IP>:5555 shell pm enable --user 0 <package_name>
```

### 2. Restore Original Launcher
```powershell
# Re-enable stock launcher if disabled
adb -s <TV_IP>:5555 shell pm enable <stock_launcher_pkg>
# Set stock launcher as default Home activity
adb -s <TV_IP>:5555 shell cmd package set-home-activity <stock_launcher_pkg>/<home_activity>
```

### 3. Restore Animation Scales (Android Defaults = 1.0)
```powershell
adb -s <TV_IP>:5555 shell settings put global window_animation_scale 1.0
adb -s <TV_IP>:5555 shell settings put global transition_animation_scale 1.0
adb -s <TV_IP>:5555 shell settings put global animator_duration_scale 1.0
```

### 4. Emergency TV-Side Recovery (If ADB Is Unavailable)
- Power cycle the TV (unplug for 30 seconds).
- If the TV boots without a working Home app, press the **Settings** button on the realme remote (or use Google Assistant / Input -> Settings) -> **Apps** -> **See all apps** -> **Show system apps** -> re-enable the stock launcher or uninstall the third-party launcher.

## Limitations (Explicitly Acknowledged)
- Ordinary unrooted ADB cannot create a full raw firmware/partition image (`dd` / NAND backup).
- System apps removed with `pm uninstall --user 0` can be restored via `cmd package install-existing <pkg>` on Android 11, but `pm disable-user --user 0` is safer and preferred.
