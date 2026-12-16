---
title: Microsoft 365 Copilot Readiness Audit
description: Read-only Microsoft Graph v1.0 collector for subscribed SKUs, SharePoint tenant sharing posture, and site inventory sampling.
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

> **Validation badge:** `Lab-tested (executed 2026-12-15; observed live-ga-tenant-m365-copilot-readiness-and-sharepoint-posture; no compliance determination)`

## What This Solution Does

`solutions/m365-copilot-readiness-audit/Invoke-CopilotReadinessAudit.ps1` replaces retired offline legacy readiness stubs with a live, **read-only** Microsoft Graph `v1.0` collector covering:

1. **Subscribed SKU inventory** (`/subscribedSkus`) and filtering for common Microsoft 365 / Copilot SKU families.
2. **SharePoint tenant sharing posture** (`/admin/sharepoint/settings`): external sharing capability, external resharing, legacy auth protocols, and Loop status.
3. **SharePoint site sampling** (`/sites?search=*&$top=50`) for baseline oversharing review triage.

No site permissions or tenant settings are modified, and no compliance determination is made.

## Observed Synthetic GA Lab Results (2026-12-15)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` (`Microsoft.Graph.Authentication 2.37.0`) using `-UseDeviceCode -ContextScope Process`:

| Check | Observed | Source |
|---|---|---|
| `SubscribedSkuCount` | `20` | Graph v1.0 `/subscribedSkus` |
| `RelevantSkusObserved` | `0` | Regex filter (`COPILOT\|M365_F\|SPE_E5\|ENTERPRISEPACK`) — synthetic demo tenant SKU part numbers differed from standard enterprise SKU strings |
| `SharePointSharingCapability` | `externalUserAndGuestSharing` | Graph v1.0 `/admin/sharepoint/settings` |
| `SharePointSitesSampled` | `0` | Graph v1.0 `/sites?search=*` (`$top=50`) under delegated lab session |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `6f459a67b9c25af90a2f9f0f8bb7c5b5197c47998103b71d541cc4a951f4e760`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
# 1. Connect read-only Microsoft Graph session
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'Organization.Read.All','Sites.Read.All','SharePointTenantSettings.Read.All' -NoWelcome

# 2. Run read-only snapshot (or pass -DryRun for an offline synthetic self-test)
pwsh -NoProfile -File solutions/m365-copilot-readiness-audit/Invoke-CopilotReadinessAudit.ps1 -OutputRoot .\evidence
```

## Operational Notes & Boundaries

- **Demo vs. production SKU strings:** Inspect `subscribed_sku_count` and full `subscribedSkus` in your tenant when mapping custom, trial, or developer SKU part numbers.
- **Oversharing governance:** Tenant-level SharePoint settings (`/admin/sharepoint/settings`) are a starting baseline; site-level oversharing remediation should be paired with SharePoint Advanced Management (SAM) / Data Access Governance reports.
- **Related guidance:** [Workplace Pillar 1: Readiness](/workplace/pillar-1-readiness/) · [SharePoint Restricted Content Discovery](/workplace/pillar-2-security/sharepoint-restricted-content-discovery/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
