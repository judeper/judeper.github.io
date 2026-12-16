---
title: Copilot Agent Inventory
description: Read-only inventory of Power Platform environments, Microsoft Entra application registrations (single vs. multi-tenant and agent-named), and service principals.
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

> **Validation badge:** `Lab-tested (executed 2026-12-15; observed live-ga-tenant-copilot-agent-and-entra-app-inventory; no compliance determination)`

## What This Solution Does

`solutions/copilot-agent-inventory/Invoke-CopilotAgentInventory.ps1` builds a unified, **read-only** inventory snapshot across Power Platform and Microsoft Entra ID:

1. **Power Platform environments** via the Business Application Platform (BAP) Admin REST API (`https://api.bap.microsoft.com/.../scopes/admin/environments?api-version=2023-06-01`) using a process-scoped `Az.Accounts` bearer token.
2. **Microsoft Entra application registrations** via Graph `v1.0` (`/applications?$select=id,displayName,signInAudience,createdDateTime&$top=100`), breaking out multi-tenant apps (`MultipleOrgs`/`Personal`) and agent/Copilot/bot-named registrations.
3. **Enterprise service principals** via Graph `v1.0` (`/servicePrincipals?$select=id,displayName,servicePrincipalType&$top=100`).

No applications, service principals, or environments are modified, and no compliance determination is made.

## Observed Synthetic GA Lab Results (2026-12-15)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` (`Az.Accounts 5.3.3`, `Microsoft.Graph.Authentication 2.37.0`) reusing process-scoped device-code sessions:

| Check | Observed | Source |
|---|---|---|
| `PowerPlatformEnvironments` | `11` | Power Platform BAP Admin REST API |
| `EntraApplicationRegistrations` | `16` (Multi-tenant: `0`; Agent/Copilot-named: `11`) | Graph v1.0 `/applications` (`$top=100`) |
| `EntraServicePrincipalsSampled` | `100` | Graph v1.0 `/servicePrincipals` (`$top=100`) |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `e2dadb807434f1fc4353a78fb5e51987c626044246516800b81adf268a4babc6`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
# 1. Connect process-scoped Graph and Az/BAP sessions via device code
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'Application.Read.All','Directory.Read.All' -NoWelcome
Connect-AzAccount -UseDeviceAuthentication -Scope Process -SkipContextPopulation

# 2. Run read-only snapshot (or pass -DryRun for an offline synthetic self-test)
pwsh -NoProfile -File solutions/copilot-agent-inventory/Invoke-CopilotAgentInventory.ps1 -OutputRoot .\evidence
```

## Operational Notes & Boundaries

- **Pagination awareness:** Both `/applications` and `/servicePrincipals` use `$top=100` for fast baseline sampling; large enterprise tenants with more than 100 entries should page via `@odata.nextLink`.
- **Related guidance:** [Microsoft Agent 365 Governance](/agents/agent-365-governance/) · [Agents Pillar 2: Management](/agents/pillar-2-management/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
