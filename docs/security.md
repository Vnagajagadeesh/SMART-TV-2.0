# Security & Privacy Policy

## Core Principles

1. **Zero Credential Exposure**: No API keys, tokens, passwords, or private keys in source code. Use environment variables or OS credential stores.
2. **No Public ADB Exposure**: ADB over TCP (`5555`) must **never** be port-forwarded or exposed beyond the local LAN.
3. **Device Identifier Redaction**: Serial numbers (`ro.serialno`, `adb get-serialno`), Wi-Fi/Ethernet MAC addresses, and Bluetooth MAC addresses must be redacted before saving shareable reports.
4. **Authorisation Integrity**: Never bypass Android's RSA ADB pairing prompt, Play Protect, or runtime permission dialogs.
5. **Least Privilege & Reversibility**:
   - No rooting, no bootloader unlocking, no `system` partition writes.
   - Use `pm disable-user --user 0 <pkg>` instead of `pm uninstall` wherever possible.
   - Verify SHA-256 checksums of any downloaded APK or Platform Tools binary against official releases.
6. **Approval Gates**:
   - Connecting to the TV via ADB requires user approval.
   - Installing APKs, disabling packages, modifying system settings (`settings put`), changing router/DNS settings, and deploying cloud services each require explicit approval.

## Operation Boundaries

| Category | Examples |
|---|---|
| **A. Cloud-Only** | Storing signed config manifests, GitHub Actions CI/linting, hosting static dashboard UI, tracking release checksums. *Cannot reach private LAN TV directly.* |
| **B. Laptop Automation** | Read-only ADB diagnostics, local network latency/DNS tests, backup generation, dry-run validation, local dashboard server. |
| **C. Initial TV Authorisation** | Enabling Developer Options, toggling USB/Network Debugging, accepting RSA key fingerprint on TV screen. |
| **D. Physical Interaction** | Pressing OK on TV remote for ADB prompt, confirming default Home app or accessibility permission if prompted. |
| **E. Unsupported** | Full raw NAND/firmware dump without root, bypassing OS security dialogs, hardware RAM/CPU upgrades, direct cloud-to-TV ADB. |
