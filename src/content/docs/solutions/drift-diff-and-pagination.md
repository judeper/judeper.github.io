---
title: Enterprise Pagination & Local Drift-Diff Guide
description: How Trailwright handles @odata.nextLink pagination, Retry-After throttling, v2.0 coverage invariants, and read-only local evidence drift comparison.
page_kind: guide
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-16"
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

## 1. Shared Pagination & Throttling Engine (`TrailwrightEvidence.psm1`)

Large financial institutions (50,000+ users, hundreds of Power Platform environments) cannot rely on single-page `$top=100` snapshots without risking silent truncation. `solutions/_common/TrailwrightEvidence.psm1` provides two enterprise-safe helpers:

- **`Invoke-TrailwrightGraphPagedRequest`**: Follows Microsoft Graph `@odata.nextLink` continuation links up to `-MaxPages` (default `50`), applies `Retry-After` header parsing with bounded exponential backoff + jitter on HTTP `429`/`503`/`504`, and returns `items`, `pages_read`, `retry_count`, and `pagination_unresolved`.
- **`Get-TrailwrightPowerPlatformBapData`**: Follows Power Platform BAP Admin API `nextLink` / `@odata.nextLink` for both environments and connector DLP policies with the same `Retry-After` backoff helper.

### Strict Completeness Invariant

`Write-TrailwrightEvidence` (Schema v2.0) **never** emits `coverage_status: "complete"` when:
- `-DryRun` is active (`coverage_status: "unknown"`),
- `-PaginationUnresolved` is `$true` (collection hit `-MaxPages` with more pages remaining),
- `-PermissionDenied` is `$true`, `-ItemsSkipped > 0`, or `-Errors` is non-empty (`coverage_status: "partial"` or `"failed"`), or
- A collector omits explicit `-ItemsSeen` completeness counters (`coverage_status: "partial"`).

## 2. Read-Only Local Drift-Diff (`Compare-TrailwrightEvidence.ps1`)

`solutions/_common/Compare-TrailwrightEvidence.ps1` compares two local `sanitized-output.json` snapshots with **zero tenant API calls** and **zero tenant mutations**.

```powershell
pwsh -NoProfile -File solutions/_common/Compare-TrailwrightEvidence.ps1 `
  -BaselinePath .\evidence-2026-12-01\copilot-agent-inventory\sanitized-output.json `
  -CurrentPath  .\evidence-2026-12-16\copilot-agent-inventory\sanitized-output.json `
  -OutputDir    .\drift-reports\copilot-agent-inventory
```

### Five-Bucket Classification Contract

| Classification | Meaning |
|---|---|
| **`Added`** | Key or entity (matched by stable ID such as `environment_name`, `id`, `slug`, `display_name`) appears only in the current snapshot. |
| **`Removed`** | Key or entity present in baseline is absent in current **and** both snapshots have `coverage_status: "complete"`. |
| **`Changed`** | Key or entity exists in both snapshots with different normalized values. |
| **`Unchanged`** | Key or entity is identical across both snapshots. |
| **`Unknown`** | Key or entity is missing in the current snapshot while either snapshot has incomplete coverage (`partial`, `failed`, or `unknown`), preventing a false removal claim. |

Outputs `drift-diff.json` and `drift-diff.md` with SHA-256 hashes of both input snapshots and a mandatory **human review required** gate.
