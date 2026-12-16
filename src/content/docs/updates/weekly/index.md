---
title: "Weekly US FSI Microsoft AI Governance Briefings"
description: "Monday decision briefings tracking material Microsoft 365 Copilot, Cowork, Copilot Studio, Agent 365, and US FSI regulatory changes."
page_kind: "hub"
governed_surfaces:
  - "microsoft-365-copilot"
  - "microsoft-365-copilot-cowork"
  - "copilot-studio-agents"
  - "microsoft-agent-365"
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-16"
claim_bearing: false
---

> **Unofficial community project — informational only — we are not lawyers.** Weekly briefings summarize verified primary sources and Trailwright control impacts. They do not constitute legal, regulatory, audit, or compliance advice or certify regulatory compliance.

## Weekly Operating Contract

Project Trailwright publishes **decisions, not news** every Monday inside a strict **75-minute solo-maintainer budget** (90-minute hard ceiling):

- **Signal-driven, not quota-driven:** When no material product, API, evidence-schema, or US FSI regulatory change occurred, we publish an honest *"No material governance changes identified"* note rather than manufacturing a headline.
- **Monitoring vs. revalidation:** Our 17 Tier 1 controls in `solution-cadence-register.yml` are monitored weekly for changes; collectors and docs are revalidated only when a material trigger occurs.
- **Preview separation:** Planned or Public Preview Microsoft capabilities are tracked in `preview-register.yml` and never presented as GA controls.
- **FINRA boundary:** We maintain a firm-owned, blank mapping workflow for FINRA supervisory obligations and do not automate polling of FINRA content.

---

## Week of 2026-12-16 — Pre-Launch Baseline Briefing

### Executive Signal
**Assessment:** Material (Pre-Launch Baseline)

**One-sentence takeaway:** Three Microsoft 365 Copilot Cowork and Agent 365 governance capabilities are now tracked on the public Microsoft 365 Roadmap for Q1–Q2 2027, while US FSI teams should verify December 2026 GA boundaries for Copilot licensing, Copilot Code execution, and Purview eDiscovery stores before relying on preview controls.

### What Changed

| Item | Source | Product | Status | Effective / Target Date |
|---|---|---|---|---|
| Cowork attached-file SIT DLP inspection (Roadmap 580459) | Microsoft 365 Roadmap RSS v2 | Microsoft 365 Copilot Cowork | Planned / Pre-GA | Jan 2027 Preview / Mar 2027 GA target |
| Cowork preclassified-SIT grounding restriction (Roadmap 582559) | Microsoft 365 Roadmap RSS v2 | Microsoft 365 Copilot Cowork | Planned / Pre-GA | Jan 2027 Preview / Feb 2027 GA target |
| Agent 365 agent-level cost & value metrics (Roadmap 583100) | Microsoft 365 Roadmap RSS v2 | Microsoft Agent 365 | Planned / Pre-GA | Feb 2027 Preview / Apr 2027 GA target |
| SEC recordkeeping modernization proposal (S7-2026-42) | SEC Release | Cross-surface records | Proposal (not binding) | Comments due Feb 12, 2027 |
| Colorado AI Act replacement (SB 26-189) | Colorado General Assembly | State AI governance | Enacted statute | Effective Jan 1, 2027 |

### Why It Matters
Teams governing Microsoft 365 Copilot Cowork cannot assume uploaded-file SIT DLP or preclassified-SIT grounding restrictions are GA in December 2026. Similarly, SEC Proposal S7-2026-42 remains a proposed rule rather than a binding final standard, and OCC/Federal Reserve/FDIC revised model-risk guidance excludes generative and agentic AI from its scope.

### Practitioner Action
- **Review:** Confirm whether your institution relies on Cowork spending policies vs. license assignment for access control, and verify Purview retention/eDiscovery scope across Mailbox, OneDrive, and SharePoint Embedded Copilot Pages.
- **Evidence:** Run read-only collectors for Tier 1 controls (`copilot-billing-governance`, `m365-copilot-dlp-sensitivity-audit`, `m365-copilot-audit-retention-check`) and compare snapshots offline with `Compare-TrailwrightEvidence.ps1`.
- **Limitation:** Read-only scripts establish point-in-time configuration state only; they do not confirm legal reportability or regulatory compliance.
- **Owner:** Microsoft 365 Administrator, Purview Compliance Administrator, and Legal/Risk Governance Lead.

### Trailwright Changes
- **Published:** [Copilot Chat Licensing & Governance Matrix](/workplace/copilot-chat-license-governance-matrix/), [Copilot Code & Execution Governance](/workplace/copilot-code-governance/), [Purview eDiscovery Evidence Matrix](/foundation/controls/purview-ediscovery-evidence-matrix/), and [8 Customer-Facing Outcome Playbooks](/solutions/).
- **Added:** Canonical 46-solution `solution-cadence-register.yml` (17 T1 / 22 T2 / 7 T3), machine-readable `preview-register.yml`, and reproducible offline `sample-evidence/` fixture.
- **Deferred:** Selective Diamond Lab portal screenshots deferred to post-launch Week 3 (only where visual UI context outperforms CLI/JSON evidence).

### Preview Watch

| Feature | Current Public Status | Next Decision Trigger |
|---|---|---|
| Cowork Attached-File SIT DLP (Roadmap 580459) | Pre-GA Readiness | Public Preview availability & Microsoft Learn admin docs |
| Cowork Preclassified-SIT Grounding (Roadmap 582559) | Pre-GA Readiness | Public Preview availability & Microsoft Learn admin docs |
| Agent 365 Cost & Value Metrics (Roadmap 583100) | Pre-GA Readiness | Public Preview availability & export schema confirmation |

### Corrections
- Reconciled `copilot-agent-inventory` documentation to match its `@odata.nextLink` paginated script and clarified bounded 100-row audit sample wording on `m365-copilot-audit-retention-check`.

### Evidence and Assurance Statement
Information current through `2026-12-16` (anchored to `2026-12-13` evidence cutoff). Technical evidence is point-in-time and limited to stated collection scope. No regulatory compliance or certification determination is made.
