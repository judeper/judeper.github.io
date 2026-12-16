---
title: Conflict-of-Interest (COI) Testing Readiness
description: Read-only Power Platform security-group environment isolation and Purview DLP readiness checker supporting US FSI COI segmentation testing.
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

> **Validation badge:** `Lab-tested (executed 2026-12-16; observed live-ga-tenant-coi-segmentation-readiness-check; no compliance determination)`

## What This Solution Does

`solutions/coi-testing/Invoke-CoiTestingReadiness.ps1` (Wave 3.7) is a hardened **read-only** PowerShell 7 collector: Read-only Power Platform security-group environment isolation and Purview DLP readiness checker supporting US FSI COI segmentation testing. Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-16)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` using process-scoped read-only sessions:

| Check | Observed | Source / Notes |
|---|---|---|
| `SecurityGroupIsolatedEnvs` | `1/11` | Power Platform BAP Admin REST API |
| `PurviewDlpPolicies` | `7` | Purview Get-DlpCompliancePolicy (observed) |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `6e0e7e61e710c652a337973be80a64d4ff6f808c895cdd6da5ecfdad541a6579`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-AzAccount -UseDeviceAuthentication -Scope Process -SkipContextPopulation; Connect-IPPSSession -DisableWAM
pwsh -NoProfile -File solutions/coi-testing/Invoke-CoiTestingReadiness.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Solutions Hub](/solutions/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
