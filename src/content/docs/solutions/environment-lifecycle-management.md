---
title: Environment Lifecycle Management Audit
description: Read-only Power Platform BAP Admin REST auditor for environment SKU distribution, Managed Environment activation ratio, security-group scoping, and region sprawl.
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

> **Validation badge:** `Lab-tested (executed 2026-12-15; observed live-ga-tenant-power-platform-environment-lifecycle-audit; no compliance determination)`

## What This Solution Does

`solutions/environment-lifecycle-management/Invoke-EnvironmentLifecycleAudit.ps1` performs a **read-only** Power Platform environment lifecycle posture audit via the native BAP Admin REST API (`https://api.bap.microsoft.com/providers/Microsoft.BusinessAppPlatform/scopes/admin/environments?api-version=2023-06-01`):

1. **Environment SKU distribution** across `Default`, `Production`, `Sandbox`, `Developer`, and `Trial` environments.
2. **Managed Environment activation ratio** (`protectionLevel = Standard`) vs. unmanaged environments.
3. **Security-group scoping** (`linkedEnvironmentMetadata.securityGroupId`) and **geographic region count** to identify sprawl.

No environments are created, modified, or deleted, and no compliance determination is made.

## Observed Synthetic GA Lab Results (2026-12-15)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` (`Az.Accounts 5.3.3`) reusing a process-scoped device-code Az/BAP session:

| Check | Observed | Source |
|---|---|---|
| `TotalPowerPlatformEnvironments` | `11` (`Sandbox=6`, `Developer=3`, `Default=1`, `Production=1`) | Power Platform BAP Admin REST API |
| `ManagedEnvironmentRatio` | `4/11` (Unmanaged environments: `7`) | `governanceConfiguration.protectionLevel` |
| `SecurityGroupScopedEnvironments` | `1/11` (Regions observed: `1`) | `linkedEnvironmentMetadata.securityGroupId` |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `1832bbdc24a56bdfbbd74187b01138d42797f464c0f7e4335107926153e3984e`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
# 1. Connect process-scoped Az/BAP session via device code
Connect-AzAccount -UseDeviceAuthentication -Scope Process -SkipContextPopulation

# 2. Run read-only snapshot (or pass -DryRun for an offline synthetic self-test)
pwsh -NoProfile -File solutions/environment-lifecycle-management/Invoke-EnvironmentLifecycleAudit.ps1 -OutputRoot .\evidence
```

## Operational Notes & Boundaries

- **Native PowerShell 7 execution:** Uses `Az.Accounts` + BAP REST API directly rather than the legacy Windows PowerShell 5.1 PowerApps administration module.
- **Related guidance:** [Agents Pillar 2: Management](/agents/pillar-2-management/) · [Agents Pillar 4: Governance](/agents/pillar-4-governance/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
