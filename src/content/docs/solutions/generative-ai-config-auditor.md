---
title: Generative AI Config Auditor
description: Read-only Power Platform Managed Environment, DLP, and Copilot/AI subscribed SKU posture auditor.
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

> **Validation badge:** `Lab-tested (executed 2026-12-16; observed live-ga-tenant-generative-ai-config-audit; no compliance determination)`

## What This Solution Does

`solutions/generative-ai-config-auditor/Invoke-GenerativeAiConfigAudit.ps1` (Wave 3.4) is a hardened **read-only** PowerShell 7 collector: Read-only Power Platform Managed Environment, DLP, and Copilot/AI subscribed SKU posture auditor. Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-16)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` using process-scoped read-only sessions:

| Check | Observed | Source / Notes |
|---|---|---|
| `ManagedEnvironmentCoverage` | `4/11` | Power Platform BAP REST (DLP policies: 1) |
| `AiAndCopilotSkus` | `3/20` | Graph v1.0 /subscribedSkus matching Copilot/AI/Studio |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `3869ff1a89e2fa9b7b4829da4629ddf1e017074c09e4be4940440f3505d89dd7`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'Organization.Read.All' -NoWelcome; Connect-AzAccount -UseDeviceAuthentication -Scope Process -SkipContextPopulation
pwsh -NoProfile -File solutions/generative-ai-config-auditor/Invoke-GenerativeAiConfigAudit.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Solutions Hub](/solutions/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
