---
title: Agent 365 Lifecycle Governance
description: Read-only Microsoft Graph v1.0 and Power Platform BAP auditor for ownerless Entra application registrations and unmanaged environment lifecycle posture.
page_kind: guide
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-15"
surfaces:
  - copilot-studio-agents
  - microsoft-agent-365
azure_dependency: saas-only
necessity: optional-pattern
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: false
---

> **Validation badge:** `Lab-tested (executed 2026-12-15; observed live-ga-tenant-agent-365-lifecycle-governance-audit; no compliance determination)`

## What This Solution Does

`solutions/agent-365-lifecycle-governance/Invoke-Agent365LifecycleAudit.ps1` audits Entra application ownership (`/applications?$expand=owners($select=id)`) to surface ownerless apps/agents alongside Power Platform Managed Environment lifecycle posture via the BAP Admin REST API. Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-15)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` (`Az.Accounts` + `Microsoft.Graph.Authentication 2.37.0`):

| Check | Observed | Source |
|---|---|---|
| `OwnerlessEntraApplications` | `9/16` | Graph v1.0 `/applications?$expand=owners` |
| `UnmanagedPowerPlatformEnvs` | `7/11` | Power Platform BAP Admin REST API |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `53bc31d8538a3e8dd34b72b879ac8664f523dd8a6446ad57a18d79a8c204b73e`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'Application.Read.All','Directory.Read.All' -NoWelcome
Connect-AzAccount -UseDeviceAuthentication -Scope Process -SkipContextPopulation
pwsh -NoProfile -File solutions/agent-365-lifecycle-governance/Invoke-Agent365LifecycleAudit.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Environment Lifecycle Management Audit](/solutions/environment-lifecycle-management/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
