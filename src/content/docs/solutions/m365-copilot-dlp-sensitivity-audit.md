---
title: Microsoft 365 Copilot DLP & Sensitivity Audit
description: Read-only Microsoft Purview IPPSSession auditor for sensitivity labels, published label policies, and Purview DLP policies including Copilot location posture.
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

> **Validation badge:** `Lab-tested (executed 2026-12-15; observed live-ga-tenant-purview-labels-and-dlp-posture; no compliance determination)`

## What This Solution Does

`solutions/m365-copilot-dlp-sensitivity-audit/Invoke-CopilotDlpSensitivityAudit.ps1` replaces retired offline legacy DLP/label stubs with a live, **read-only** Microsoft Purview Security & Compliance PowerShell (`Connect-IPPSSession`) snapshot:

1. **Sensitivity labels** via `Get-Label` (name, priority, enabled/disabled state, content type, encryption indicator).
2. **Published sensitivity label policies** via `Get-LabelPolicy` (policy name, enabled state, label count).
3. **Purview DLP policies** via `Get-DlpCompliancePolicy` (mode: `Enable` vs. simulation/test, workload scope, and whether `CopilotLocation` is configured).

No labels or DLP policies are modified, and no compliance determination is made.

## Observed Synthetic GA Lab Results (2026-12-15)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` (`ExchangeOnlineManagement 3.10.1`) using `Connect-IPPSSession -DisableWAM -CommandName ...`:

| Check | Observed | Source |
|---|---|---|
| `SensitivityLabels` | `16` | IPPSSession `Get-Label` |
| `PublishedLabelPolicies` | `5` | IPPSSession `Get-LabelPolicy` |
| `PurviewDlpPolicies` | `7` (`Enable`: `6`; Simulation/Test: `1`; `CopilotLocation`: `0`) | IPPSSession `Get-DlpCompliancePolicy` |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `532fbdeeebcbee9b359bd783919c91f6723fe891a4f278ed62e6496bca23e3a6`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
# 1. Connect read-only Purview IPPSSession (-DisableWAM prevents unintended corporate sign-in on Entra-joined Windows)
Connect-IPPSSession -DisableWAM -ShowBanner:$false -CommandName Get-Label,Get-LabelPolicy,Get-DlpCompliancePolicy

# 2. Run read-only snapshot (or pass -DryRun for an offline synthetic self-test)
pwsh -NoProfile -File solutions/m365-copilot-dlp-sensitivity-audit/Invoke-CopilotDlpSensitivityAudit.ps1 -OutputRoot .\evidence
```

## Operational Notes & Boundaries

- **Known Microsoft Purview DLP boundaries:** Purview DLP for Microsoft 365 Copilot location does not scan files uploaded directly into prompts, and external-email grounding blocks are not supported for Microsoft 365 Copilot Cowork.
- **`ExchangeOnlineManagement 3.10.1` note:** `Connect-IPPSSession` omits `-Device` outside Cloud Shell; pass `-DisableWAM` with `-UserPrincipalName` on Corp-joined Windows workstations so Windows WAM does not silently sign in with a corporate identity.
- **Related guidance:** [Copilot Cowork DLP Direct-Upload Limitation](/workplace/cowork-dlp-direct-upload-limitation/) · [Copilot Cowork Governance Delta](/workplace/cowork-governance-delta/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
