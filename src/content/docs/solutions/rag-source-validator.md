---
title: RAG Source Validator
description: Read-only SharePoint grounding sharing posture and Purview sensitivity-label inventory validator for RAG knowledge sources.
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

> **Validation badge:** `Lab-tested (executed 2026-12-16; observed live-ga-tenant-rag-source-validation-audit; no compliance determination)`

## What This Solution Does

`solutions/rag-source-validator/Invoke-RagSourceValidator.ps1` (Wave 3.4) is a hardened **read-only** PowerShell 7 collector: Read-only SharePoint grounding sharing posture and Purview sensitivity-label inventory validator for RAG knowledge sources. Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-16)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` using process-scoped read-only sessions:

| Check | Observed | Source / Notes |
|---|---|---|
| `SharePointGroundingSharing` | `externalUserAndGuestSharing` | Graph v1.0 /admin/sharepoint/settings |
| `PurviewSensitivityLabels` | `16` | Label policies: 5 (observed) |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `5047af0ca3f60975b424ede9d1f780d10ba37a7c688132ec6f554dadb89b1c12`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'SharePointTenantSettings.Read.All' -NoWelcome; Connect-IPPSSession -DisableWAM
pwsh -NoProfile -File solutions/rag-source-validator/Invoke-RagSourceValidator.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Solutions Hub](/solutions/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
