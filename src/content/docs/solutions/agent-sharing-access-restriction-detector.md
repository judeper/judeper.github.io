---
title: Agent Sharing & Access Restriction Detector
description: Read-only Power Platform BAP and Microsoft Graph v1.0 detector for unrestricted environments missing security-group boundaries and Entra service principals with open tenant-wide assignment.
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

> **Validation badge:** `Lab-tested (executed 2026-12-15; observed live-ga-tenant-agent-sharing-restriction-audit; no compliance determination)`

## What This Solution Does

`solutions/agent-sharing-access-restriction-detector/Invoke-AgentSharingRestrictionAudit.ps1` (which consolidates legacy `unrestricted-agent-sharing-detector`) audits:

1. **Power Platform environment security-group boundaries** via the native BAP Admin REST API (`https://api.bap.microsoft.com/`), counting environments without an assigned `securityGroupId`.
2. **Entra service principal assignment restrictions** via Graph `v1.0` `/servicePrincipals`, flagging principals where `appRoleAssignmentRequired` is `false`.

Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-15)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` (`Az.Accounts` + `Microsoft.Graph.Authentication 2.37.0`):

| Check | Observed | Source |
|---|---|---|
| `EnvironmentsWithoutSecGroup` | `10/11` | Power Platform BAP Admin REST API (missing `securityGroupId`) |
| `OpenAppRoleAssignmentSPs` | `100/100` | Graph v1.0 `/servicePrincipals` (`appRoleAssignmentRequired=false`) |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `e205e5fcfcd79349f4f73326a7a14fb1214d0ff7f0f4163d1d459f42a14bb992`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'Application.Read.All' -NoWelcome
Connect-AzAccount -UseDeviceAuthentication -Scope Process -SkipContextPopulation
pwsh -NoProfile -File solutions/agent-sharing-access-restriction-detector/Invoke-AgentSharingRestrictionAudit.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Agent Access Monitor](/solutions/agent-access-monitor/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
