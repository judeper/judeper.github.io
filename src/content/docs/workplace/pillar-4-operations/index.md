---
title: Workplace Pillar 4 — Operations
description: Spending Policy access and revocation, Anthropic model controls, plugin governance, and task approvals for Microsoft 365 Copilot and Cowork.
page_kind: control
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-13"
surfaces:
  - microsoft-365-copilot
  - microsoft-365-copilot-cowork
azure_dependency: saas-only
necessity: required
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: true
evidence_ids:
  - ms-cowork-admin-governance
  - ms-copilot-architecture-data-protection
  - purview-ai-copilot-cowork
---

## Scope note

This page summarizes worldwide Cowork administration as documented by Microsoft as of the `2026-12-13` evidence cutoff. Recorded source_date values: Cowork admin governance `2026-11-17`; Copilot data protection architecture and Cowork Purview coverage `2026-11-09`. Microsoft states government tenant guidance is separate and that the worldwide spending-policy procedures are not government setup instructions. Recommendations are labeled Trailwright implementation choice.

## Access and billing: Spending Policy

- Cowork access requires usage-based billing to be enabled.
- A spending policy is an access control, not only a budget. Users in the scope of a spending policy that selects Cowork can use Cowork.
- Create a policy in the Microsoft 365 admin center under Copilot > Cost Management > Configuration, using + Add spending policy; scope to users or groups, select Cowork on the agents and services step, set limits, choose a billing method.
- To revoke access, remove the user from every spending policy that includes Cowork. A low credit limit does not block access.
- The earlier agent-based control (Agents > All Agents > Cowork) no longer affects who can use Cowork.

**Trailwright implementation choice:** Use dedicated Microsoft Entra security groups per Cowork-selecting policy so revocation means removing a user from each group-scoped policy.

## Anthropic model controls

- An admin can disable models, including Anthropic models, in the Microsoft 365 admin center under Copilot > Settings. When users select Auto, Cowork chooses from the remaining available models.
- The Anthropic enablement setting can be scoped to sets of users or groups.
- Model settings control which models a user sees, not whether they can use Cowork. Turning off the Anthropic family does not affect Cowork access; users keep the non-Anthropic models the organization allows.
- For model management and data retention, Microsoft refers to its Anthropic models in Microsoft Online Services documentation. The frozen evidence for this page does not state processor or terms details, so none are asserted here.

## Plugins

Cowork supports plugins from the Microsoft 365 App Store that add skills and connectors. Admins control which plugins are available, how they are deployed, and who can use them. Adding, removing, or sharing a skill or plugin is a typical Cowork audit event. The frozen evidence does not describe the behavior of blocking a shared plugin on active conversations, so this page makes no claim about it; consult Microsoft's plugin management guidance.

## Task execution and approvals

- When Cowork runs a task, it processes the user's files in a temporary, isolated environment inside the Microsoft 365 service boundary, uses the files only for the task duration, and removes the environment when the task finishes. Users cannot view or access it.
- Automated tasks (scheduled prompts and event-driven tasks) run as the creating user with that user's permissions.
- By default, Cowork asks for user approval before an automated task sends an email, posts a message, or changes a shared system. Users can pre-authorize actions when creating a task (worldwide use).
- Cowork asks for approval before sending email. Scheduled and event-driven tasks carry over approvals given at setup.
- Automated task activity is recorded in the unified audit log.

**Trailwright implementation choice:** Review which users may pre-authorize actions and monitor audit events for automated tasks.

## Related pages

- [Cowork governance delta](/workplace/cowork-governance-delta/)
- [Cowork Edge browser controls](/workplace/pillar-2-security/cowork-edge-browser-controls/)
