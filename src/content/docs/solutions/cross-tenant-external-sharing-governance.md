---
title: Cross-Tenant External Sharing Governance
description: Read-only Microsoft Graph v1.0 auditor for Entra ID cross-tenant access policies and SharePoint Online tenant external sharing posture.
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

> **Validation badge:** `Lab-tested (executed 2026-12-15; observed live-ga-tenant-cross-tenant-external-sharing-audit; no compliance determination)`

## What This Solution Does

`solutions/cross-tenant-external-sharing-governance/Invoke-CrossTenantExternalSharingAudit.ps1` inspects Microsoft Entra ID cross-tenant default and partner override policies (`/policies/crossTenantAccessPolicy/default` and `/partners`) alongside SharePoint Online tenant sharing capability (`/admin/sharepoint/settings`). Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-15)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` (`Microsoft.Graph.Authentication 2.37.0`):

| Check | Observed | Source |
|---|---|---|
| `CrossTenantPartnerOverrides` | `0` | Graph v1.0 `/policies/crossTenantAccessPolicy/partners` |
| `CrossTenantDefaultPolicyObserved` | `True` | Graph v1.0 `/policies/crossTenantAccessPolicy/default` |
| `SharePointSharingCapability` | `externalUserAndGuestSharing` | Graph v1.0 `/admin/sharepoint/settings` |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `3a60af0a38662b1953dbc2742b0624b8bb5fe131ad36462326c6f68ee45247a1`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'Policy.Read.All','SharePointTenantSettings.Read.All' -NoWelcome
pwsh -NoProfile -File solutions/cross-tenant-external-sharing-governance/Invoke-CrossTenantExternalSharingAudit.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Solutions Hub](/solutions/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
