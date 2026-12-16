---
title: Agent Cost Reporting
description: Read-only Graph v1.0 subscribed SKU consumption and Power Platform environment footprint collector for AI cost governance.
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

> **Validation badge:** `Lab-tested (executed 2026-12-16; observed live-ga-tenant-agent-cost-reporting-audit; no compliance determination)`

## What This Solution Does

`solutions/agent-cost-reporting/Invoke-AgentCostReporting.ps1` (Wave 3.5) is a hardened **read-only** PowerShell 7 collector: Read-only Graph v1.0 subscribed SKU consumption and Power Platform environment footprint collector for AI cost governance. Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-16)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` using process-scoped read-only sessions:

| Check | Observed | Source / Notes |
|---|---|---|
| `SubscribedSkusAndUnits` | `20 SKUs / 530 consumed` | Graph v1.0 /subscribedSkus |
| `PowerPlatformEnvironments` | `11` | Power Platform BAP Admin REST API |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `727cb2ac2ce1811f03665e6765a0b5e1de0786bfe6444d441a7010cf6339707f`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'Organization.Read.All' -NoWelcome; Connect-AzAccount -UseDeviceAuthentication -Scope Process -SkipContextPopulation
pwsh -NoProfile -File solutions/agent-cost-reporting/Invoke-AgentCostReporting.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Solutions Hub](/solutions/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
