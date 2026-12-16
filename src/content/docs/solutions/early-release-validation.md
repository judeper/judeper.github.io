---
title: Early Release Validation
description: Read-only Microsoft 365 Message Center major-change and action-required tracker paired with Power Platform non-production validation environments.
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

> **Validation badge:** `Lab-tested (executed 2026-12-16; observed live-ga-tenant-early-release-validation-check; no compliance determination)`

## What This Solution Does

`solutions/early-release-validation/Invoke-EarlyReleaseValidation.ps1` (Wave 3.7) is a hardened **read-only** PowerShell 7 collector: Read-only Microsoft 365 Message Center major-change and action-required tracker paired with Power Platform non-production validation environments. Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-16)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` using process-scoped read-only sessions:

| Check | Observed | Source / Notes |
|---|---|---|
| `UpcomingMajorChanges` | `42 major / 4 action-required` | Graph v1.0 /admin/serviceAnnouncement/messages (n=100) |
| `ValidationNonProdEnvs` | `10` | Power Platform BAP Admin REST API |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `f234cbd75b422aa2ecc2efae67d15d1d80370ad2ab73f7e2a35c4d7a9c66cef3`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'ServiceMessage.Read.All' -NoWelcome; Connect-AzAccount -UseDeviceAuthentication -Scope Process -SkipContextPopulation
pwsh -NoProfile -File solutions/early-release-validation/Invoke-EarlyReleaseValidation.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Solutions Hub](/solutions/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
