---
title: Conditional Access Automation
description: Read-only Microsoft Graph v1.0 exporter and baseline posture summary for Microsoft Entra ID Conditional Access policies covering Copilot and agent workloads.
page_kind: guide
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-15"
surfaces:
  - microsoft-365-copilot
  - microsoft-365-copilot-cowork
  - copilot-studio-agents
  - microsoft-agent-365
azure_dependency: saas-only
necessity: optional-pattern
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: false
---

> **Validation badge:** `Lab-tested (executed 2026-12-15; observed live-ga-tenant-conditional-access-baseline-export; no compliance determination)`

## What This Solution Does

`solutions/conditional-access-automation/Invoke-ConditionalAccessAudit.ps1` queries Microsoft Graph `v1.0` (`/identity/conditionalAccess/policies`) in **read-only** mode (`Policy.Read.All`) to snapshot:

- Total Conditional Access policies and state distribution (`enabled`, `enabledForReportingButNotEnforced`, `disabled`)
- Policies targeting legacy authentication client app types (`exchangeActiveSync` / `other`) with a block control
- Policies requiring multifactor authentication (`mfa`) or an Authentication Strength grant control

All tenant GUIDs, domains, and UPNs are deterministically redacted into `sanitized-output.json` alongside `summary.csv` and `manifest.sha256.json`. No policy mutations are performed and no compliance determination is made.

## Observed Synthetic GA Lab Results (2026-12-15)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` (`Microsoft.Graph.Authentication 2.37.0`) using `-UseDeviceCode -ContextScope Process`:

| Check | Observed | Source |
|---|---|---|
| `TotalConditionalAccessPolicies` | `6` | Graph v1.0 `/identity/conditionalAccess/policies` |
| `EnabledPolicies` | `6` (Report-only: `0`; Disabled: `0`) | Policy `state` field |
| `LegacyAuthBlockPolicies` | `0` | Policies blocking `exchangeActiveSync`/`other` `clientAppTypes` |
| `MfaOrAuthStrengthPolicies` | `5` | Policies requiring `mfa` or `authenticationStrength` |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `eb1906b9daf80a0f6f03cddd7def3758ea58c3ae07b2dfab4cb3219db497ea0a`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
# 1. Connect read-only Microsoft Graph session (process-scoped device code avoids WAM hijack)
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'Policy.Read.All' -NoWelcome

# 2. Run read-only snapshot (or pass -DryRun for an offline synthetic self-test)
pwsh -NoProfile -File solutions/conditional-access-automation/Invoke-ConditionalAccessAudit.ps1 -OutputRoot .\evidence
```

## Operational Notes & Boundaries

- **Baseline visibility, not enforcement:** Detecting `0` legacy-auth block policies in the lab snapshot is an expected operational observation illustrating why periodic read-only drift checks are useful before tightening policies via change control.
- **Emergency access exclusions:** Always verify break-glass / emergency access account exclusions before deploying or modifying Conditional Access policies.
- **Related guidance:** [Agents Pillar 1: Security](/agents/pillar-1-security/) · [Workplace Pillar 2: Security](/workplace/pillar-2-security/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
