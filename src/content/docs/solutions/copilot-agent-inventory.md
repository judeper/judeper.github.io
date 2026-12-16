---
title: Copilot Agent Inventory
description: Read-only inventory of Power Platform environments, Microsoft Entra application registrations (single vs. multi-tenant and agent-named), and service principals.
page_kind: guide
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-16"
surfaces:
  - copilot-studio-agents
  - microsoft-agent-365
azure_dependency: saas-only
necessity: optional-pattern
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: false
---

> **Validation badge:** `Lab-tested (baseline executed 2026-12-15; upgraded to full @odata.nextLink pagination on 2026-12-16; no compliance determination)`

## What This Solution Does

`solutions/copilot-agent-inventory/Invoke-CopilotAgentInventory.ps1` builds a unified, **read-only** inventory snapshot across Power Platform and Microsoft Entra ID using Schema v2.0 pagination and retry helpers from `TrailwrightEvidence.psm1`:

1. **Power Platform environments** via the Business Application Platform (BAP) Admin REST API (`https://api.bap.microsoft.com/.../scopes/admin/environments?api-version=2023-06-01`) with automatic `nextLink` pagination and `Retry-After` backoff using a process-scoped `Az.Accounts` bearer token.
2. **Microsoft Entra application registrations** via Graph `v1.0` (`/applications?$select=id,displayName,signInAudience,createdDateTime&$top=100`) paged automatically across `@odata.nextLink` via `Invoke-TrailwrightGraphPagedRequest`, breaking out multi-tenant apps (`MultipleOrgs`/`Personal`) and agent/Copilot/bot-named registrations.
3. **Enterprise service principals** via Graph `v1.0` (`/servicePrincipals?$select=id,displayName,servicePrincipalType&$top=100`) paged automatically across `@odata.nextLink` up to `-MaxPages` (default `50`), setting `coverage_status` to `complete` only when all pages drain and `partial` if capped or truncated.

No applications, service principals, or environments are modified, and no compliance determination is made.

## Observed Synthetic GA Lab Results (2026-12-15 Baseline)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` (`Az.Accounts 5.3.3`, `Microsoft.Graph.Authentication 2.37.0`) reusing process-scoped device-code sessions. *(Note: The 2026-12-15 baseline run below predated the 2026-12-16 `@odata.nextLink` pagination upgrade; service principals hit the 100-item single-page cap and represent a `partial` baseline snapshot.)*

| Check | Observed | Source |
|---|---|---|
| `PowerPlatformEnvironments` | `11` | Power Platform BAP Admin REST API |
| `EntraApplicationRegistrations` | `16` (Multi-tenant: `0`; Agent/Copilot-named: `11`) | Graph v1.0 `/applications` |
| `EntraServicePrincipalsSampled` | `100` *(single-page cap reached in 2026-12-15 baseline; total tenant count unknown until re-run with v2.0 paginated collector)* | Graph v1.0 `/servicePrincipals` |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `e2dadb807434f1fc4353a78fb5e51987c626044246516800b81adf268a4babc6`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
# 1. Connect process-scoped Graph and Az/BAP sessions via device code
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'Application.Read.All','Directory.Read.All' -NoWelcome
Connect-AzAccount -UseDeviceAuthentication -Scope Process -SkipContextPopulation

# 2. Run read-only paginated snapshot (or pass -DryRun for an offline synthetic self-test)
pwsh -NoProfile -File solutions/copilot-agent-inventory/Invoke-CopilotAgentInventory.ps1 -OutputRoot .\evidence -MaxPages 50
```

## Operational Notes & Boundaries

- **Enterprise pagination & coverage honesty:** `Invoke-CopilotAgentInventory.ps1` now follows `@odata.nextLink` on `/applications`, `/servicePrincipals`, and Power Platform BAP environments with `Retry-After` exponential backoff. If `-MaxPages` is reached before `nextLink` drains, the Schema v2.0 manifest automatically marks `coverage_status: partial` and records `truncated: true`.
- **Related guidance:** [Pagination & Local Drift-Diff Guide](/solutions/drift-diff-and-pagination/) · [Microsoft Agent 365 Governance](/agents/agent-365-governance/) · [Agents Pillar 2: Management](/agents/pillar-2-management/)

## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and Schema v2.0 `coverage_status` metadata (`TrailwrightEvidence.psm1`).
- **What this does not prove:** Complete tenant-wide coverage if `coverage_status` is `partial` (for example, when `-MaxPages` is reached or permissions restrict visibility), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
