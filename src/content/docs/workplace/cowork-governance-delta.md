---
title: "Microsoft 365 Copilot Cowork Governance Delta Guide"
description: "What differs for Microsoft 365 Copilot Cowork administration and Microsoft Purview governance, including access, local browser use, Microsoft Edge policies, and Purview coverage, as of the 2026-12-13 evidence cutoff."
page_kind: guide
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-13"
surfaces:
  - microsoft-365-copilot-cowork
  - microsoft-365-copilot
azure_dependency: saas-only
necessity: optional-pattern
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: true
evidence_ids:
  - ms-cowork-admin-governance
  - ms-cowork-manage-local-browser
  - ms-edge-cowork-tool-actions
  - purview-ai-copilot-cowork
  - purview-dlp-copilot-cowork
---

## Scope note

Microsoft describes Copilot Cowork as part of Microsoft 365 Copilot. Microsoft states that Cowork introduces long-running, multi-step work across apps, which can result in different behaviors and feature support, so it documents Cowork's Microsoft Purview capabilities separately. Microsoft also documents distinct administration controls for Cowork. This page summarizes those deltas as of the `2026-12-13` cutoff.

The admin governance article states it describes worldwide administration and that government tenant guidance is separate. This page covers worldwide administration only as documented.

## Access to Cowork

- To allow users to access Cowork, admins must enable usage-based billing.
- A spending policy is an access control, not only a budget. Users in the scope of a spending policy that selects Cowork can use Cowork. To remove access, remove the user from every spending policy that includes Cowork. A low credit limit doesn't block access.
- The agent-based access control from the Frontier and Preview versions is deprecated for access control. Copilot Cowork is generally available and is no longer managed by selecting All Agents > Cowork in the Microsoft 365 admin center. The Cowork agent entry is still visible under Agents > All Agents, but configuration on it has no effect on who can use Cowork.

### Migrating from Frontier or preview access control

Microsoft documents this way to re-express a previous allow list as a spending policy:

1. Put the users from the previous allow list into a security group in Microsoft Entra ID.
2. In the Microsoft 365 admin center, go to Copilot > Cost Management > Configuration and select **+ Add spending policy**.
3. On the Scope user and group step, choose Specific groups and select the security group.
4. On the Select agents and services step, select **Cowork**.
5. Set limits, choose a billing method, and create the policy.

Users in the group's scope then have access to Cowork, and users outside every Cowork-selecting policy don't.

## Discoverability

IT admins can control Cowork's discoverability for end users through the discovery setting for AI experiences enabled by usage-based billing. If an admin makes Cowork discoverable but doesn't enable usage-based billing, end users can request access directly in the app, and admins need to review and approve requests based on policy, cost, and compliance.

## Plugins

Cowork supports plugins from the Microsoft 365 App Store that add skills and connectors. Admins control which plugins are available, how they're deployed, and who can use them. Microsoft points to its admin guides on plugin deployment, availability controls, connector authentication, and monitoring.

## Local browser use and Microsoft Edge controls

Cowork can complete web tasks for users in Microsoft Edge on their device, using their existing sign-ins and your organization's policies. Browser use requires both organization-level permission and permission in the user's Edge profile. Site rules restrict browser actions but don't enable browser use or grant access to Cowork.

| Control | What you manage |
| --- | --- |
| Access to Cowork | Whether the user can use Cowork. Browser settings don't replace Cowork access controls. |
| Tenant browser permission | Whether local browser use is enabled, for all users or selected users and groups. |
| Edge browser-action policy | Whether browser actions are permitted in the user's Edge profile and whether the user can change the preference. |
| Browser-use site policies | Which URLs Cowork can interact with, in addition to user permissions and network restrictions. |

### Tenant permission

In the Microsoft 365 admin center, select Copilot > Cowork > Settings, open Browser use in Microsoft Copilot, select **Allow Copilot experiences to use the local Microsoft Edge browser to perform tasks on behalf of users**, choose **All users** or **Specific users and groups**, and save. Users also need access to Cowork and permission to use browser actions in Edge.

### CopilotCoworkToolActionsEnabled

This policy manages the Allow Copilot to use your Edge browser preference. Microsoft supports it on Windows and macOS starting with Edge 152; Android and iOS are not supported. It applies per profile and can be mandatory but not recommended.

| Policy state | Browser-action behavior | User can change preference? |
| --- | --- | --- |
| Enabled | Browser actions are permitted, subject to other access and site controls | No |
| Disabled | Browser actions are blocked | No |
| Not configured | User can turn the preference on or off in Edge | Yes |

Enabling this policy doesn't grant access to Cowork or enable the tenant browser setting.

### Allow and block lists

Starting with Edge 158 on Windows and macOS, `CopilotBrowserUseAllowList` and `CopilotBrowserUseBlockList` restrict the URLs where Cowork can perform browser actions. Users can't change them, and allowing a URL doesn't give a user access to a site they couldn't otherwise use.

