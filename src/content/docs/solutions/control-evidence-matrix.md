---
title: Control-to-Evidence Matrix
description: Traceability matrix mapping US FSI governance control objectives across all four Microsoft AI surfaces to Trailwright read-only scripts, artifacts, limitations, and reviewer roles.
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

Every row below connects a **control objective** to its **Trailwright read-only collector**, the **evidence artifact** emitted under Schema v2.0 (`sanitized-output.json`, `summary.csv`, `manifest.sha256.json`), the **primary limitation** an examiner must know upfront, and the **responsible reviewer role**.

> **Assurance boundary:** A passing script run and valid SHA-256 manifest establish file integrity and point-in-time configuration state within visible API scope—not full-tenant completeness (`coverage_status: partial` when bounded) or regulatory compliance.

## Cross-Surface Control Traceability

| Control Domain | Governed Surfaces | Primary Trailwright Collectors | Observable Evidence | Primary Limitation (Unobservable by Collector) | Responsible Reviewer |
|---|---|---|---|---|---|
| **Audit & Retention** | Microsoft 365 Copilot, Cowork, Agents | [Audit Compliance Manager](/solutions/audit-compliance-manager/), [Microsoft 365 Copilot Audit & Retention Check](/solutions/m365-copilot-audit-retention-check/), [Agent Observability Foundation](/solutions/agent-observability-foundation/) | Unified audit ingestion state, custom Purview audit retention policies, 24h `CopilotInteraction` aggregate count | Does not inspect prompt/response text, verify legal sufficiency of retention, or cover unsupported Cowork dashboard events | Compliance / Records Management |
| **Data Protection & Grounding** | Microsoft 365 Copilot, Cowork, Copilot Studio | [Microsoft 365 Copilot DLP & Sensitivity Audit](/solutions/m365-copilot-dlp-sensitivity-audit/), [Agent Knowledge Source Scanner](/solutions/agent-knowledge-source-scanner/), [RAG Source Validator](/solutions/rag-source-validator/), [Content Moderation Monitor](/solutions/content-moderation-monitor/) | Purview sensitivity labels, DLP policies, SharePoint tenant/site sharing posture, Power Platform connector DLP | Does not prove row-level Dataverse effective access or runtime DLP blocking; Cowork does not support Purview data classification / Compliance Manager | Information Security / DLP Owner |
| **Identity, Access & Session Security** | All 4 surfaces | [Conditional Access Automation](/solutions/conditional-access-automation/), [Session Security Configurator](/solutions/session-security-configurator/), [Inactivity Timeout Enforcement](/solutions/inactivity-timeout-enforcement/), [Credential Oversharing Detector](/solutions/credential-oversharing-detector/), [Segregation of Duties Detector](/solutions/segregation-detector/) | Entra CA MFA/block/session policies, SharePoint idle sign-out, app secret/cert expiry sprawl, aggregate multi-role counts | Does not verify effective access across every runtime context or conditional device state | IAM / Entra Security Lead |
| **Agent Inventory & Lifecycle** | Copilot Studio, Microsoft Agent 365 | [Copilot Agent Inventory](/solutions/copilot-agent-inventory/), [Agent Registry Automation](/solutions/agent-registry-automation/), [Agent 365 Lifecycle Governance](/solutions/agent-365-lifecycle-governance/), [Agent Intake Audit](/solutions/agent-intake/), [Model Risk Management Automation](/solutions/model-risk-management-automation/) | Paginated Power Platform environments, Entra apps & service principals, ownerless app counts, 90-day intake | Does not discover unmanaged/shadow agents outside Entra/BAP or evaluate runtime orchestration safety | AI Governance Lead / Platform Owner |
| **Environment & Connector Isolation** | Copilot Studio, Microsoft Agent 365 | [Environment Lifecycle Management](/solutions/environment-lifecycle-management/), [Agent Access Monitor](/solutions/agent-access-monitor/), [Agent Sharing & Access Restriction Detector](/solutions/agent-sharing-access-restriction-detector/), [Agent Communication Restriction Detector](/solutions/agent-communication-restriction-detector/), [Pipeline Governance Cleanup](/solutions/pipeline-governance-cleanup/) | Managed Environment protection level, security-group boundaries, blocked vs. confidential connectors, non-prod hygiene | Does not inspect individual topic logic, custom HTTP connector payloads, or Power Automate runtime calls | Power Platform Admin / Risk |
| **Cowork & Endpoint Controls** | Microsoft 365 Copilot Cowork | [Cowork Edge Browser Policy Check](/solutions/cowork-edge-browser-policy-check/), [File Upload Security Audit](/solutions/file-upload-security/), [MIME-Type Restrictions Audit](/solutions/mime-type-restrictions/) | Intune device configuration & MAM policies, SharePoint unmanaged sync & excluded file extensions | Does not verify local endpoint enforcement on unmanaged devices or direct-upload DLP bypasses | Endpoint / Intune Security |
| **Licensing, Billing & Drift** | Microsoft 365 Copilot, Copilot Studio | [Microsoft 365 Copilot License & Access Audit](/solutions/m365-copilot-license-access-audit/), [Agent Cost Reporting](/solutions/agent-cost-reporting/), [Copilot Billing Governance](/solutions/copilot-billing-governance/), [Scope Drift Monitor](/solutions/scope-drift-monitor/) | Subscribed SKU counts, unassigned capacity, OAuth2 `AllPrincipals` high-privilege scope grants | Spending-policy membership grants Cowork access; credit limits alone do not deny access | FinOps / AI Governance Lead |
| **Testing, DR & Evidence Integrity** | All 4 surfaces | [Cross-Solution Integration Check](/solutions/cross-solution-integration/), [COI Testing Readiness](/solutions/coi-testing/), [DR Testing Framework](/solutions/dr-testing-framework/), [Early Release Validation](/solutions/early-release-validation/), [Eval Gate](/solutions/eval-gate/) | Cross-manifest SHA-256 verification, regional environment distribution, Message Center major changes | Hash verification confirms file integrity after collection—not source-system completeness | Internal Audit / Release Governance |

For longitudinal change tracking between two snapshots, use the local read-only comparator in [Pagination & Local Drift-Diff Guide](/solutions/drift-diff-and-pagination/).
