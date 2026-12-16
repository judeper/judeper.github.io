---
title: File Upload Security Audit
description: Read-only SharePoint sharing/unmanaged-sync and Intune MAM policy auditor for file-upload guardrails.
page_kind: guide
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-16"
surfaces:
  - microsoft-365-copilot
  - microsoft-365-copilot-cowork
  - copilot-studio-agents
azure_dependency: saas-only
necessity: optional-pattern
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: false
---

> **Validation badge:** `Lab-tested (executed 2026-12-16; observed live-ga-tenant-file-upload-security-audit; no compliance determination)`

## What This Solution Does

`solutions/file-upload-security/Invoke-FileUploadSecurityAudit.ps1` (Wave 3.4) is a hardened **read-only** PowerShell 7 collector: Read-only SharePoint sharing/unmanaged-sync and Intune MAM policy auditor for file-upload guardrails. Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-16)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` using process-scoped read-only sessions:

| Check | Observed | Source / Notes |
|---|---|---|
| `SharePointSharingAndSync` | `externalUserAndGuestSharing` | UnmanagedSyncRestricted: False (Graph v1.0 /admin/sharepoint/settings) |
| `IntuneMamPolicies` | `0` | Graph v1.0 /deviceAppManagement/managedAppPolicies (observed) |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `511a322247d4d3dc52553583e7b2019bf3deb6286e05194e77610c4d29da854f`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'SharePointTenantSettings.Read.All','DeviceManagementApps.Read.All' -NoWelcome
pwsh -NoProfile -File solutions/file-upload-security/Invoke-FileUploadSecurityAudit.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Solutions Hub](/solutions/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
