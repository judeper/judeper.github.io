---
title: "Responsibility Matrix (RACI)"
description: "A single operational RACI template across the four governed surfaces and US FSI governance functions. A Trailwright implementation choice, not a legal requirement."
page_kind: guide
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-13"
azure_dependency: saas-only
necessity: optional-pattern
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: false
---

## Status of this page

**Trailwright implementation choice.** This is an operational template. It is not a legal or regulatory requirement, and it does not describe how any regulator expects roles to be assigned. Adapt it to your firm's operating model, then record the result with your legal and compliance functions.

The same matrix applies to all four governed surfaces: Microsoft 365 Copilot, Microsoft 365 Copilot Cowork (which Microsoft describes as part of Microsoft 365 Copilot), Copilot Studio Agents, and Microsoft Agent 365.

## Roles

| Abbreviation | Function |
| --- | --- |
| AIG | AI Governance Lead |
| MSA | Microsoft 365 and SharePoint Admin |
| PSA | Microsoft Purview and Security Admin |
| PPA | Power Platform / Copilot Studio Admin |
| SLR | Second-Line Risk / Model Risk |
| L&C | Legal and Compliance |

R = Responsible (does the work), A = Accountable (one owner per row), C = Consulted, I = Informed.

## Unified RACI

| Governance activity | AIG | MSA | PSA | PPA | SLR | L&C |
| --- | --- | --- | --- | --- | --- | --- |
| Maintain the inventory of governed surfaces and use cases | A | R | C | R | C | I |
| Approve a new use case or agent for production | A | C | C | R | R | C |
| Content access and SharePoint permissions hygiene | C | A/R | C | I | I | I |
| Sensitivity labels and data loss prevention policy configuration | C | C | A/R | C | I | C |
| Audit log and retention configuration | I | C | A/R | C | I | C |
| Retention locking decisions (irreversible settings) | C | C | R | I | C | A |
| Copilot Studio environment, connector, and publishing controls | C | I | C | A/R | C | I |
| Cowork rollout and configuration decisions | A | R | R | C | C | C |
| Agent registry and lifecycle for Microsoft Agent 365 | A | C | R | R | C | I |
| Evaluation and testing of agents before release | C | I | I | R | A | I |
| Model risk assessment and independent challenge | C | I | I | C | A/R | C |
| Third-party and vendor risk review of Microsoft services | C | C | C | C | R | A |
| Regulatory mapping and legal status tracking | C | I | I | I | C | A/R |
| Incident detection, triage, and notification-deadline decisions | C | R | R | R | C | A |
| Periodic review of this matrix and the readiness checklist | A/R | C | C | C | C | C |

## How to use it

1. Replace the role names with your firm's actual titles and name an individual for each Accountable cell.
2. Confirm that every row has exactly one `A`.
3. Walk through the [Readiness Assessment](/foundation/readiness-assessment/) using this matrix to identify the owner of each item.
4. Review regulatory context on the [US FSI Regulatory Baseline](/foundation/regulatory/us-fsi-baseline/) and retention options on [Purview Audit Retention](/foundation/controls/purview-audit-retention/).
