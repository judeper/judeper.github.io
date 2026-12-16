---
title: Segregation of Duties Detector
description: Read-only Microsoft Entra directory-role overlap detector reporting aggregate multi-role privileged principal counts with zero PII.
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

> **Validation badge:** `Lab-tested (executed 2026-12-16; observed live-ga-tenant-segregation-of-duties-audit; no compliance determination)`

## What This Solution Does

`solutions/segregation-detector/Invoke-SegregationDetector.ps1` (Wave 3.5) is a hardened **read-only** PowerShell 7 collector: Read-only Microsoft Entra directory-role overlap detector reporting aggregate multi-role privileged principal counts with zero PII. Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-16)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` using process-scoped read-only sessions:

| Check | Observed | Source / Notes |
|---|---|---|
| `ActiveDirectoryRoles` | `17` | Graph v1.0 /directoryRoles?$expand=members |
| `MultiRolePrivilegedPrincipals` | `7/18` | Principals holding >1 active Entra directory role (aggregate only) |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `3bd74667ea425bd261a8f4e39b64a5ac95e2d4fff3e4cce5387c43b5abcaeb02`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'Directory.Read.All' -NoWelcome
pwsh -NoProfile -File solutions/segregation-detector/Invoke-SegregationDetector.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Solutions Hub](/solutions/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
