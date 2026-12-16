---
title: Executive Overview (CISO & Governance Sponsors)
description: Three-minute orientation to Project Trailwright scope, value proposition, assurance boundaries, and institutional responsibilities for US FSI AI governance.
page_kind: guide
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-16"
surfaces:
  - microsoft-365-copilot
  - microsoft-365-copilot-cowork
  - copilot-studio-agents
  - microsoft-agent-365
azure_dependency: saas-only
necessity: optional-pattern
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: false
---

## Positioning in One Sentence

Project Trailwright is an **independent, unofficial US financial-services governance reference** that connects Microsoft AI control objectives to reproducible, read-only technical evidence—while explicitly documenting what automated collection cannot prove.

## What Risks This Helps You Govern (Four Surfaces Only)

1. **Microsoft 365 Copilot** — tenant sharing, sensitivity labels, Purview DLP, unified audit retention, and license/access posture.
2. **Microsoft 365 Copilot Cowork** — browser/Edge controls, spending-policy access boundaries, and documented Purview/DLP limitations.
3. **Copilot Studio Agents** — Power Platform Managed Environments, connector DLP boundaries, knowledge grounding, and lifecycle hygiene.
4. **Microsoft Agent 365** — Entra application/identity inventory, ownership coverage, OAuth scope drift, and lifecycle governance.

Out-of-scope surfaces (Azure AI Foundry, Fabric/Power BI, Dynamics 365, sovereign clouds, non-US regulators) are listed explicitly in the [Retired & Out-of-Scope Index](/retired/#out-of-scope).

## How Trailwright Differs from Official Microsoft Documentation

| Question | Official Microsoft Learn | Project Trailwright |
|---|---|---|
| How does the product feature work? | Authoritative product documentation | Links directly to Microsoft Learn; avoids duplicating product manuals |
| How do controls interact across Entra, Purview, and Power Platform? | Product-scoped guidance | Cross-surface US FSI control dependency mapping |
| What technical evidence can my team collect safely today? | Native admin portals and examples | 46 read-only PowerShell 7 collectors with PII sanitization, SHA-256 manifests, and v2.0 coverage metadata |
| What can automated evidence **not** prove? | Scattered across caveats | Mandatory **What This Proves / What This Does Not Prove** examiner boundaries on every solution |

## What Remains Your Institution's Responsibility

- **Regulatory interpretation and legal applicability:** Trailwright separates binding rules, non-binding supervisory guidance (for example, OCC Bulletin 2026-13 / Federal Reserve SR 26-2, which superseded SR 11-7 and exclude generative/agentic AI), proposals, and implementation choices. Legal counsel must validate applicability for your charter.
- **FINRA hard boundary:** Project Trailwright does not access, link to, quote, paraphrase, or evaluate compliance with FINRA rules or finra.org content. Broker-dealer firms subject to FINRA oversight must consult official FINRA publications and qualified legal or compliance counsel directly. Maintain broker-dealer mappings in your own register using the blank [Firm-Owned Regulatory Mapping Worksheet](/foundation/regulatory/firm-mapping-worksheet/).
- **Supervisory validation and examination submissions:** Read-only scripts verify point-in-time configuration state, not runtime enforcement effectiveness or compliance status.

## Next Steps by Role

- **AI Governance Lead:** Open the [Control-to-Evidence Matrix](/solutions/control-evidence-matrix/).
- **Compliance & Risk:** Download/copy the [Firm-Owned Regulatory Mapping Worksheet](/foundation/regulatory/firm-mapping-worksheet/).
- **Microsoft CSA / Cloud Architect:** Review the [Lab-Validated Solutions Hub](/solutions/) and [Pagination & Local Drift-Diff Guide](/solutions/drift-diff-and-pagination/).
- **Internal Audit:** Review the [Evidence Completeness Contract (v2.0)](/solutions/#evidence-completeness-contract-schema-v20--examiner-boundaries) and [Responsibility Matrix (RACI)](/foundation/responsibility-matrix/).
