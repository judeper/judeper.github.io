---
title: Microsoft 365 Copilot Audit & Retention Check
description: Read-only Exchange Online and Microsoft Purview verifier for unified audit ingestion, 24-hour CopilotInteraction record counts (zero prompt content), and retention policies.
page_kind: guide
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-16"
surfaces:
  - microsoft-365-copilot
  - microsoft-365-copilot-cowork
azure_dependency: saas-only
necessity: optional-pattern
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: false
---

> **Validation badge:** `Lab-tested (executed 2026-12-15; observed live-ga-tenant-copilot-audit-and-retention-verification; no compliance determination)`

## What This Solution Does

`solutions/m365-copilot-audit-retention-check/Invoke-CopilotAuditRetentionCheck.ps1` replaces retired offline legacy audit/retention stubs with a live, **read-only** verification across Exchange Online and Microsoft Purview:

1. **Unified audit log ingestion status** via Exchange Online `Get-AdminAuditLogConfig`.
2. **24-hour `CopilotInteraction` audit ingestion heartbeat** via `Search-UnifiedAuditLog -RecordType CopilotInteraction -ResultSize 100` — collecting **only the bounded count** (zero prompt text, zero response text, zero user identifiers).
3. **Purview audit retention policies** via `Get-UnifiedAuditLogRetentionPolicy` and **Microsoft 365 retention compliance policies** via `Get-RetentionCompliancePolicy`.

No audit or retention policies are modified, and no compliance determination is made.

## Observed Synthetic GA Lab Results (2026-12-15)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` (`ExchangeOnlineManagement 3.10.1`):

| Check | Observed | Source |
|---|---|---|
| `UnifiedAuditLogIngestionEnabled` | `True` | Exchange Online `Get-AdminAuditLogConfig` |
| `CopilotInteractionRecords24h` | `100` returned — **query limit reached** (`-ResultSize 100`); total matching 24-hour records unknown (count only) | Exchange Online `Search-UnifiedAuditLog -RecordType CopilotInteraction` |
| `PurviewAuditRetentionPolicies` | `2` | Purview IPPSSession `Get-UnifiedAuditLogRetentionPolicy` |
| `M365RetentionCompliancePolicies` | `2` | Purview IPPSSession `Get-RetentionCompliancePolicy` |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `f1e89693784e8ed1759954343d72fc4fc10ce7823d2c35aa9e6d52e4ac8062e8`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
# 1. Connect Exchange Online (device code) and scoped Purview IPPSSession (-DisableWAM)
Connect-ExchangeOnline -Device -ShowBanner:$false
Connect-IPPSSession -DisableWAM -ShowBanner:$false -CommandName Get-UnifiedAuditLogRetentionPolicy,Get-RetentionCompliancePolicy

# 2. Run read-only snapshot (or pass -DryRun for an offline synthetic self-test)
pwsh -NoProfile -File solutions/m365-copilot-audit-retention-check/Invoke-CopilotAuditRetentionCheck.ps1 -OutputRoot .\evidence
```

## Operational Notes & Boundaries

- **Prompt privacy by design:** The script discards record payloads and records only the integer count so sensitive prompt/response text never enters governance evidence bundles.
- **Bounded heartbeat, not a full 24-hour count:** `Search-UnifiedAuditLog -ResultSize 100` proves ingestion is active, not total daily volume. When `100` is returned, treat total matching records as unknown (`coverage_status: partial`). For full archival exports, use the Office 365 Management Activity API or Microsoft Graph `auditLogQuery`.
- **Related guidance:** [Purview Audit Retention](/foundation/controls/purview-audit-retention/) · [Workplace Pillar 3: Compliance](/workplace/pillar-3-compliance/)

## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only audit ingestion status, a bounded ingestion heartbeat, and Purview/Microsoft 365 retention policy counts returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 hashes and Schema v2.0 coverage metadata.
- **What this does not prove:** Total 24-hour Copilot interaction volume (bounded by `-ResultSize 100`), prompt/response preservation completeness, eDiscovery exportability, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
