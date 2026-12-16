---
title: Agent Observability Foundation
description: Read-only Exchange Online unified audit, Purview custom audit retention, and Graph service-announcement observability checker.
page_kind: guide
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-16"
surfaces:
  - microsoft-365-copilot
  - copilot-studio-agents
  - microsoft-agent-365
azure_dependency: saas-only
necessity: optional-pattern
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: false
---

> **Validation badge:** `Lab-tested (executed 2026-12-16; observed live-ga-tenant-agent-observability-foundation-audit; no compliance determination)`

## What This Solution Does

`solutions/agent-observability-foundation/Invoke-AgentObservabilityFoundationAudit.ps1` (Wave 3.6) is a hardened **read-only** PowerShell 7 collector: Read-only Exchange Online unified audit, Purview custom audit retention, and Graph service-announcement observability checker. Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-16)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` using process-scoped read-only sessions:

| Check | Observed | Source / Notes |
|---|---|---|
| `UnifiedAuditAndRetention` | `True (2 custom policies)` | EXO Get-AdminAuditLogConfig + Purview Get-UnifiedAuditLogRetentionPolicy |
| `GraphServiceAnnouncements` | `True` | Graph v1.0 /admin/serviceAnnouncement/messages |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `e4714c0516d577ac9541a0203c991a76991eaded5201531554fbdcf493a1b351`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'ServiceMessage.Read.All' -NoWelcome; Connect-ExchangeOnline -Device; Connect-IPPSSession -DisableWAM
pwsh -NoProfile -File solutions/agent-observability-foundation/Invoke-AgentObservabilityFoundationAudit.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Solutions Hub](/solutions/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