| Allow list state | Result |
| --- | --- |
| Not configured | URLs are allowed unless a matching block list rule blocks them |
| Configured with no entries | No URLs are allowed |
| Configured with entries | A URL must match an allow rule that takes precedence over any matching block rule |

A configured empty allow list prevents all browser use on websites, which is not the same as leaving the policy unconfigured. The most specific matching rule decides; if equally specific, the allow rule wins. Configure the lists under Settings > Microsoft Edge > Copilot tab > Copilot browser use in the Microsoft 365 admin center. The panel warns that existing configurations will be overridden, so export a copy first. Policy changes may not reach devices immediately.

Each browser task Cowork starts is recorded in the unified audit log alongside other Cowork activity.

## Microsoft Purview governance deltas

Capabilities Microsoft lists as supported for Cowork AI interactions: DSPM and DSPM for AI (classic), Auditing, Sensitivity labels, Encryption without sensitivity labels, Data loss prevention, Insider Risk Management, Communication compliance, eDiscovery, and Data Lifecycle Management. **Not supported:** Data classification and Compliance Manager.

- **Visibility:** Cowork interactions display in Activity Explorer on the AI activities tab in DSPM and DSPM for AI (classic). They don't display in the Apps and agents dashboard or the AI observability page.
- **Sensitivity label inheritance:** Cowork supports inheritance for new Word, Excel, PowerPoint, Outlook, and PDF content based on a labeled item, which inherits the source label and protection setting. Labels with user-defined permissions aren't supported yet. No label is applied when the label isn't available to the user, or for files over 50 MB. With multiple sources, the highest-priority label is used. Users can override or replace an inherited label.
- **Encryption without sensitivity labels:** AI apps can still check VIEW and EXTRACT usage rights before returning data, but there is no automatic inheritance of protection for new items.
- **Direct uploads and DLP:** DLP can't scan the contents of files uploaded directly into prompts; it checks only the typed prompt text. See [Microsoft Purview DLP Direct-Upload Limitation for Copilot Cowork](/workplace/cowork-dlp-direct-upload-limitation/). Per `purview-dlp-copilot-cowork`, blocking external email and customizing the link in Copilot policy tips aren't yet supported for Cowork.

## Obligation classification and rollout recommendation

**Classification: Trailwright implementation choice.** These recommendations are Trailwright editorial engineering guidance and are not a legal or regulatory mandate.

**Trailwright implementation choice:**

- Treat spending policies as the Cowork access control, and retire any reliance on the deprecated Cowork agent entry.
- Decide separately whether to enable tenant browser permission, and scope it to specific users and groups before broadening.
- If you configure browser-use site lists, test them for the empty-allow-list behavior and confirm devices meet the Edge 152 and Edge 158 requirements.
- Don't rely on DLP prompt scanning for uploaded files; pair it with sensitivity labels and other governance controls.

Related: [Workplace](/workplace/) and [Purview audit retention](/foundation/controls/purview-audit-retention/).

## Evidence provenance

Evidence cutoff date: `2026-12-13`. All records were retrieved on `2026-12-15`.

| Evidence ID | Source date | Retrieved on | Learn URL | Section headings relied on |
| --- | --- | --- | --- | --- |
| `ms-cowork-admin-governance` | `2026-11-17` | `2026-12-15` | https://learn.microsoft.com/en-us/copilot/cowork/cowork-admin-governance | "Manage Copilot Cowork for your organization"; "Allow access to Cowork"; "Migrate from Frontier or preview access control"; "Make Cowork discoverable to end users"; "Manage plugins"; "Browser use" |
| `ms-cowork-manage-local-browser` | `2026-12-01` | `2026-12-15` | https://learn.microsoft.com/en-us/copilot/cowork/cowork-manage-local-browser | "Understand the controls"; "Allow local browser use for your tenant"; "Control the Edge browser preference"; "Limit the sites Cowork can use"; "Choose the allow-list state"; "Configure site lists in the admin center"; "Verify policy deployment" |
| `ms-edge-cowork-tool-actions` | `2026-11-12` | `2026-12-15` | https://learn.microsoft.com/en-us/deployedge/microsoft-edge-policies/copilotcoworktoolactionsenabled | "Supported versions"; "Description"; "Supported features" |
| `purview-ai-copilot-cowork` | `2026-11-09` | `2026-12-15` | https://learn.microsoft.com/en-us/purview/ai-copilot-cowork | "Capabilities supported"; "DSPM and DSPM for AI (classic)"; "Sensitivity label inheritance"; "Encryption without sensitivity labels and AI interactions" |
| `purview-dlp-copilot-cowork` | `2026-12-09` | `2026-12-15` | https://learn.microsoft.com/en-us/purview/dlp-microsoft365-copilot-location-learn-about | "Files uploaded in prompts"; "Block external email from being processed (preview)"; "Customize the link in Copilot policy tips" |
