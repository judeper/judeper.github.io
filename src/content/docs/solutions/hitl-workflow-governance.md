---
title: HITL Workflow Governance Audit
description: Read-only Microsoft Entra directory role and ID Governance access-review auditor for human-in-the-loop oversight posture.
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

> **Validation badge:** `Lab-tested (executed 2026-12-16; observed live-ga-tenant-hitl-workflow-governance-audit; no compliance determination)`

## What This Solution Does

`solutions/hitl-workflow-governance/Invoke-HitlWorkflowGovernanceAudit.ps1` (Wave 3.4) is a hardened **read-only** PowerShell 7 collector: Read-only Microsoft Entra directory role and ID Governance access-review auditor for human-in-the-loop oversight posture. Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-15)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` using process-scoped read-only sessions:

| Check | Observed | Source / Notes |
|---|---|---|
| `ActiveEntraDirectoryRoles` | `17` | Graph v1.0 /directoryRoles |
| `AccessReviewDefinitions` | `0` | Graph v1.0 /identityGovernance/accessReviews/definitions (observed) |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `d1e3d629d160cc83a5908789464894ae8e4a553b70fa5155a0c1fcd38a58b119`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'Directory.Read.All','AccessReview.Read.All' -NoWelcome
pwsh -NoProfile -File solutions/hitl-workflow-governance/Invoke-HitlWorkflowGovernanceAudit.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Solutions Hub](/solutions/) · [Solutions Roadmap](/solutions/roadmap/)