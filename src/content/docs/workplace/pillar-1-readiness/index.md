---
title: Workplace Pillar 1 — Readiness
description: Data protection architecture, tenant permission boundaries, and SharePoint discoverability readiness for Microsoft 365 Copilot.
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
  - ms-sp-restricted-content-discovery
---

This page summarizes what Microsoft Learn documents as of the `2026-12-13` evidence cutoff. Recorded `source_date` values: `ms-copilot-architecture-data-protection` `2026-11-09`; `ms-sp-restricted-content-discovery` `2026-10-11`. Evidence is informational. Details may change after the cutoff.

## Existing permissions and the Microsoft 365 service boundary

Microsoft documents that Microsoft Copilot works within the Microsoft 365 service boundary and uses the data protection, access control, and compliance capabilities that already apply across Microsoft 365. Copilot only summarizes or references content the user is already authorized to access, and it respects existing SharePoint and OneDrive permissions. If content is already overshared, Microsoft states that Copilot can surface it to anyone who has access.

**Trailwright implementation choice:** treat permission review as the primary readiness activity, because Copilot does not change the underlying user permissions.

## Sensitivity labels and encryption

Microsoft documents that Copilot honors Microsoft Purview sensitivity labels and encryption when grounding responses and generating content:

- For encrypted content, the user needs both VIEW and EXTRACT usage rights for Copilot to summarize or return it.
- With VIEW but not EXTRACT, Copilot doesn't summarize the content but can return a link to open it outside Copilot.
- Copilot and agents can't access content protected by Double Key Encryption.
- Copilot and agents don't currently recognize sensitivity labels that protect Teams meetings and chats.

## SharePoint Restricted Content Discovery as a temporary readiness control

Microsoft describes Restricted Content Discovery as a temporary governance control that limits discovery of content from specific SharePoint sites, expressly including recently interacted files, in organization-wide search results and Microsoft Copilot responses while permissions and governance reviews take place.

- It doesn't change existing permissions; users who already have access can continue to access the content directly. It is not a substitute for correcting permissions.
- It applies to SharePoint sites only, not OneDrive sites.
- It doesn't remove content from the Microsoft 365 search index.
- Microsoft cautions that excessive use can reduce the content available to organization-wide search and Copilot experiences.
- Updates can take time to propagate; for sites with more than 500,000 items, an update could take more than a week.

**Trailwright implementation choice:** apply it selectively to sites under permissions review, and remove it once the review completes.

See [SharePoint Restricted Content Discovery](/workplace/pillar-2-security/sharepoint-restricted-content-discovery/) for the control page.

## Related pages

- [Workplace hub](/workplace/)
- [Pillar 2: Security](/workplace/pillar-2-security/)
- [SharePoint Restricted Content Discovery](/workplace/pillar-2-security/sharepoint-restricted-content-discovery/)
