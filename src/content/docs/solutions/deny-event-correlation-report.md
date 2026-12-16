---
title: Deny Event Correlation Report
description: Read-only correlator of Entra Conditional Access block policies and Power Platform DLP blocked-connector posture.
page_kind: guide
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-16"
surfaces:
  - copilot-studio-agents
  - microsoft-agent-365
azure_dependency: saas-only
necessity: optional-pattern
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: false
---

> **Validation badge:** `Lab-tested (executed 2026-12-16; observed live-ga-tenant-deny-event-correlation-audit; no compliance determination)`

## What This Solution Does

`solutions/deny-event-correlation-report/Invoke-DenyEventCorrelationReport.ps1` (Wave 3.5) is a hardened **read-only** PowerShell 7 collector: Read-only correlator of Entra Conditional Access block policies and Power Platform DLP blocked-connector posture. Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-16)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` using process-scoped read-only sessions:

| Check | Observed | Source / Notes |
|---|---|---|
| `CaBlockPolicies` | `1/6` | Graph v1.0 Conditional Access grantControls=block |
| `PowerPlatformBlockedConnectors` | `0` | Across 1 BAP DLP policy(ies) |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `e03a39e30a8495f19fc4f2bb5980251e074ed72ff93c6c20c11292bb1f3955c4`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'Policy.Read.All' -NoWelcome; Connect-AzAccount -UseDeviceAuthentication -Scope Process -SkipContextPopulation
pwsh -NoProfile -File solutions/deny-event-correlation-report/Invoke-DenyEventCorrelationReport.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Solutions Hub](/solutions/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
