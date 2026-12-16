---
title: Session Security Configurator (Audit)
description: Read-only Microsoft Graph v1.0 auditor for Entra ID Conditional Access session controls including sign-in frequency, persistent browser, and app-enforced restrictions.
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

> **Validation badge:** `Lab-tested (executed 2026-12-15; observed live-ga-tenant-session-security-controls-audit; no compliance determination)`

## What This Solution Does

`solutions/session-security-configurator/Invoke-SessionSecurityAudit.ps1` audits Microsoft Entra ID Conditional Access policies (`/identity/conditionalAccess/policies`) in **read-only mode** to summarize configured session controls: sign-in frequency, persistent browser mode, application-enforced restrictions, and Cloud App Security (Defender for Cloud Apps) session controls. Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-15)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` (`Microsoft.Graph.Authentication 2.37.0`):

| Check | Observed | Source |
|---|---|---|
| `TotalConditionalAccessPolicies` | `6` | Graph v1.0 `/identity/conditionalAccess/policies` |
| `PoliciesWithSessionControls` | `1` (`SignInFrequency: 1; PersistentBrowser: 0`) | Enabled/report-only CA policies with `sessionControls` |
| `AppEnforcedOrCasPolicies` | `0` | `applicationEnforcedRestrictions` or `cloudAppSecurity` |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `56486fe1e9b76fb104bc5b44abce9591a65593c0ece42eb6ae9ff83c89476289`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'Policy.Read.All' -NoWelcome
pwsh -NoProfile -File solutions/session-security-configurator/Invoke-SessionSecurityAudit.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Conditional Access Automation](/solutions/conditional-access-automation/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
