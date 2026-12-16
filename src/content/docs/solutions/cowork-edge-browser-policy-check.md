---
title: Cowork Edge Browser Policy Check
description: Read-only Microsoft Graph v1.0 verifier for Intune device configuration profiles and App Protection (MAM) policies governing Microsoft Edge for Business and Copilot Cowork.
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

> **Validation badge:** `Lab-tested (executed 2026-12-15; observed live-ga-tenant-cowork-edge-browser-policy-check; no compliance determination)`

## What This Solution Does

`solutions/cowork-edge-browser-policy-check/Invoke-CoworkEdgeBrowserPolicyCheck.ps1` provides a **read-only** Microsoft Graph `v1.0` check for browser-governance policies supporting Microsoft Edge for Business and Microsoft 365 Copilot Cowork:

1. **Intune device configuration profiles** (`/deviceManagement/deviceConfigurations?$top=100`): counts total profiles and flags profiles named for Edge, Browser, Cowork, or Copilot.
2. **Intune App Protection (MAM) policies** (`/deviceAppManagement/managedAppPolicies?$top=100`): counts managed app protection policies.
3. **Graceful scope/license reporting:** Explicitly distinguishes between an observed zero-policy posture and a missing Intune scope (`DeviceManagementConfiguration.Read.All` / `DeviceManagementApps.Read.All`) or unlicensed Intune tenant.

No Intune or Edge policies are modified, and no compliance determination is made.

## Observed Synthetic GA Lab Results (2026-12-15)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` (`Microsoft.Graph.Authentication 2.37.0`) reusing a process-scoped device-code Graph session:

| Check | Observed | Source |
|---|---|---|
| `DeviceConfigurationProfiles` | `1` (`Edge/Cowork-named: 0`; `observed`) | Graph v1.0 `/deviceManagement/deviceConfigurations` |
| `AppProtectionMamPolicies` | `0` (`observed`) | Graph v1.0 `/deviceAppManagement/managedAppPolicies` |
| `IntunePolicyQueryStatus` | `observed` | Graph v1.0 `deviceManagement` & `deviceAppManagement` |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `603b3942e934c1357820e1ad4854e123662db90e547c2e90a36482d8517ff689`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
# 1. Connect process-scoped Graph session with Intune read-only scopes
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'DeviceManagementConfiguration.Read.All','DeviceManagementApps.Read.All' -NoWelcome

# 2. Run read-only snapshot (or pass -DryRun for an offline synthetic self-test)
pwsh -NoProfile -File solutions/cowork-edge-browser-policy-check/Invoke-CoworkEdgeBrowserPolicyCheck.ps1 -OutputRoot .\evidence
```

## Operational Notes & Boundaries

- **Transparent scope reporting:** Because browser governance requires explicit Intune Graph scopes (`DeviceManagementConfiguration.Read.All`, `DeviceManagementApps.Read.All`) and Intune licensing, the script explicitly reports `scope-or-license-bounded` rather than misreporting `0` policies as a clean state.
- **Related guidance:** [Cowork Edge Browser Controls](/workplace/pillar-2-security/cowork-edge-browser-controls/) · [Copilot Cowork Governance Delta](/workplace/cowork-governance-delta/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
