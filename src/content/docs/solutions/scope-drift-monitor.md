---
title: Scope Drift Monitor
description: Read-only Microsoft Graph v1.0 OAuth2 delegated permission grant monitor flagging tenant-wide AllPrincipals consents and high-privilege scopes.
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

> **Validation badge:** `Lab-tested (executed 2026-12-16; observed live-ga-tenant-oauth-scope-drift-monitor; no compliance determination)`

## What This Solution Does

`solutions/scope-drift-monitor/Invoke-ScopeDriftMonitor.ps1` (Wave 3.5) is a hardened **read-only** PowerShell 7 collector: Read-only Microsoft Graph v1.0 OAuth2 delegated permission grant monitor flagging tenant-wide AllPrincipals consents and high-privilege scopes. Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-16)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` using process-scoped read-only sessions:

| Check | Observed | Source / Notes |
|---|---|---|
| `OAuth2PermissionGrantsSampled` | `74` | AllPrincipals tenant-wide grants: 73 (Graph v1.0 /oauth2PermissionGrants) |
| `HighPrivilegeWriteAllGrants` | `11` | Grants containing ReadWrite.All / Directory.AccessAsUser.All / Mail.Send |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `6493e4824157f445ed8468295a0cfb195ea25ee31a4862365bbe3592be9b82a4`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'Directory.Read.All' -NoWelcome
pwsh -NoProfile -File solutions/scope-drift-monitor/Invoke-ScopeDriftMonitor.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Solutions Hub](/solutions/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
