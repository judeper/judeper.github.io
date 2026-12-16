---
title: Copilot Billing Governance
description: Read-only Microsoft Graph v1.0 subscribed SKU status and unassigned seat-capacity auditor for Copilot billing governance.
page_kind: guide
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-16"
surfaces:
  - microsoft-365-copilot
  - copilot-studio-agents
azure_dependency: saas-only
necessity: optional-pattern
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: false
---

> **Validation badge:** `Lab-tested (executed 2026-12-16; observed live-ga-tenant-copilot-billing-governance-audit; no compliance determination)`

## What This Solution Does

`solutions/copilot-billing-governance/Invoke-CopilotBillingGovernance.ps1` (Wave 3.5) is a hardened **read-only** PowerShell 7 collector: Read-only Microsoft Graph v1.0 subscribed SKU status and unassigned seat-capacity auditor for Copilot billing governance. Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-16)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` using process-scoped read-only sessions:

| Check | Observed | Source / Notes |
|---|---|---|
| `ActiveVsSuspendedSkus` | `20 active / 0 non-enabled` | Graph v1.0 /subscribedSkus |
| `UnassignedSeatCapacity` | `10026` | Excludes viral/unlimited (>100k) plans |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `3383373e4854247112a9b3fd9a5373dd1f8de26a26de9fd358342b84611f6465`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'Organization.Read.All' -NoWelcome
pwsh -NoProfile -File solutions/copilot-billing-governance/Invoke-CopilotBillingGovernance.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Solutions Hub](/solutions/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
