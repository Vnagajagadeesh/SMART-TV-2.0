# System Architecture — SMART TV 2.0

## High-Level Topology

```
+---------------------------+          +-------------------------------+
|   Cloud Control Plane     |          |   Windows 11 Laptop (Local)   |
| (GitHub / Cloudflare /    |  HTTPS   | - Local Agent / CLI Scripts   |
|  Supabase - Config & UI)  |<-------->| - ADB Client (LAN only)       |
| * No direct LAN TV access |          | - Backup Archive & Dashboard  |
+---------------------------+          +---------------+---------------+
                                                       | ADB over LAN (5555)
                                                       | (Authorised RSA Key)
                                                       v
                                       +-------------------------------+
                                       |  realme ATV AI-PONT (TV 11)   |
                                       | - Plume / Verified Launcher   |
                                       | - Reversible Debloat Profile  |
                                       | - Safe Animation/DNS Settings |
                                       +-------------------------------+
```

## Component Responsibilities

1. **Local Laptop Agent (`scripts/` & `diagnostics/`)**:
   - Discovers ADB binary and checks TV reachability on LAN.
   - Runs read-only diagnostics and exports redacted JSON reports.
   - Executes approved, dry-run-capable scripts for backup, launcher setup, debloat, performance tuning, and rollback.
2. **Backup & Recovery Engine (`scripts/backup/`, `scripts/recovery/`, `backups/`)**:
   - Captures installed package list (`pm list packages -f`, `dumpsys package`), disabled packages, `settings list global/system/secure`, and `getprop` baseline.
   - Auto-generates an exact per-session `rollback.ps1` script before any change.
3. **Cloud Configuration Plane (`cloud/`)**:
   - Stores declarative JSON profiles (debloat allow/deny lists, launcher config, DNS presets) validated by JSON Schema & CI.
   - Local laptop pulls desired config over HTTPS; cloud never initiates connections to the TV.
4. **Management Dashboard (`dashboard/`)**:
   - Local web UI served on `127.0.0.1` reading `reports/*.json` and `backups/*/metadata.json` to display device health, benchmarks, debloat state, and recovery status.
