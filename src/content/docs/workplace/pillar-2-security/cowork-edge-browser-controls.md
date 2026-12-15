---
title: Copilot Cowork Local Browser and Edge Policy Controls
description: Microsoft Edge policies governing Microsoft 365 Copilot Cowork local browser tool actions and URL allow/block lists.
page_kind: control
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-13"
surfaces:
  - microsoft-365-copilot-cowork
azure_dependency: saas-only
necessity: required
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: true
evidence_ids:
  - ms-cowork-manage-local-browser
  - ms-edge-cowork-tool-actions
---

This page summarizes what Microsoft Learn documents as of the `2026-12-13` evidence cutoff. Recorded `source_date` values: `ms-cowork-manage-local-browser` `2026-12-01`; `ms-edge-cowork-tool-actions` `2026-11-12`. Evidence is informational. Details may change after the cutoff.

## Layered controls

Microsoft documents that Copilot Cowork can perform web tasks in Microsoft Edge on a user's device, using that user's browser profile and existing sign-ins. Browser use requires both organization-level permission and permission in the user's Edge profile. Site rules restrict browser actions but don't enable browser use or grant access to Cowork. The Microsoft source covers work or school accounts in worldwide tenants.

| Control | What it manages |
| --- | --- |
| Access to Cowork | Whether the user can use Cowork |
| Tenant browser permission | Whether local browser use is enabled, for all users or selected users and groups (Microsoft 365 admin center) |
| Edge browser-action policy | Whether browser actions are permitted in the user's Edge profile |
| Browser-use site policies | Which URLs Cowork can interact with |

## CopilotCoworkToolActionsEnabled

Supported on Windows and macOS starting with Edge 152; Android and iOS aren't supported. The policy applies per profile.

| Policy state | Behavior | User can change preference |
| --- | --- | --- |
| Enabled | Browser actions permitted, subject to other access and site controls | No |
| Disabled | Browser actions blocked | No |
| Not configured | User can turn the preference on or off in Edge | Yes |

Enabling this policy doesn't grant access to Cowork or enable the tenant browser setting.

## URL allow and block lists

Starting with Edge 158 on Windows and macOS, `CopilotBrowserUseAllowList` defines allowed URL patterns and `CopilotBrowserUseBlockList` defines blocked URL patterns. Users can't change these policies. They restrict Cowork browser use rather than ordinary browsing, and allowing a URL doesn't give a user access to a site they couldn't otherwise use. The Edge 158 requirement for URL policies is separate from the Edge 152 requirement for the browser-action policy.

| Allow list state | Result |
| --- | --- |
| Not configured | URLs are allowed unless a matching block list rule blocks them |
| Configured with no entries | No URLs are allowed |
| Configured with entries | A URL must match an allow rule that takes precedence over any matching block rule |

An unconfigured or empty block list blocks no URLs by itself. Microsoft warns that a configured empty allow list prevents all browser use on websites, and that removing all entries isn't the same as leaving the policy unconfigured.

Matching: the most specific matching rule wins; if equally specific, the allow rule wins. A hostname such as `contoso.com` also matches subdomains; use `.contoso.com` to match only that host. Don't use `*.contoso.com` or `[*.]contoso.com`. Paths match by prefix, not by complete path segment.

In the admin center, the site lists are configured under Settings > Microsoft Edge > Copilot tab > Copilot browser use. Microsoft warns that saving overrides existing configurations for these settings, and recommends using Export to keep a copy first.

## Deployment and troubleshooting

Microsoft states policy changes aren't necessarily available on devices immediately. When a browser task is blocked, Microsoft lists checking Cowork access and tenant scope, the user's Edge profile permission, device support for the policies, allow-list state, and existing network, browser, or data loss prevention restrictions.

## Trailwright implementation choices

- Trailwright implementation choice: distinguish "allow list not configured" from "allow list configured and empty" in change records, since an unconfigured allow list permits URLs unless blocked by a matching block-list rule, whereas a configured empty allow list permits no URLs.
- Trailwright implementation choice: export existing site lists before saving changes in the admin center.
- Trailwright implementation choice: confirm devices meet Edge 152 and Edge 158 separately before relying on each policy.

## Related pages

- [Workplace hub](/workplace/)
- [Pillar 2: Security](/workplace/pillar-2-security/)
- [Microsoft 365 Copilot Cowork Governance Delta](/workplace/cowork-governance-delta/)
