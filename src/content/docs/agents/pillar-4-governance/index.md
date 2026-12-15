---
title: Agents Pillar 4 — SharePoint and Knowledge Governance
description: Knowledge-source grounding governance, SharePoint Restricted Content Discovery, and audit retention alignment for Copilot Studio Agents.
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
  - ms-sp-restricted-content-discovery
  - ms-purview-audit-retention
---

## Scope note

This page summarizes what Microsoft Learn documents as of the `2026-12-13` evidence cutoff. Recorded `source_date` values: `ms-cs-security-governance` `2026-09-24` (the captured page body prints "Last updated on 2026-11-05"); `ms-sp-restricted-content-discovery` `2026-10-11`; `ms-purview-audit-retention` `2026-06-19`. Evidence is informational.

## Knowledge-source grounding governance

- Admins can use data policies in the Power Platform admin center to govern the use and availability of knowledge sources in Copilot Studio agents.
- Makers can review continuously updated risk findings while configuring knowledge, tools, and actions, so they can remediate potential data exfiltration or security issues before publishing.

## SharePoint Restricted Content Discovery

Microsoft documents that Restricted Content Discovery limits discovery of content from specific SharePoint sites, **including recently interacted files**, in organization-wide search results and Microsoft Copilot responses while reviews take place.

- It is designed as a temporary governance control. It does not change existing permissions, and users who already have access can continue to access content directly. It is a discoverability control, not a substitute for correct permissions.
- It applies only to SharePoint sites, not OneDrive, and does not affect searches that originate from site context.
- It does not remove content from the Microsoft 365 search index; Microsoft Purview capabilities such as eDiscovery and auto-labeling continue to function.
- It removes AI-powered entry points from the restricted sites, such as the Copilot button and AI actions menus (including creating agents).
- Updates can take time to propagate; for sites with more than 500,000 items it could take more than a week.
- Prerequisites include an organization Microsoft Copilot license and SharePoint Advanced Management.
- Audit events for enabling, disabling, and justifications are viewable through Microsoft Purview audit log activities.
- Microsoft cautions that excessive use can reduce the content available to search and Microsoft Copilot experiences.

See [SharePoint RCD](/workplace/pillar-2-security/sharepoint-restricted-content-discovery/).

## Audit retention alignment

Microsoft documents that Audit (Premium) provides a default retention policy that retains Exchange Online, SharePoint, OneDrive, and Microsoft Entra audit records for one year for users with qualifying Microsoft 365 E5, Microsoft Purview Suite, or E5 eDiscovery and Audit add-on licensing; audit records for other activities are retained for 180 days by default, and records for non-E5 or guest users are retained for 180 days. Custom retention policies take priority over the default and can retain logs up to 10 years with the required licensing. Copilot Studio makers' audit logs are available to admins in Microsoft Purview.

See [Purview Audit Log Retention](/foundation/controls/purview-audit-retention/).

## Obligation classification

**Classification: Trailwright implementation choice.** Evidence is informational Microsoft Learn documentation, not a legal requirement.

**Trailwright implementation choice:** treat Restricted Content Discovery as a temporary measure for sites under permissions review, and review permissions in parallel rather than relying on it alone.

## Evidence provenance

| Evidence ID | Source date | Learn URL |
| --- | --- | --- |
| `ms-cs-security-governance` | `2026-09-24` | https://learn.microsoft.com/en-us/microsoft-copilot-studio/security-and-governance |
| `ms-sp-restricted-content-discovery` | `2026-10-11` | https://learn.microsoft.com/en-us/sharepoint/restricted-content-discovery |
| `ms-purview-audit-retention` | `2026-06-19` | https://learn.microsoft.com/en-us/purview/audit-log-retention-policies |
