---
title: Agent Registry Automation
description: Read-only cross-plane Entra app, service principal, and Power Platform environment catalog snapshot for enterprise AI inventory reconciliation.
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

> **Validation badge:** `Lab-tested (executed 2026-12-16; observed live-ga-tenant-agent-registry-snapshot; no compliance determination)`

## What This Solution Does

`solutions/agent-registry-automation/Invoke-AgentRegistrySnapshot.ps1` (Wave 3.6) is a hardened **read-only** PowerShell 7 collector: Read-only cross-plane Entra app, service principal, and Power Platform environment catalog snapshot for enterprise AI inventory reconciliation. Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-16)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` using process-scoped read-only sessions:

| Check | Observed | Source / Notes |
|---|---|---|
| `EntraAppsAndServicePrincipals` | `16 apps / 100 SPs` | Graph v1.0 /applications & /servicePrincipals ($top=100) |
| `PowerPlatformEnvironments` | `11` | Power Platform BAP Admin REST API |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `2e41c07c9faf9519b78ff49c3b0e45bf073fa65b6367bd860daedf481cad5559`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'Application.Read.All' -NoWelcome; Connect-AzAccount -UseDeviceAuthentication -Scope Process -SkipContextPopulation
pwsh -NoProfile -File solutions/agent-registry-automation/Invoke-AgentRegistrySnapshot.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Solutions Hub](/solutions/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
