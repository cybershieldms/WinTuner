# Changes in the CyberShield build

This file is the GPL-3.0 section 5(a) notice of modifications. This repository is a modified version of
[svrooij/WinTuner](https://github.com/svrooij/WinTuner) (GPL-3.0, Copyright Stephan van Rooij and contributors).

## Base

- Upstream: `svrooij/WinTuner` `main` at `84b622b` (tag `v1.4.1`, 2026-07-03).

## Modifications

| Date | Author | Change |
|---|---|---|
| 2026-07-08 | Ronan Flannery | `9b9cb9d` Add Graph national cloud endpoint support (`GraphCloudEnvironment`, `-Environment` on `Connect-WtWinTuner`, authority/Graph host per cloud). |
| 2026-07-16 | Ronan Flannery | `f68bcb1` Add national cloud coverage for Graph request helpers (all deploy/get/update/remove cmdlets use the selected cloud's Graph endpoint). |
| 2026-11-28 | CyberShield Technology Solutions LLC | Repository packaging only: README notice, this file, GitHub Actions release workflow (zip + SHA-256 on GitHub Releases, optional Authenticode signing), removed PowerShell Gallery publishing and the upstream proxy health-check schedule. No changes to module source code. |
| 2026-11-28 | CyberShield Technology Solutions LLC | CI only: `scripts/cs-prepare-proxy-client.ps1` wakes the upstream proxy API and generates the proxy REST client with retries before restore (replaces upstream's separate wake job); falls back to a minimal vendored spec `src/WinTuner.Proxy.Client/cs-proxy-openapi.json` when the upstream proxy is down. No changes to module source code. |

## Known behavior of this build

- **Telemetry:** WinTuner sends usage events to the upstream WinTuner proxy service. Set `WINTUNER_TELEMETRY_OPT_OUT=1` to disable. RubyPSA sets this automatically.
- **Microsoft Store apps:** `Deploy-WtMsStoreApp` and Store search rely on the upstream proxy service and a build-time token this build does not have. Use Win32 (WinGet) apps.
- **Interactive sign-in in national clouds** requires your own app registration (`-ClientId`) in that cloud.
