---
title: Agents Pillar 2 — Management
description: Copilot Studio management controls covering environment governance, lifecycle, and harness selection.
page_kind: control
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-13"
surfaces:
  - copilot-studio-agents
azure_dependency: saas-only
necessity: required
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: true
evidence_ids:
  - ms-cs-security-governance
  - ms-cs-harnesses-overview
---

## Scope note

This page summarizes what Microsoft Learn documents as of the `2026-12-13` evidence cutoff. Recorded `source_date` values: `ms-cs-security-governance` `2026-09-24` (the captured page body prints "Last updated on 2026-11-05"); `ms-cs-harnesses-overview` `2026-11-13`. Evidence is informational.

## Environment governance

- Admins can configure environment routing to provide makers a safe space to build agents.
- Admins can configure a maker welcome message to inform makers about important privacy and compliance requirements.
- Makers can see the security status of their agents from the Agents page.
- Admins can monitor agent usage and Copilot adoption trends, and set pay-as-you-go Copilot credit caps to manage spend (Copilot Hub in the Power Platform admin center).

## Lifecycle and publishing

- Admins and makers can use GitHub-backed source control and deploy-from-Git with auditable deployment history.
- An admin can use the Power Platform admin center to turn off publishing of agents that use generative AI features for the tenant.
- Admins can review maker audit logs in Microsoft Purview and monitor agent activities through Microsoft Sentinel.
- For organizations that also govern agents through Microsoft Agent 365, see [Microsoft Agent 365 Core Governance](/agents/agent-365-governance/).

## Harness selection

Microsoft states that whatever you build in Copilot Studio runs on a harness, and that the harness affects billing, features, and capabilities.

| Harness | Documented best fit | Publishing | Billing |
| --- | --- | --- | --- |
| Standard | Rule-based agents and structured, repeatable conversations | Internal teams or external customers | Described in Licensing for agents powered by the standard harness |
| Microsoft Copilot | Complex, multi-step business processes | Internal teams or external customers | Copilot Credits |
| Customer Conversation | Customer-facing, contact-center-style scenarios over voice and chat | Website chat or a phone number | Copilot Credits (usage-based) |

## Related pages

- [Harnesses and Agent Evaluation](/agents/harnesses-and-evaluation/)
- [US FSI Regulatory Baseline](/foundation/regulatory/us-fsi-baseline/)

## Obligation classification

**Classification: Trailwright implementation choice.** The evidence is informational Microsoft Learn documentation, not a legal requirement.

**Trailwright implementation choice:** record the harness, environment, and publishing settings for each agent, and choose the harness that matches the documented best fit.

## Evidence provenance

| Evidence ID | Source date | Learn URL |
| --- | --- | --- |
| `ms-cs-security-governance` | `2026-09-24` | https://learn.microsoft.com/en-us/microsoft-copilot-studio/security-and-governance |
| `ms-cs-harnesses-overview` | `2026-11-13` | https://learn.microsoft.com/en-us/microsoft-copilot-studio/harnesses-overview |
