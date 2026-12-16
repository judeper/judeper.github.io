---
title: Model Risk Management Automation
description: Read-only MRM-style inventory evidence collector spanning Entra app ownership, Conditional Access baseline, and Power Platform Managed Environments.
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

> **Validation badge:** `Lab-tested (executed 2026-12-16; observed live-ga-tenant-mrm-inventory-evidence-collector; no compliance determination)`

## What This Solution Does

`solutions/model-risk-management-automation/Invoke-MrmInventoryCollector.ps1` (Wave 3.6) is a hardened **read-only** PowerShell 7 collector that gathers MRM-style inventory evidence across Entra app ownership, Conditional Access baseline, and Power Platform Managed Environments. Makes **no tenant writes** and **no compliance determination**.

> **Regulatory scope note:** On April 17, 2026, OCC Bulletin 2026-13, Federal Reserve SR 26-2, and FDIC FIL-15-2026 superseded the 2011 SR 11-7 / OCC 2011-12 framework and expressly stated that generative AI and agentic AI models are not within scope of that guidance. Institutions using this collector to maintain an agent inventory do so as a firm-owned risk-governance choice (see [US FSI Regulatory Baseline](/foundation/regulatory/us-fsi-baseline/)).

## Observed Synthetic GA Lab Results (2026-12-16)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` using process-scoped read-only sessions:

| Check | Observed | Source / Notes |
|---|---|---|
| `AppInventoryOwnerCoverage` | `7/16` | Graph v1.0 /applications?$expand=owners |
| `ManagedEnvsAndCaBaseline` | `4/11 managed; 6 CA enabled` | Power Platform BAP REST + Graph CA policies |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `82920733875385718893c494653fae418ccf2a13abe6c0ef18b0ebac34e7dd28`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'Application.Read.All','Policy.Read.All' -NoWelcome; Connect-AzAccount -UseDeviceAuthentication -Scope Process -SkipContextPopulation
pwsh -NoProfile -File solutions/model-risk-management-automation/Invoke-MrmInventoryCollector.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Solutions Hub](/solutions/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
