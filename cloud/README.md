# Cloud Management Architecture — SMART TV 2.0

## Security Principle: Pull-Only Local Agent

> [!CAUTION]
> A cloud service **cannot** and **must not** directly reach a TV on a private home LAN. ADB (`5555`) must never be port-forwarded or exposed to the public internet.

Instead, SMART TV 2.0 uses a **Local-Agent Pull Model**:
1. **Cloud Control Plane** hosts versioned, schema-validated configuration profiles and static dashboard assets.
2. **Windows 11 Local Agent** pulls the desired configuration over HTTPS, validates it locally, and applies approved changes to the TV over LAN ADB.
3. **Telemetry / Reports** (with serial numbers, MACs, and BSSIDs redacted) can optionally be pushed from the laptop to the cloud with explicit user approval.

## Free-Tier Service Evaluation

| Service | Role | Free Tier Suitability | Security & Auth |
|---|---|---|---|
| **GitHub + GitHub Actions** | Config repo, CI JSON schema validation, release checksum verification | **Recommended (Core)** — Unlimited public/private repo actions for personal use | GitHub OAuth / Fine-grained PAT (stored in Windows Credential Manager, never in code) |
| **Cloudflare Pages + Access** | Optional static dashboard hosting + Zero Trust auth | **Recommended (Dashboard)** — Free static hosting + Cloudflare Access (email OTP / GitHub SSO) | Zero Trust Access policy blocks unauthenticated public access |
| **Supabase** | Optional Postgres DB for multi-TV report history & auth | Good for structured telemetry if needed | Row-Level Security (RLS) + JWT Auth; anon key alone must not grant write access |
| **Firebase** | Optional Realtime DB / Hosting | Good alternative to Supabase | Firebase Auth + Security Rules |

## Recommended Stack
- **Phase 1 (Local-First)**: GitHub (config + CI validation) + Local Python/PowerShell Dashboard (`127.0.0.1`).
- **Phase 2 (Cloud-Synced, Requires Approval)**: Cloudflare Pages + Cloudflare Access for authenticated remote viewing of redacted reports, plus GitHub Actions CI (`validate.yml`).
