---
title: Message Center Monitor
description: Read-only Microsoft Graph v1.0 collector for Microsoft 365 Message Center posts impacting Copilot, Copilot Studio, Agent 365, Power Platform, and Microsoft Purview.
page_kind: guide
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-15"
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

> **Validation badge:** `Lab-tested (executed 2026-12-15; observed live-ga-tenant-message-center-governance-monitor; no compliance determination)`

## What This Solution Does

`solutions/message-center-monitor/Invoke-MessageCenterMonitor.ps1` queries Microsoft Graph `v1.0` `/admin/serviceAnnouncement/messages` (`$top=100`) and filters posts relevant to US FSI AI governance (`Copilot`, `Agent`, `Purview`, `Power Platform`, `SharePoint`, `Teams`), separating major changes (`isMajorChange: true`) for triage. Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-15)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` (`Microsoft.Graph.Authentication 2.37.0`) using a process-scoped device-code session (`ServiceMessage.Read.All`):

| Check | Observed | Source |
|---|---|---|
| `MessageCenterPostsSampled` | `100` | Graph v1.0 `/admin/serviceAnnouncement/messages` (`$top=100`) |
| `CopilotAgentPurviewMatches` | `19` (`Major changes: 9`) | Keyword-filtered AI governance announcements |
| `ServiceMessageQueryStatus` | `observed` | Live Graph response verified |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `bddcf50f8a43a861efb8d69dfc0b2235b190bd11ba9aadfc91af2c5889eaf4fc`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'ServiceMessage.Read.All' -NoWelcome
pwsh -NoProfile -File solutions/message-center-monitor/Invoke-MessageCenterMonitor.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Solutions Hub](/solutions/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
