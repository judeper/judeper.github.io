---
title: Content Moderation Monitor
description: Read-only Microsoft Purview DLP, sensitivity label, and Power Platform connector DLP monitor for agent content moderation layers.
page_kind: guide
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-16"
surfaces:
  - microsoft-365-copilot
  - copilot-studio-agents
  - microsoft-agent-365
azure_dependency: saas-only
necessity: optional-pattern
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: false
---

> **Validation badge:** `Lab-tested (executed 2026-12-16; observed live-ga-tenant-content-moderation-and-dlp-monitor; no compliance determination)`

## What This Solution Does

`solutions/content-moderation-monitor/Invoke-ContentModerationMonitor.ps1` (Wave 3.4) is a hardened **read-only** PowerShell 7 collector: Read-only Microsoft Purview DLP, sensitivity label, and Power Platform connector DLP monitor for agent content moderation layers. Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-16)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` using process-scoped read-only sessions:

| Check | Observed | Source / Notes |
|---|---|---|
| `PurviewDlpPolicies` | `7` | Sensitivity labels: 16 (observed) |
| `PowerPlatformDlpPolicies` | `1` | Power Platform BAP Admin REST API (apiPolicies) |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `bb3b0d7c18592d59d80a2ed5fc22b70f9ba683251c1b22be7414ed77f783f931`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-IPPSSession -DisableWAM; Connect-AzAccount -UseDeviceAuthentication -Scope Process -SkipContextPopulation
pwsh -NoProfile -File solutions/content-moderation-monitor/Invoke-ContentModerationMonitor.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Solutions Hub](/solutions/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
