---
title: Compliance Dashboard Rollup
description: Read-only cross-plane FSI AI governance posture rollup across Entra Conditional Access, Power Platform BAP, and Exchange Online unified audit.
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

> **Validation badge:** `Lab-tested (executed 2026-12-16; observed live-ga-tenant-compliance-dashboard-rollup; no compliance determination)`

## What This Solution Does

`solutions/compliance-dashboard/Invoke-ComplianceDashboardRollup.ps1` (Wave 3.5) is a hardened **read-only** PowerShell 7 collector: Read-only cross-plane FSI AI governance posture rollup across Entra Conditional Access, Power Platform BAP, and Exchange Online unified audit. Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-16)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` using process-scoped read-only sessions:

| Check | Observed | Source / Notes |
|---|---|---|
| `EntraConditionalAccessEnabled` | `6/6` | Graph v1.0 /identity/conditionalAccess/policies |
| `PowerPlatformManagedAndDlp` | `4/11 managed; 1 DLP` | Power Platform BAP Admin REST API |
| `UnifiedAuditIngestion` | `True` | Exchange Online Get-AdminAuditLogConfig |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `c97519a7703389382d06f84522309dccd51eedca8cb70de0e15f888a8598b96d`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'Policy.Read.All' -NoWelcome; Connect-AzAccount -UseDeviceAuthentication -Scope Process -SkipContextPopulation; Connect-ExchangeOnline -Device
pwsh -NoProfile -File solutions/compliance-dashboard/Invoke-ComplianceDashboardRollup.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Solutions Hub](/solutions/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
