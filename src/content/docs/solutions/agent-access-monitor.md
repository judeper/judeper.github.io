---
title: Agent Access Monitor
description: Read-only inventory of Power Platform environments, Managed Environment protection levels, connector DLP policies, and Microsoft Entra application registrations.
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

> **Validation badge:** `Lab-tested (executed 2026-12-15; observed live-ga-tenant-power-platform-and-agent-access-posture; no compliance determination)`

## What This Solution Does

`solutions/agent-access-monitor/Invoke-AgentAccessMonitor.ps1` collects a **read-only** posture inventory across Power Platform and Microsoft Entra ID:

1. **Power Platform environments** via BAP Admin REST API (`.../scopes/admin/environments?api-version=2023-06-01`): environment SKU, region, Managed Environment (`protectionLevel = Standard`), and security-group scoping.
2. **Power Platform connector DLP policies** via BAP Admin REST API (`.../scopes/admin/apiPolicies?api-version=2021-04-01`): policy count and connector group classification counts (distinct from Microsoft Purview DLP).
3. **Microsoft Entra application registrations** via Graph `v1.0` (`/applications?$select=id,displayName,signInAudience&$top=100`).

No changes are made to environments, policies, or app registrations, and no compliance determination is issued.

## Observed Synthetic GA Lab Results (2026-12-15)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` (`Az.Accounts 5.3.3`, `Microsoft.Graph.Authentication 2.37.0`) using process-scoped device-code authentication:

| Check | Observed | Source |
|---|---|---|
| `PowerPlatformEnvironments` | `11` (Managed: `4`; Security-group scoped: `1`) | Power Platform BAP Admin REST API |
| `PowerPlatformConnectorDlpPolicies` | `1` | Power Platform BAP Admin REST API (`apiPolicies`) |
| `EntraApplicationRegistrations` | `16` | Graph v1.0 `/applications` (`$top=100`) |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `748cef90b86a8e8979f9534f9a4fc984330553411e74eb890daba1c6b808a8a9`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
# 1. Connect process-scoped Graph and Az/BAP sessions via device code
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'Application.Read.All' -NoWelcome
Connect-AzAccount -UseDeviceAuthentication -Scope Process -SkipContextPopulation

# 2. Run read-only snapshot (or pass -DryRun for an offline synthetic self-test)
pwsh -NoProfile -File solutions/agent-access-monitor/Invoke-AgentAccessMonitor.ps1 -OutputRoot .\evidence
```

## Operational Notes & Boundaries

- **Power Platform DLP vs. Purview DLP:** Connector DLP policies returned by BAP `apiPolicies` govern connector data-flow boundaries in Power Platform and Copilot Studio; they are separate from Microsoft Purview DLP policies.
- **Native PowerShell 7 execution:** Using `Az.Accounts` + BAP REST API avoids legacy `Microsoft.PowerApps.Administration.PowerShell` compatibility issues on PowerShell 7.6.
- **Related guidance:** [Agents Pillar 1: Security](/agents/pillar-1-security/) · [Microsoft Agent 365 Governance](/agents/agent-365-governance/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
