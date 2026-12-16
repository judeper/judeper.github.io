---
title: Action Confirmation Auditor
description: Read-only Power Platform BAP connector DLP and Entra Conditional Access MFA grant-control auditor for high-impact agent actions.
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

> **Validation badge:** `Lab-tested (executed 2026-12-16; observed live-ga-tenant-action-confirmation-and-connector-audit; no compliance determination)`

## What This Solution Does

`solutions/action-confirmation-auditor/Invoke-ActionConfirmationAudit.ps1` (Wave 3.4) is a hardened **read-only** PowerShell 7 collector: Read-only Power Platform BAP connector DLP and Entra Conditional Access MFA grant-control auditor for high-impact agent actions. Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-15)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` using process-scoped read-only sessions:

| Check | Observed | Source / Notes |
|---|---|---|
| `PowerPlatformDlpPolicies` | `1` | Policies with business-group segregation: 0 (BAP REST) |
| `CaPoliciesRequiringMfa` | `5/6` | Graph v1.0 /identity/conditionalAccess/policies |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `2f3ce8c1cbd25dbdeaa938a2a1516bfdfea9ef3ef6c9d0314ed0269e399a2202`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'Policy.Read.All' -NoWelcome; Connect-AzAccount -UseDeviceAuthentication -Scope Process -SkipContextPopulation
pwsh -NoProfile -File solutions/action-confirmation-auditor/Invoke-ActionConfirmationAudit.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Solutions Hub](/solutions/) · [Solutions Roadmap](/solutions/roadmap/)