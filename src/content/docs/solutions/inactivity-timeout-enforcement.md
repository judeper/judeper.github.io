---
title: Inactivity Timeout Enforcement (Audit)
description: Read-only Microsoft Graph v1.0 auditor for SharePoint Online idle-session sign-out settings and Entra Conditional Access sign-in frequency controls.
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

> **Validation badge:** `Lab-tested (executed 2026-12-15; observed live-ga-tenant-inactivity-timeout-posture-audit; no compliance determination)`

## What This Solution Does

`solutions/inactivity-timeout-enforcement/Invoke-InactivityTimeoutAudit.ps1` inspects SharePoint Online tenant idle-session sign-out settings (`/admin/sharepoint/settings` → `idleSessionSignOut`) alongside Entra Conditional Access `signInFrequency` policies in **read-only mode**. Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-15)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` (`Microsoft.Graph.Authentication 2.37.0`):

| Check | Observed | Source |
|---|---|---|
| `SharePointIdleSessionSignOut` | `False` (`SignOutAfterSeconds: 0`) | Graph v1.0 `/admin/sharepoint/settings` (`idleSessionSignOut`) |
| `CaSignInFrequencyPolicies` | `1` | Graph v1.0 `/identity/conditionalAccess/policies` |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `245861a9675a16dce5f1abe4ff7516a58c3f8e75b6739fdbeec70b70069ae45c`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'Policy.Read.All','SharePointTenantSettings.Read.All' -NoWelcome
pwsh -NoProfile -File solutions/inactivity-timeout-enforcement/Invoke-InactivityTimeoutAudit.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Session Security Configurator (Audit)](/solutions/session-security-configurator/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
