---
title: "Microsoft Purview DLP Direct-Upload Limitation for Copilot Cowork"
description: "Microsoft Purview DLP for the Microsoft Copilot, Copilot Chat, and Copilot Cowork policy location cannot scan the contents of files uploaded directly into prompts; it evaluates only prompt text."
page_kind: control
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
  - purview-dlp-copilot-cowork
  - purview-ai-copilot-cowork
---

## Scope note

Microsoft describes Copilot Cowork as part of Microsoft 365 Copilot. Cowork introduces long-running, multi-step work across apps, and Microsoft states that this model can result in different behaviors and feature support. For that reason, Microsoft documents the Microsoft Purview capabilities for Cowork separately. This page follows that separation.

## Direct-upload DLP limitation

Users can upload files when they craft a prompt for Microsoft 365 Copilot and Cowork to analyze. Microsoft Purview Data Loss Prevention (DLP) for the Microsoft Copilot, Copilot Chat, and Copilot Cowork policy location cannot scan the contents of files uploaded directly into prompts. Evaluation of the uploaded file for sensitive data does not occur. DLP checks only the text typed directly into the prompt itself.

## What the policy location supports for Cowork

| Control | Cowork status | Notes |
| --- | --- | --- |
| Restrict external web search when prompt text contains configured sensitive information types (SITs) | Supported | Requires a tenant E5 license. |
| Restrict processing of sensitive prompts | Supported (preview) | Only out-of-the-box and custom SITs are currently supported. |
| Exclude files and emails with selected sensitivity labels from being processed | Supported | Requires a tenant E5 license. See coverage below. |
| Block external email from being processed | Not yet supported (preview) | See below. |
| Customize the link in Copilot policy tips | Not yet supported | Microsoft states this is not yet supported for Cowork. |

### Sensitivity label coverage

- Covered content is file items that are stored or actively open, and emails sent on or after January 1, 2025.
- Calendar invites are not supported.
- Identified items can still appear in the citations of a response, but Copilot and Cowork do not access or use the content of the item in the response.
- You cannot use both the "content contains sensitive information types" and "content contains sensitivity labels" conditions in the same rule. You can create a separate rule for each condition in the same policy.

### External email control is not available for Cowork

The external email control (preview) applies to Microsoft 365 Copilot and Copilot Chat only. It evaluates email metadata, specifically the sender domain compared against the tenant's accepted domains, and does not inspect the email body. It excludes received external email from grounding, summarization, and citation. It is therefore an inbound grounding exclusion, not an outbound-email control. Microsoft states that blocking external email is not yet supported for Cowork.

### Operational behavior

- The policy location is available only in the Custom policy template. Selecting it disables all other locations for that policy.
- Policy simulation mode is available for Microsoft 365 Copilot and Cowork.
- Updates to a DLP policy can take up to four hours to reflect in the Copilot and Cowork experiences.

## Purview visibility and coverage boundaries for Cowork

- **Activity Explorer:** Interactions from Cowork display in Activity Explorer on the `AI activities` tab in Data Security Posture Management (DSPM) and DSPM for AI (classic). They do not display in the `Apps and agents` dashboard or on the `AI observability` page.
- **Unsupported for Cowork interactions:** Data classification and Compliance Manager.
- **Supported for Cowork interactions:** DSPM and DSPM for AI (classic), Auditing, Sensitivity labels, Encryption without sensitivity labels, Data loss prevention, Insider Risk Management, Communication compliance, eDiscovery, and Data Lifecycle Management.

## Obligation classification and rollout recommendation

**Classification: Trailwright implementation choice.** The rollout recommendations below are Trailwright editorial engineering guidance and are not a legal or regulatory mandate.

- Trailwright recommends starting DLP rollout in simulation mode, which Microsoft documents as available for Microsoft 365 Copilot and Cowork.
- Because DLP for this location checks only prompt text and cannot scan directly uploaded files, Trailwright recommends pairing DLP prompt controls with sensitivity labels and complementary governance controls rather than relying on DLP prompt scanning for uploaded files.

## Evidence provenance

Evidence cutoff date: `2026-12-13`. Both records were retrieved on `2026-12-15`.

| Evidence ID | Source date | Learn URL | Section headings relied on |
| --- | --- | --- | --- |
| `purview-dlp-copilot-cowork` | `2026-12-09` | https://learn.microsoft.com/en-us/purview/dlp-microsoft365-copilot-location-learn-about | "Files uploaded in prompts"; "Licensing"; "Block sensitive information types in web search"; "Block sensitive information types in prompts"; "Block files and emails with sensitivity labels from being processed"; "Block external email from being processed (preview)"; "Customize the link in Copilot policy tips"; "Availability" |
| `purview-ai-copilot-cowork` | `2026-11-09` | https://learn.microsoft.com/en-us/purview/ai-copilot-cowork | "Capabilities supported"; "DSPM and DSPM for AI (classic)" |
