---
title: Microsoft 365 Copilot License & Access Audit
description: Read-only Microsoft Graph v1.0 collector for subscribed SKUs, licensed/disabled user counts (zero PII), and Microsoft Entra ID Governance access-review definitions.
page_kind: guide
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-15"
surfaces:
  - microsoft-365-copilot
  - microsoft-365-copilot-cowork
azure_dependency: saas-only
necessity: optional-pattern
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: false
---

> **Validation badge:** `Lab-tested (executed 2026-12-15; observed live-ga-tenant-copilot-license-and-access-review-audit; no compliance determination)`

## What This Solution Does

`solutions/m365-copilot-license-access-audit/Invoke-CopilotLicenseAccessAudit.ps1` replaces retired offline legacy license and access-review stubs with a live, **read-only** Microsoft Graph `v1.0` snapshot:

1. **Subscribed SKU inventory** (`/subscribedSkus`): SKU part numbers, capability status, enabled vs. consumed counts.
2. **Aggregate licensed user counts** (`/users?$select=id,accountEnabled,assignedLicenses&$top=100`): counts licensed users, unlicensed users, and disabled accounts still holding active licenses — persisting **aggregate counts only** (zero UPNs or display names).
3. **Entra ID Governance access-review definitions** (`/identityGovernance/accessReviews/definitions?$top=50`): counts configured access reviews and gracefully records permission or Entra ID Governance P2 licensing boundaries when `AccessReview.Read.All` is unavailable.

No licenses or user accounts are modified, and no compliance determination is made.

## Observed Synthetic GA Lab Results (2026-12-15)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` (`Microsoft.Graph.Authentication 2.37.0`) reusing a process-scoped device-code Graph session:

| Check | Observed | Source |
|---|---|---|
| `SubscribedSkuCount` | `20` | Graph v1.0 `/subscribedSkus` |
| `LicensedUsersSampled` | `50/75` (Disabled users holding licenses: `0`) | Graph v1.0 `/users` (`$top=100`; aggregate counts only) |
| `EntraAccessReviewDefinitions` | `0` (`observed`) | Graph v1.0 `/identityGovernance/accessReviews/definitions` |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `6b4cd7bd5a27caab82df9b5cd95977252d9fd04533b3a22bdfc55182aaae881d`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
# 1. Connect process-scoped read-only Graph session (add AccessReview.Read.All if Entra ID Governance is licensed)
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'Organization.Read.All','User.Read.All','AccessReview.Read.All' -NoWelcome

# 2. Run read-only snapshot (or pass -DryRun for an offline synthetic self-test)
pwsh -NoProfile -File solutions/m365-copilot-license-access-audit/Invoke-CopilotLicenseAccessAudit.ps1 -OutputRoot .\evidence
```

## Operational Notes & Boundaries

- **Least-privilege scope fallback:** If your Graph token does not hold `AccessReview.Read.All` or the tenant lacks Entra ID Governance P2, the script records the exact `Forbidden` boundary without failing the SKU and licensed-user snapshot.
- **Related guidance:** [Workplace Pillar 1: Readiness](/workplace/pillar-1-readiness/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
