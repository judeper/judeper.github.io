---
title: Workplace Pillar 3 — Compliance
description: Purview Audit retention, DSPM and Activity Explorer coverage, sensitivity-label inheritance, and Preservation Lock for Microsoft 365 Copilot and Cowork.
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
  - ms-purview-audit-retention
  - ms-purview-audit-solutions
  - purview-ai-copilot-cowork
  - ms-purview-preservation-lock
---

## Scope note

This page summarizes Microsoft Purview behavior documented for Microsoft 365 Copilot and Copilot Cowork as of the `2026-12-13` evidence cutoff. Recorded source_date values: audit retention `2026-06-19`, Cowork Purview coverage `2026-11-09`, Preservation Lock `2024-06-10`. Recommendations are labeled as Trailwright implementation choice; they are not Microsoft requirements or regulatory conclusions.

## Purview Audit retention

Microsoft documents that Audit (Premium) provides a default audit log retention policy that cannot be modified:

- Exchange Online, SharePoint, OneDrive, and Microsoft Entra audit records are retained for one year.
- Audit records for all other activities are retained for 180 days by default, or a different duration through a custom retention policy.
- The one-year default applies only to activity by users assigned an Office 365 or Microsoft 365 E5 license, or a Microsoft Purview Suite or E5 eDiscovery and Audit add-on license. Records for non-E5 users and guest users are retained for 180 days.

Custom policies:

- Audit log retention policies can retain logs for up to 10 years. Retaining 10 years requires the user who generates the log to have a 10-year audit log retention add-on license in addition to an E5 license.
- Custom policies take priority over the default policy, including when a custom duration is shorter than one year.
- Creating or modifying a policy requires the Organization Configuration role. An organization can have up to 50 policies.
- Audit item lifetime is set when the record enters the auditing pipeline. Licensing or policy changes alter expiration after updating but do not update previously committed items, so longer retention is not retroactive for records already committed.

**Trailwright implementation choice:** Decide the retention duration for Copilot and Cowork audit records, confirm license coverage for the users who generate them, and create any custom policy before relying on it for records you need to keep.

## Cowork coverage in Microsoft Purview

Microsoft documents Cowork capabilities separately from Microsoft 365 Copilot because Cowork's long-running, multi-step work can behave differently. For Cowork, Microsoft lists as supported: DSPM and DSPM for AI (classic), Auditing, Sensitivity labels, Encryption without sensitivity labels, Data loss prevention, Insider Risk Management, Communication compliance, eDiscovery, and Data Lifecycle Management. It lists Data classification and Compliance Manager as not supported.

### Activity Explorer and DSPM

- Cowork interactions display in Activity Explorer (AI activities tab) in DSPM and DSPM for AI (classic).
- They do not display in the Apps and agents dashboard or the AI observability page.
- Audit events for Cowork include starting a conversation, adding, removing, or sharing a skill or plugin, running a scheduled prompt, starting a browser task, uploading a file, and Cowork creating an artifact in OneDrive on a user's behalf.

### Sensitivity label inheritance

- Cowork supports label inheritance for new Word, Excel, PowerPoint, Outlook, and PDF content based on a labeled item; the new content inherits the source label and protection setting.
- With multiple sources, the label with the highest priority is used.
- Labels configured with user-defined permissions are not supported yet.
- No label is applied when the label is not available to the user, or for files over 50 MB.
- Users can override or replace an inherited label, or remove it if mandatory labeling is not used.

### Retention and eDiscovery

- For retention policies, select the Microsoft Copilot Experiences option.
- In scope for eDiscovery: conversation transcripts, files Cowork created, scheduled prompts, and uploaded files.

## Preservation Lock

Microsoft documents Preservation Lock as locking a retention policy or retention label policy so that no one, including a global admin, can turn it off, delete it, or make it less restrictive.

- Locked retention policy: locations can be added but not removed; retention can be extended but not decreased.
- Locked retention label policy: locations and labels can be added but not removed. It must contain only labels that mark items as regulatory records.
- It must be applied with PowerShell (`Set-RetentionCompliancePolicy` with `RestrictiveRetention` set to true); it is not available in the UI.
- Adaptive policy scopes do not support Preservation Lock.
- Administrators cannot disable or delete the policy after the lock is applied, so Microsoft advises understanding the impact first.

**Trailwright implementation choice:** Treat Preservation Lock as a deliberate, reviewed change applied only after the retention policy is validated.

## Related pages

- [Purview Audit retention](/foundation/controls/purview-audit-retention/)
- [Immutable storage and Preservation Lock](/foundation/controls/immutable-storage-and-preservation-lock/)
- [US FSI baseline](/foundation/regulatory/us-fsi-baseline/)
