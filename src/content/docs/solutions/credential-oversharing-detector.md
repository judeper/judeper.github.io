---
title: Credential Oversharing Detector
description: Read-only Microsoft Graph v1.0 auditor for Entra application client secrets and certificates, flagging expired credentials, multi-secret sprawl, and long-lived (>365-day) secrets.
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

> **Validation badge:** `Lab-tested (executed 2026-12-15; observed live-ga-tenant-credential-oversharing-and-expiry-audit; no compliance determination)`

## What This Solution Does

`solutions/credential-oversharing-detector/Invoke-CredentialOversharingAudit.ps1` audits Microsoft Entra application registrations (`/applications?$select=id,displayName,passwordCredentials,keyCredentials&$top=100`) to detect expired credentials, applications holding multiple active client secrets, and long-lived credentials exceeding 365 days. Never reads or logs secret values, makes **no tenant writes**, and makes **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-15)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` (`Microsoft.Graph.Authentication 2.37.0`):

| Check | Observed | Source |
|---|---|---|
| `ApplicationsAudited` | `16` | Graph v1.0 `/applications` (`$top=100`) |
| `AppsWithClientSecrets` | `1` (`Multi-secret apps: 0; Long-lived (>365d): 1`) | Password credentials metadata |
| `ExpiredCredentials` | `2` | Password + key credentials past `endDateTime` |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `5f022a9a33205fd5c56ec40987d7233678560f3a17193c2449e822fbfc96eda6`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'Application.Read.All' -NoWelcome
pwsh -NoProfile -File solutions/credential-oversharing-detector/Invoke-CredentialOversharingAudit.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Agent Access Monitor](/solutions/agent-access-monitor/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
