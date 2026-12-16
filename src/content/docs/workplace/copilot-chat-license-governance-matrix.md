---
title: "Copilot Chat & Licensing Governance Matrix"
description: "How governance, grounding, PAYG billing, and Microsoft Purview protections differ across unlicensed Copilot Chat, licensed Microsoft 365 Copilot, and standalone Copilot users."
page_kind: guide
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-16"
surfaces:
  - microsoft-365-copilot
  - microsoft-365-copilot-cowork
azure_dependency: saas-only
necessity: required
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: false
---

> **Status:** `GA baseline (verified 2026-12-16; US commercial cloud)`

## What decision does this support?

US FSI teams routinely assume "unlicensed Copilot Chat" means zero organizational data exposure or zero Purview coverage — or conversely that pay-as-you-go (PAYG) replaces prerequisite licenses. Use this matrix to set separate access, billing, DLP, and eDiscovery controls for all three user cohorts before broadening rollout.

## The three Copilot user personas

| Dimension | 1. Unlicensed Copilot Chat *(eligible Microsoft 365 user, no Copilot add-on)* | 2. Licensed Microsoft 365 Copilot *(add-on + eligible Microsoft 365 base)* | 3. Standalone Copilot *(Dec 1, 2026 offering without Microsoft 365 base)* |
|---|---|---|---|
| **Authentication** | Organizational Entra ID sign-in with qualifying business subscription | Organizational Entra ID sign-in + Copilot license | Organizational Entra ID sign-in + standalone Copilot license |
| **Web grounding** | Available (governed by web-search policy) | Available (governed by web-search policy) | Available (governed by web-search policy) |
| **Work IQ grounding** | Limited — uploaded files and eligible app contexts only (does not search all organizational files by default) | Broad Microsoft 365 work context (Exchange, SharePoint, OneDrive, Teams within user permissions) | Depends on separately licensed Microsoft 365 services |
| **File uploads** | Supported in applicable experiences | Supported | Supported |
| **Agents & PAYG** | Limited; eligible Copilot Studio agents metered via PAYG | Broad agent availability; additional consumption services may draw credits | Includes Cowork and Code; Microsoft 365 app integration requires applicable Microsoft 365 services |
| **Cowork & Copilot Code** | **Not eligible** without Copilot entitlement | Eligible (subject to spending policy) | Eligible (subject to spending policy) |
| **Purview Audit & Retention** | Supported for Copilot interactions | Supported for Copilot interactions | Supported where applicable Purview licensing exists |
| **Purview DLP & Labels** | Prompt and label-based controls supported *(verify license entitlements)* | Core + licensed Purview capabilities | Verify Purview entitlement independently |
| **eDiscovery** | Copilot interactions searchable in user mailbox | Copilot interactions + Work IQ artifacts searchable | Verify custodian mailbox & eDiscovery license |
| **DSPM for AI / Comm. Compliance** | Activity/risk visibility where licensed | Full integrated work-data governance where licensed | Verify Purview suite licensing |

## PAYG billing boundary

- **PAYG is not a license substitute:** Microsoft requires a Copilot entitlement for Cowork and Copilot Code; PAYG meters consumption on eligible agents/services rather than granting base add-on rights.
- **What Cost Management APIs expose:** Credit consumption and spending-policy definitions — **not** invoices, unit prices, or currency-denominated forecasts.

## What must be configured or checked?

1. Inventory all three cohorts separately (do not lump unlicensed Chat users into "no Copilot footprint").
2. Evaluate web-grounding policy for **both** unlicensed Copilot Chat and licensed Copilot.
3. Verify Purview add-on/E5 licensing for every cohort before assuming DSPM for AI, Communication Compliance, Insider Risk, or Compliance Manager apply.
4. Separate agent PAYG billing policies from Cowork spending policies.

## What evidence should exist — and what does it not establish?

- **Observable evidence:** Entra license assignments (`copilot-agent-inventory`, `agent-cost-reporting`), Purview audit ingestion heartbeat (`m365-copilot-audit-retention-check`), DLP policy inventory (`m365-copilot-dlp-sensitivity-audit`), and Cost Management policy exports.
- **What this does not establish:** That an unlicensed user cannot paste or upload sensitive content into Copilot Chat, that every Purview capability is licensed for every cohort, or that credit limits act as hard real-time access blocks.

## What to do next

- Review [Cowork Governance Delta](/workplace/cowork-governance-delta/) for spending-policy access rules.
- Review [Purview eDiscovery Evidence Matrix](/foundation/controls/purview-ediscovery-evidence-matrix/) to verify custodian collection across cohorts.
- Consult [Microsoft Learn: How Copilot Chat works with and without a license](https://support.microsoft.com/en-us/microsoft-365-copilot/how-copilot-chat-works-with-and-without-a-microsoft-365-copilot-license) and [Microsoft Purview support for Microsoft 365 Copilot](https://learn.microsoft.com/en-us/purview/ai-m365-copilot) for current SKU prerequisites.
