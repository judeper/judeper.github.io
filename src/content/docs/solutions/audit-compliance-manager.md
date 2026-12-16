---
title: Audit Compliance Manager
description: Read-only PowerShell validator for Exchange Online unified audit log ingestion, Purview custom audit retention policies, and Power Platform Managed Environment posture.
page_kind: guide
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-15"
surfaces:
  - copilot-studio-agents
  - microsoft-agent-365
  - microsoft-365-copilot
azure_dependency: saas-only
necessity: optional-pattern
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: false
---

> **Validation badge:** `Lab-tested (executed 2026-12-15; observed live-ga-tenant-audit-and-pp-read-only-check; no compliance determination)`

## What This Solution Does

`solutions/audit-compliance-manager/Invoke-AuditComplianceCheck.ps1` performs a **read-only** snapshot of three foundational audit surfaces across Microsoft 365 and Power Platform:

1. **Exchange Online unified audit & mailbox audit posture** via `Get-AdminAuditLogConfig` and `Get-OrganizationConfig` (specifically queried through Exchange Online PowerShell rather than IPPSSession so `UnifiedAuditLogIngestionEnabled` is read accurately).
2. **Microsoft Purview custom audit retention policies** via `Get-UnifiedAuditLogRetentionPolicy`.
3. **Power Platform Managed Environment coverage** via the Business Application Platform (BAP) Admin REST API (`https://api.bap.microsoft.com/providers/Microsoft.BusinessAppPlatform/scopes/admin/environments?api-version=2023-06-01`) using a process-scoped `Az.Accounts` bearer token — avoiding legacy Windows PowerShell 5.1 PowerApps modules on PowerShell 7.

It writes raw JSON, PII/GUID-sanitized JSON, a summary CSV, and a SHA-256 manifest using the shared helper `solutions/_common/TrailwrightEvidence.psm1`. It makes **no tenant writes** and makes **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-15)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` (`ExchangeOnlineManagement 3.10.1`, `Az.Accounts 5.3.3`) using process-scoped device-code authentication (`-Device` / `-DisableWAM`):

| Check | Observed | Source |
|---|---|---|
| `UnifiedAuditLogIngestionEnabled` | `True` | Exchange Online `Get-AdminAuditLogConfig` |
| `OrgAuditDisabled` | `False` | Exchange Online `Get-OrganizationConfig` (`False` = mailbox auditing active by default) |
| `CustomAuditRetentionPolicies` | `2` (`TenYears` policies observed: `0`) | Purview IPPSSession `Get-UnifiedAuditLogRetentionPolicy` |
| `PowerPlatformManagedEnvironments` | `4/11` | Power Platform BAP Admin REST API |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `c3c4d6d9b10e7638ad28f5c3269f0c055b74024d7e8dd926a1de47caa0f0a155`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
# 1. Connect read-only sessions (device code recommended on Entra-joined Windows workstations)
Connect-ExchangeOnline -Device -ShowBanner:$false
Connect-IPPSSession -DisableWAM -ShowBanner:$false -CommandName Get-UnifiedAuditLogRetentionPolicy
Connect-AzAccount -UseDeviceAuthentication -Scope Process -SkipContextPopulation

# 2. Run read-only snapshot (or pass -DryRun for an offline synthetic self-test)
pwsh -NoProfile -File solutions/audit-compliance-manager/Invoke-AuditComplianceCheck.ps1 -OutputRoot .\evidence
```

## Operational Notes & Boundaries

- **EXO vs. IPPS cmdlet shadowing:** Always connect `Connect-IPPSSession` with `-CommandName` limited to Purview cmdlets so IPPS does not shadow Exchange Online's `Get-AdminAuditLogConfig` (which can otherwise report `UnifiedAuditLogIngestionEnabled = False`).
- **Non-user audit retention limit:** Microsoft Purview custom audit retention policies govern supported audit record types subject to licensing; non-user records remain subject to Microsoft's documented retention boundaries.
- **Related guidance:** [Purview Audit Retention](/foundation/controls/purview-audit-retention/) · [Agents Pillar 3: Reporting](/agents/pillar-3-reporting/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
