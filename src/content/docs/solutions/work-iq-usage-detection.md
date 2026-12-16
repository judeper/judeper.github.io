---
title: Work IQ Usage Detection
description: Read-only Exchange Online unified audit ingestion, 24h CopilotInteraction count (zero prompt text), and Copilot SKU detector.
page_kind: guide
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-16"
surfaces:
  - microsoft-365-copilot
  - microsoft-365-copilot-cowork
azure_dependency: saas-only
necessity: optional-pattern
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: false
---

> **Validation badge:** `Lab-tested (executed 2026-12-16; observed live-ga-tenant-work-iq-usage-detection-audit; no compliance determination)`

## What This Solution Does

`solutions/work-iq-usage-detection/Invoke-WorkIqUsageDetection.ps1` (Wave 3.4) is a hardened **read-only** PowerShell 7 collector: Read-only Exchange Online unified audit ingestion, 24h CopilotInteraction count (zero prompt text), and Copilot SKU detector. Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-16)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` using process-scoped read-only sessions:

| Check | Observed | Source / Notes |
|---|---|---|
| `UnifiedAuditLogIngestion` | `True` | 24h CopilotInteraction count: 10 (zero prompt text) |
| `CopilotSkusObserved` | `0` | Graph v1.0 /subscribedSkus |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `e3805b4d09b9f6c6ef392a4e33af5b3066b22be3f02b752be69dca745ac9c6a2`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'Organization.Read.All' -NoWelcome; Connect-ExchangeOnline -Device
pwsh -NoProfile -File solutions/work-iq-usage-detection/Invoke-WorkIqUsageDetection.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Solutions Hub](/solutions/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
