---
title: "Purview eDiscovery Evidence and Preservation Matrix"
description: "What Microsoft Purview eDiscovery collects across Copilot prompts, Cowork artifacts, Copilot Pages, Copilot memory, and generated code — and why read-only inventory is not legal hold."
page_kind: control
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-16"
surfaces:
  - microsoft-365-copilot
  - microsoft-365-copilot-cowork
  - copilot-studio-agents
azure_dependency: saas-only
necessity: required
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: false
---

> **Status:** `GA baseline with explicit preservation boundaries (verified 2026-12-16; includes GA Copilot memory retention announced Dec 8, 2026)`

## What decision does this support?

Internal auditors and legal teams need to know **where each Copilot artifact actually lives** before an examination or litigation hold — and why a mailbox-only search misses SharePoint Embedded Pages, OneDrive Cowork outputs, or unverified runtime code.

## Artifact collection & preservation matrix

| Evidence Class | Documented Collection Route | Key Limitation / Blind Spot |
|---|---|---|
| **Copilot prompts & responses** | User Exchange Online mailbox (`CopilotInteraction` / AI interaction item class) | Must select the correct custodian mailbox and confirm retention scope. |
| **Cowork conversations** | AI interaction content in user mailbox | Validate full multi-step conversation export in a synthetic sandbox; do not assume audit log events equal full content. |
| **Cowork-created files** | User OneDrive for Business | Mailbox-only search will miss generated documents; include OneDrive in collection scope. |
| **Referenced documents** | Cloud attachment collection or source SharePoint/OneDrive library | Version at time of prompt and retention/versioning policy determine whether the exact referenced state survives. |
| **Saved Copilot Pages** | SharePoint Embedded container | Mailbox-only eDiscovery search is insufficient — include SharePoint Embedded locations. |
| **Copilot memory** | Purview retention & eDiscovery *(GA announced Dec 8, 2026)* | Corrects earlier preservation limitation; validate historical memory behavior in tenant before relying on it. |
| **Generated runtime code** | Copilot Code administrative audit logs | **Full Purview eDiscovery preservation of generated source files, commands, and terminal outputs is unverified.** |

## Critical permission boundary: Read-only inventory vs. legal operations

Trailwright strictly separates three distinct activities — never present them as equivalent:

1. **Read-only configuration inventory** (`m365-copilot-audit-retention-check`, `purview-ediscovery-cases-audit`): Verifies audit ingestion, retention policy presence, and existing case metadata.
2. **Privileged legal operations** (creating holds, running content searches, exporting PST/review sets): Requires privileged Purview eDiscovery roles and appropriate licensing. **Warning:** Graph eDiscovery API workflows requiring `eDiscovery.ReadWrite.All` do **not** satisfy a read-only security model merely because a script issues HTTP `GET` requests.
3. **Human-reviewed preservation validation:** An authorized legal reviewer must confirm that synthetic test prompts, Pages, and Cowork outputs actually appear in exported review sets.

## What this evidence does NOT establish

- Zero returned search hits never prove no Copilot interactions occurred (check licensing, custodian scope, retention window, and indexing latency).
- An active retention policy proves configuration intent, not that every broker-dealer or investment-adviser books-and-records requirement (SEC Rules 17a-4 / 204-2) is satisfied. Legal sufficiency remains the institution's responsibility.

## What to do next

- Run [Microsoft 365 Copilot Audit & Retention Check](/solutions/m365-copilot-audit-retention-check/) for a zero-prompt-content ingestion heartbeat.
- Review [Purview Audit Retention](/foundation/controls/purview-audit-retention/) and [Control-to-Evidence Matrix](/solutions/control-evidence-matrix/).
- Consult [Microsoft Purview eDiscovery for Copilot](https://techcommunity.microsoft.com/blog/microsoft-security-blog/collecting-microsoft-365-copilot-data-with-microsoft-purview-ediscovery/4516489) and [Purview support for Copilot Cowork](https://learn.microsoft.com/en-us/purview/ai-copilot-cowork).
