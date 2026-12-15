---
title: "SharePoint Restricted Content Discovery for Microsoft 365 Copilot"
description: "Restricted Content Discovery limits discovery of content from specific SharePoint sites in organization-wide search and Microsoft Copilot responses as a temporary governance control; it does not change permissions."
page_kind: control
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-13"
surfaces:
  - microsoft-365-copilot
azure_dependency: saas-only
necessity: optional-pattern
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: true
evidence_ids:
  - ms-sp-restricted-content-discovery
  - ms-copilot-architecture-data-protection
---

## What Restricted Content Discovery does

Restricted Content Discovery (RCD) helps limit discovery of content from specific SharePoint sites, including recently interacted files, in organization-wide search results and Microsoft Copilot responses while a review takes place. Microsoft describes the motivation as organizations needing time to review SharePoint sites, validate permissions, and implement governance controls before content becomes broadly discoverable.

RCD also removes AI-powered entry points from the restricted sites. Users do not see the Copilot button, AI actions menus (including creating agents), or Create pages with AI. A site with an RCD policy applied displays a Restricted tag.

## Temporary control; permissions remain authoritative

Microsoft designs RCD as a temporary governance control that gives organizations time to review and right-size access while continuing their Copilot deployment. It affects discoverability, not access permissions.

- RCD does not change existing permissions. Users who already have access to content can continue to access it directly.
- RCD does not remove content from the Microsoft 365 search index. Microsoft Purview capabilities such as eDiscovery and auto-labeling continue to function.
- RCD applies only to SharePoint sites. It is not supported for OneDrive sites.
- RCD does not affect searches that originate from site context or other intelligent experiences such as Microsoft 365 Feed and Recommendations.
- RCD does not affect experiences that operate on content already in use by the user, such as summarizing an open document.

Microsoft cautions that excessive use can reduce the content available to organization-wide search and Microsoft Copilot experiences, which can affect the completeness and relevance of search results and AI-generated responses. Use it selectively.

## How it works

RCD is a site-level setting. When it is turned on, Microsoft 365 search systems propagate it so that content from the site does not appear in organization-wide discovery experiences. Site permissions stay the same.

Affected experiences include organization-wide search (SharePoint home, Office.com, Bing) and Microsoft Copilot discovery scenarios that rely on tenant-wide content discovery.

Propagation takes time. Duration depends on site size, the number of files in each site, and the number of concurrent updates. For sites with more than 500,000 items, an update could take more than a week to fully process. If a restricted site still appears in search results, Microsoft advises allowing time for index propagation and reviewing the number of items in the site.

## When to use it

Microsoft lists these common scenarios:

- Sites with a high risk of oversharing.
- Sites undergoing permissions review.
- Phased Microsoft Copilot rollouts.
- Governance initiatives that require content validation before wider discovery.

For example, an organization might temporarily apply RCD to Finance or Human Resources sites while site owners review permissions, then remove the restriction afterward. Before enabling it, Microsoft suggests using tools and reports to identify sites needing review: SharePoint Admin Agent, Content management assessment, Data Access Governance reports, and Catalog management.

## Prerequisites

- Review the SharePoint Advanced Management prerequisites, including SharePoint Online PowerShell module requirements and role-based access control (RBAC) role assignments.
- Ensure the organization has a Microsoft Copilot license. RCD is intended for Microsoft Copilot deployment and governance scenarios.
- Review the organization's existing categories and add categories if necessary (see Catalog management).

Microsoft states an organization can configure RCD if it is licensed for Copilot and has SharePoint Advanced Management available.

## Enablement and removal

**SharePoint admin center:** expand Sites and select Active sites, select the site, open the Settings tab, turn Restrict content from Microsoft Copilot on, and select Save.

**PowerShell** (as an administrator):

```powershell
Set-SPOSite -Identity <site-url> -RestrictContentOrgWideSearch $true
```

To remove RCD from a site:

```powershell
Set-SPOSite -Identity <site-url> -RestrictContentOrgWideSearch $false
```

To check status for a site:

```powershell
Get-SPOSite -Identity <site-url> | Select RestrictContentOrgWideSearch
```

## Delegation to site administrators

By default, only SharePoint administrators can manage RCD. To let site administrators manage it for their own sites, enable delegation:

```powershell
Set-SPOTenant -DelegateRestrictedContentDiscoverabilityManagement $true
```

Verify delegation status with:

```powershell
Get-SPOTenant | Select-Object DelegateRestrictedContentDiscoverabilityManagement
```

When delegation is enabled, a site administrator who changes RCD settings must provide a justification.

## Tenant monitoring and auditing

Administrators can generate tenant reports that identify sites where RCD is enabled:

```powershell
Start-SPORestrictedContentDiscoverabilityReport
Get-SPORestrictedContentDiscoverabilityReport
Get-SPORestrictedContentDiscoverabilityReport -Action Download -ReportId <ReportGUID>
```

Microsoft Purview audit log activities cover enabling RCD, disabling RCD, and the justifications provided when the setting is changed.

## How SharePoint and OneDrive access controls affect Microsoft 365 Copilot

Microsoft states that Copilot respects existing SharePoint and OneDrive permissions. If content is already overshared, Copilot can surface it to anyone who has access. SharePoint, OneDrive, and Microsoft Purview controls help limit what Copilot can discover and reference without changing the underlying user permissions:

- **Search and discovery controls**, such as RCD, limit which sites and content appear in Copilot and in organization-wide search.
- **Access and membership controls** limit who can access a site or its content. For example, restricted access control for SharePoint sites and OneDrive limits access to members of a specific group.
- **Governance and lifecycle policies** help reduce oversharing over time, such as site access reviews and inactive site policies in SharePoint Advanced Management.
- **Information protection policies** use sensitivity labels and Microsoft Purview Data Loss Prevention (DLP) to help protect individual files. A DLP policy for Copilot can keep Copilot from summarizing labeled files and emails, though Copilot can still return a link so the user can open the item outside Copilot.

Microsoft positions RCD as one component of a broader SharePoint governance and Copilot readiness strategy, not a replacement for permission review.

## Obligation classification

**Classification: Trailwright implementation choice.** Using RCD is an optional pattern. This page is Trailwright editorial guidance and does not describe a legal or regulatory mandate.

## Evidence provenance

Evidence cutoff date: `2026-12-13`. Both records were retrieved on `2026-12-15`.

| Evidence ID | Source date | Learn URL | Section headings relied on |
| --- | --- | --- | --- |
| `ms-sp-restricted-content-discovery` | `2026-10-11` | https://learn.microsoft.com/en-us/sharepoint/restricted-content-discovery | "Restrict discovery of SharePoint sites and content"; "When to use Restricted Content Discovery"; "How Restricted Content Discovery works"; "Prerequisites"; "Enable Restricted Content Discovery for a site"; "Remove Restricted Content Discovery from a site"; "Delegate management to site administrators"; "Check Restricted Content Discovery status for a site"; "Monitor Restricted Content Discovery across your tenant"; "Auditing"; "Frequently asked questions" |
| `ms-copilot-architecture-data-protection` | `2026-11-09` | https://learn.microsoft.com/en-us/copilot/plan/architecture-data-protection-auditing | "How SharePoint and OneDrive access controls affect Copilot" |
