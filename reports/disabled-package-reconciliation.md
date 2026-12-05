# Disabled Package Reconciliation Report

- **Date**: 2026-12-05
- **Target**: `10.237.133.25:5555`
- **Actual `pm list packages -d` Count**: **11**
- **Discrepancy Explanation**: There is **no** unauthorized disabling. `5` packages were **already disabled on the TV** before SMART TV 2.0 made any changes (verified in our earliest pre-change backup `backups/20261205-142838/packages-disabled.txt`), and `6` packages were reversibly disabled (`pm disable-user --user 0`) during our personalized optimization phase (`5 + 6 = 11`).

## Exact Package Breakdown (Verified via `dumpsys package`)

### Group A — Pre-Existing Disabled Packages (5)
*(Present in `backups/20261205-142838/packages-disabled.txt` prior to any project modification)*

| Package | User 0 State (`dumpsys`) | Source |
|---|---|---|
| `com.amazon.amazonvideo.livingroom` | `enabled=3` (`DISABLED_USER`) | Pre-existing |
| `com.cltv.fast` | `enabled=2` (`DISABLED`) | Pre-existing |
| `com.google.android.marvin.talkback` | `enabled=2` (`DISABLED`) | Pre-existing |
| `com.google.android.youtube.tvmusic` | `enabled=3` (`DISABLED_USER`) | Pre-existing |
| `com.netflix.ninja` | `enabled=3` (`DISABLED_USER`) | Pre-existing |

### Group B — Disabled by SMART TV 2.0 Personalized Optimization (6)
*(Reversibly disabled via `pm disable-user --user 0`; pre-change backup in `backups/20261205-144121/`)*

| Package | User 0 State (`dumpsys`) | Restore Command |
|---|---|---|
| `tv.anoki.acr.controller` | `enabled=3` (`DISABLED_USER`) | `adb -s 10.237.133.25:5555 shell pm enable --user 0 tv.anoki.acr.controller` |
| `com.google.android.tvrecommendations` | `enabled=3` (`DISABLED_USER`) | `adb -s 10.237.133.25:5555 shell pm enable --user 0 com.google.android.tvrecommendations` |
| `com.homwee.store` | `enabled=3` (`DISABLED_USER`) | `adb -s 10.237.133.25:5555 shell pm enable --user 0 com.homwee.store` |
| `com.homwee.help` | `enabled=3` (`DISABLED_USER`) | `adb -s 10.237.133.25:5555 shell pm enable --user 0 com.homwee.help` |
| `com.google.android.feedback` | `enabled=3` (`DISABLED_USER`) | `adb -s 10.237.133.25:5555 shell pm enable --user 0 com.google.android.feedback` |
| `com.google.android.play.games` | `enabled=3` (`DISABLED_USER`) | `adb -s 10.237.133.25:5555 shell pm enable --user 0 com.google.android.play.games` |
