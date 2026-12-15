---
title: Workplace Pillar 2 — Security
description: Purview DLP Copilot location boundaries, sensitivity labels, SharePoint RCD, and Edge local browser controls for Microsoft 365 Copilot and Cowork.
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
  - ms-copilot-architecture-data-protection
  - purview-dlp-copilot-cowork
  - ms-sp-restricted-content-discovery
  - ms-cowork-manage-local-browser
  - ms-edge-cowork-tool-actions
---

This page summarizes what Microsoft Learn documents as of the `2026-12-13` evidence cutoff. Recorded `source_date` values: `ms-copilot-architecture-data-protection` `2026-11-09`; `purview-dlp-copilot-cowork` `2026-12-09`; `ms-sp-restricted-content-discovery` `2026-10-11`; `ms-cowork-manage-local-browser` `2026-12-01`; `ms-edge-cowork-tool-actions` `2026-11-12`. Evidence is informational. Details may change after the cutoff.

## Purview DLP for Microsoft 365 Copilot, Copilot Chat, and Cowork

Microsoft documents a Microsoft Purview DLP policy location for Microsoft Copilot, Copilot Chat, and Copilot Cowork. It supports:

- Blocking external web search as a grounding source when a prompt contains chosen sensitive information types.
- Preventing a response when a prompt contains chosen sensitive information types (documented as preview).
- Preventing files and emails with chosen sensitivity labels from being processed. Identified items can still appear in citations, but their content isn't used in the response.
- Excluding external email from grounding (preview). Microsoft states blocking external email isn't yet supported for Cowork.

Boundaries Microsoft documents:

- DLP can't scan the contents of files uploaded directly into prompts; it only checks the text typed into the prompt.
- Updates to a DLP policy can take up to four hours to reflect in the experiences.
- The location is available only in the Custom policy template, and selecting it disables all other locations for that policy.
- A sensitive-information-types condition and a sensitivity-labels condition can't be used in the same rule.
- Configuring the sensitivity-label and web-search controls requires an E5 license.
- Sensitivity-label coverage includes emails sent on or after January 1, 2025; calendar invites aren't supported.
- Customizing the link in Copilot policy tips isn't yet supported for Cowork.

**Trailwright implementation choice:** do not rely on this DLP location to inspect directly uploaded files; handle that gap with separate process or upload controls. See [Cowork Direct-Upload DLP Limitation](/workplace/cowork-dlp-direct-upload-limitation/).

## Sensitivity labels and data protection architecture

Microsoft documents that Copilot honors Purview sensitivity labels and encryption, requires VIEW and EXTRACT usage rights for encrypted content, and can't access content protected by Double Key Encryption. Permissions come first: Copilot only summarizes or references content the user is already authorized to access.

## SharePoint Restricted Content Discovery

Microsoft documents Restricted Content Discovery as a temporary site-level control that limits discovery in organization-wide search and Copilot, including recently interacted files, without changing permissions. See [SharePoint Restricted Content Discovery](/workplace/pillar-2-security/sharepoint-restricted-content-discovery/).

## Edge local browser controls for Cowork

Microsoft documents that browser use requires both organization-level permission and permission in the user's Edge profile. Edge policies `CopilotCoworkToolActionsEnabled` (Windows and macOS, Edge 152 or later) and, starting with Edge 158, `CopilotBrowserUseAllowList` and `CopilotBrowserUseBlockList` govern browser actions and sites. See [Copilot Cowork Local Browser and Edge Policy Controls](/workplace/pillar-2-security/cowork-edge-browser-controls/).

## Related pages

- [Workplace hub](/workplace/)
- [Pillar 1: Readiness](/workplace/pillar-1-readiness/)
- [SharePoint Restricted Content Discovery](/workplace/pillar-2-security/sharepoint-restricted-content-discovery/)
- [Copilot Cowork Local Browser and Edge Policy Controls](/workplace/pillar-2-security/cowork-edge-browser-controls/)
- [Microsoft 365 Copilot Cowork Governance Delta](/workplace/cowork-governance-delta/)
- [Cowork Direct-Upload DLP Limitation](/workplace/cowork-dlp-direct-upload-limitation/)
