---
title: Eval Gate Readiness Check
description: Read-only pre-release evaluation gate verifier across Entra Conditional Access, Power Platform Managed Environments, and connector DLP posture.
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

> **Validation badge:** `Lab-tested (executed 2026-12-16; observed live-ga-tenant-eval-gate-readiness-check; no compliance determination)`

## What This Solution Does

`solutions/eval-gate/Invoke-EvalGateCheck.ps1` (Wave 3.7) is a hardened **read-only** PowerShell 7 collector: Read-only pre-release evaluation gate verifier across Entra Conditional Access, Power Platform Managed Environments, and connector DLP posture. Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-15)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` using process-scoped read-only sessions:

| Check | Observed | Source / Notes |
|---|---|---|
| `ReleaseGateControlInputs` | `3/3 planes observed` | CA enabled: 6; BAP DLP: 1; Managed envs: 4/11 |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `5751f252415bfd145be4822fc36501d8f514f301d0b2932165865672d2eaffe1`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
Connect-MgGraph -UseDeviceCode -ContextScope Process -Scopes 'Policy.Read.All' -NoWelcome; Connect-AzAccount -UseDeviceAuthentication -Scope Process -SkipContextPopulation
pwsh -NoProfile -File solutions/eval-gate/Invoke-EvalGateCheck.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Solutions Hub](/solutions/) · [Solutions Roadmap](/solutions/roadmap/)