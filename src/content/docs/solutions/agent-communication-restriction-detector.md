---
title: Agent Communication Restriction Detector
description: Read-only Power Platform BAP connector DLP and Microsoft Graph authorizationPolicy auditor for agent external communication restrictions.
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

> **Validation badge:** `Lab-tested (executed 2026-12-15; observed live-ga-tenant-agent-communication-restriction-audit; no compliance determination)`

## What This Solution Does

`solutions/agent-communication-restriction-detector/Invoke-AgentCommunicationRestrictionAudit.ps1` audits Power Platform connector DLP policies (`apiPolicies`) via the native BAP Admin REST API to verify whether tenant-wide connector blocks are configured, alongside Entra `authorizationPolicy` (`allowInvitesFrom`) via Microsoft Graph `v1.0`. Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-15)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` (`Az.Accounts` + `Microsoft.Graph.Authentication 2.37.0`):

| Check | Observed | Source |
|---|---|---|
| `PowerPlatformDlpPolicies` | `1` (`Policies blocking >=1 connector: 0`) | Power Platform BAP Admin REST API (`apiPolicies`) |
| `EntraAllowInvitesFrom` | `adminsAndGuestInviters` | Graph v1.0 `/policies/authorizationPolicy` |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `268b863421a1ce2e274ae052315a9c7bce05d457e7b717e032b37f1a28d2da6f`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'Policy.Read.All' -NoWelcome
Connect-AzAccount -UseDeviceAuthentication -Scope Process -SkipContextPopulation
pwsh -NoProfile -File solutions/agent-communication-restriction-detector/Invoke-AgentCommunicationRestrictionAudit.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Agent Access Monitor](/solutions/agent-access-monitor/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
