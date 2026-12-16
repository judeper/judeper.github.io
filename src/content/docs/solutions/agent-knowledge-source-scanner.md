---
title: Agent Knowledge Source Scanner
description: Read-only SharePoint Online tenant sharing and site-grounding exposure scanner via Microsoft Graph v1.0.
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

> **Validation badge:** `Lab-tested (executed 2026-12-16; observed live-ga-tenant-agent-knowledge-source-scan; no compliance determination)`

## What This Solution Does

`solutions/agent-knowledge-source-scanner/Invoke-AgentKnowledgeSourceScan.ps1` (Wave 3.4) is a hardened **read-only** PowerShell 7 collector: Read-only SharePoint Online tenant sharing and site-grounding exposure scanner via Microsoft Graph v1.0. Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-16)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` using process-scoped read-only sessions:

| Check | Observed | Source / Notes |
|---|---|---|
| `SharePointSitesSampled` | `0` | Graph v1.0 /sites (scope-bounded: Response status code does not indicate success: BadRequest (Bad Request).) |
| `TenantSharingCapability` | `externalUserAndGuestSharing` | DomainRestrictionMode: none (Graph v1.0 /admin/sharepoint/settings) |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `69065d046daa195e930b12cdf46634a1b11f9674b7b88d8e6007201ddbb13ca0`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'SharePointTenantSettings.Read.All' -NoWelcome
pwsh -NoProfile -File solutions/agent-knowledge-source-scanner/Invoke-AgentKnowledgeSourceScan.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Solutions Hub](/solutions/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
