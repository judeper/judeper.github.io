---
title: Cross-Solution Integration Check
description: Read-only cryptographic verifier that scans Trailwright solution evidence manifests and validates SHA-256 integrity across all solution outputs.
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

> **Validation badge:** `Lab-tested (executed 2026-12-16; observed live-ga-tenant-cross-solution-evidence-integrity-check; no compliance determination)`

## What This Solution Does

`solutions/cross-solution-integration/Invoke-CrossSolutionIntegrationCheck.ps1` (Wave 3.6) is a hardened **read-only** PowerShell 7 collector: Read-only cryptographic verifier that scans Trailwright solution evidence manifests and validates SHA-256 integrity across all solution outputs. Makes **no tenant writes** and **no compliance determination**.

## Observed Synthetic GA Lab Results (2026-12-16)

Executed interactively in a dedicated synthetic GA commercial tenant on `pwsh 7.6.11` using process-scoped read-only sessions:

| Check | Observed | Source / Notes |
|---|---|---|
| `EvidenceManifestsVerified` | `34/34` | SHA-256 hash mismatches: 0 |

- **Sanitized output SHA-256 (`sanitized-output.json`):** `50a5978641293620bbec512accbe6627ff08cf955f051a213b3c3317b9a38235`
- **Tenant/PII redaction check:** `0` tenant IDs, `.onmicrosoft.com` domains, or UPNs in sanitized output.

## Running the Script

```powershell
# Runs locally against an existing Trailwright evidence directory (no tenant credentials required)
pwsh -NoProfile -File solutions/cross-solution-integration/Invoke-CrossSolutionIntegrationCheck.ps1 -OutputRoot .\evidence
```

## Related Guidance

- [Solutions Hub](/solutions/) · [Solutions Roadmap](/solutions/roadmap/)
## What This Proves / What This Does Not Prove

- **What this proves:** Point-in-time read-only configuration metadata returned by documented Microsoft APIs within the authenticated principal's visible scope, paired with SHA-256 file integrity hashes and v2.0 coverage metadata (TrailwrightEvidence.psm1).
- **What this does not prove:** Complete tenant-wide coverage beyond bounded query scopes (coverage_status: partial unless full pagination is resolved), runtime enforcement effectiveness, absence of unmanaged or shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the institution's responsibility.
