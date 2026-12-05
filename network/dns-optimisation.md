# Network & DNS Optimisation Analysis

## Measured Baseline (2026-12-05, Windows 11 on Home Wi-Fi `10.237.133.175/24`)

From `reports/network-benchmark.json`:

| Resolver | Server | Avg Lookup (ms) | Notes |
|---|---|---|---|
| **Quad9** | `9.9.9.9` | **71.06 ms** | Fastest in this test + malware blocking |
| **Google DNS** | `8.8.8.8` | **71.90 ms** | Very fast, reliable |
| **Cloudflare DNS** | `1.1.1.1` | **110.90 ms** | Fast, privacy-focused |
| **System / DHCP (ISP)** | `DHCP/System` | **673.60 ms** | Experienced a `2577.12 ms` stall on `youtube.com` |

Ping latency & packet loss:
- Default Gateway (`10.237.133.116`): `3.83 ms` avg, `0%` loss
- YouTube (`youtube.com`): `38.67 ms` avg, `0%` loss
- JioHotstar (`hotstar.com`): `33.67 ms` avg, `0%` loss

## Safe Recommendations (Requires User Approval Before Applying)

1. **DNS**: Switching router DHCP DNS or TV DNS from the slow ISP/DHCP resolver (`673.6 ms` avg) to **Google (`8.8.8.8` / `8.8.4.4`)**, **Quad9 (`9.9.9.9`)**, or **Cloudflare (`1.1.1.1` / `1.0.0.1`)** can reduce app-start and thumbnail DNS stalls.
   - *Note*: Faster DNS does **not** increase raw ISP download bandwidth.
2. **Router Optimisation (Approval Required)**: Prefer 5 GHz Wi-Fi (if TV is within range and supports 802.11ac) to reduce interference and buffering jitter.
3. **Ad-Blocking DNS**: Optional router-level or Private DNS (e.g., NextDNS / Control D / AdGuard DNS) can be evaluated once Android TV 11's `private_dns_mode` support is checked via read-only ADB.
