---
title: Lab-Validated US FSI Solutions
description: Phase 3 lab-validated governance solutions for Copilot Studio, Microsoft Agent 365, Microsoft 365 Copilot, and Copilot Cowork.
page_kind: hub
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-16"
claim_bearing: false
---

All technical solutions published here are **read-only**, executed interactively in a dedicated synthetic GA commercial tenant, backed by sanitized JSON/CSV outputs and SHA-256 manifests, and make **no compliance determination**.

## Evidence Completeness Contract (Schema v2.0) & Examiner Boundaries

Every collector invokes `solutions/_common/TrailwrightEvidence.psm1`, which writes a normalized v2.0 manifest (`run_id`, `started_utc`, `completed_utc`, `collector_version`, `source_commit`, `api_version`, `query_scope`, `items_seen`, `items_emitted`, `pages_read`, `retry_count`, `items_skipped`, `errors`, `redaction_policy_version`, `coverage_status`, and SHA-256 file hashes).

- **Strict completeness invariant:** `coverage_status` is **never** emitted as `complete` when pagination is unresolved, a permission fails, items are skipped, errors occur, or a collector runs as a bounded snapshot (`$top=100`). Bounded collectors report `partial`; dry-run fixtures report `unknown`.
- **What these collectors prove:** Point-in-time configuration state returned by documented read-only APIs for the authenticated principal's visible scope, plus cryptographic file integrity against the recorded SHA-256 manifest.
- **What these collectors do NOT prove:** Full-tenant completeness across unpaginated or permission-restricted objects, runtime enforcement effectiveness, absence of unmanaged/shadow agents, or regulatory compliance. Legal applicability and supervisory conclusions remain the regulated institution's responsibility.

## Start by Outcome: 8 Customer-Facing Playbooks

Instead of browsing 46 individual scripts, start with the governance outcome you need. Every playbook reuses shared read-only collectors without multiplying scripts per regulator:

| # | Playbook | Primary Audience | Core Collectors & Guides |
|---|---|---|---|
| 1 | **Examination Evidence Readiness** | Internal Audit / Examiner Prep | [Audit Compliance Manager](/solutions/audit-compliance-manager/), [Copilot Audit & Retention Check](/solutions/m365-copilot-audit-retention-check/), [Pagination & Drift-Diff](/solutions/drift-diff-and-pagination/), [Purview eDiscovery Matrix](/foundation/controls/purview-ediscovery-evidence-matrix/) |
| 2 | **Data Protection & Oversharing** | Security / Purview Admin | [Copilot Readiness Audit](/solutions/m365-copilot-readiness-audit/), [Copilot DLP & Sensitivity Audit](/solutions/m365-copilot-dlp-sensitivity-audit/), [SharePoint Restricted Content Discovery](/workplace/pillar-2-security/sharepoint-restricted-content-discovery/) |
| 3 | **Privacy & Incident Response (Reg S-P / 36-hr / 72-hr)** | Compliance / Risk / Legal | [Conditional Access Automation](/solutions/conditional-access-automation/), [Copilot DLP & Sensitivity Audit](/solutions/m365-copilot-dlp-sensitivity-audit/), [US FSI Regulatory Baseline](/foundation/regulatory/us-fsi-baseline/), [Firm Mapping Worksheet](/foundation/regulatory/firm-mapping-worksheet/) |
| 4 | **Books, Records & Retention** | Broker-Dealer / Adviser Compliance | [Purview Audit Retention](/foundation/controls/purview-audit-retention/), [Purview eDiscovery Matrix](/foundation/controls/purview-ediscovery-evidence-matrix/), [Copilot Audit & Retention Check](/solutions/m365-copilot-audit-retention-check/) |
| 5 | **Agent Inventory, Ownership & Privilege** | IT Admin / Platform Owner | [Copilot Agent Inventory](/solutions/copilot-agent-inventory/), [Agent Access Monitor](/solutions/agent-access-monitor/), [Microsoft Agent 365 Governance](/agents/agent-365-governance/) |
| 6 | **AI Adoption, Licensing & Cost Governance** | AI Program Manager / FinOps | [Copilot Chat & Licensing Matrix](/workplace/copilot-chat-license-governance-matrix/), [Agent Cost Reporting](/solutions/agent-cost-reporting/), [Copilot Studio Analytics](/solutions/copilot-studio-analytics/) |
| 7 | **Autonomous Work (Cowork) & Code Governance** | Security Architect / IT Admin | [Cowork Governance Delta](/workplace/cowork-governance-delta/), [Code Generation & Execution Governance](/workplace/copilot-code-governance/), [Cowork Edge Browser Controls](/workplace/pillar-2-security/cowork-edge-browser-controls/) |
| 8 | **State-Specific FSI Overlays (NYDFS / CO / NAIC)** | Compliance / Legal | [US FSI Regulatory Baseline](/foundation/regulatory/us-fsi-baseline/), [Post-Cutoff Watch Register](/foundation/regulatory/post-cutoff-watch/), [Firm Mapping Worksheet](/foundation/regulatory/firm-mapping-worksheet/) |

> **Reproducible evidence fixture:** See [`sample-evidence/`](https://github.com/judeper/judeper.github.io/tree/main/sample-evidence) in the repository for synthetic Schema v2.0 baseline/current JSON snapshots, SHA-256 manifests, and expected `Compare-TrailwrightEvidence.ps1` drift-diff outputs (`Added`, `Removed`, `Changed`, `Unchanged`, `Unknown`).

## Wave 3.1 Flagship Solutions (Lab-Tested 2026-12-15)

### Surviving `FSI-AgentGov-Solutions` Hardened Flagships (3)

| Solution | Scope | Status |
|---|---|---|
| [Audit Compliance Manager](/solutions/audit-compliance-manager/) | Exchange Online unified audit, Purview custom audit retention, Power Platform Managed Environments | Lab-tested (2026-12-15) |
| [Conditional Access Automation](/solutions/conditional-access-automation/) | Microsoft Graph v1.0 Conditional Access baseline export & MFA/legacy-auth summary | Lab-tested (2026-12-15) |
| [Agent Access Monitor](/solutions/agent-access-monitor/) | Power Platform environments, connector DLP policies, Entra app registrations | Lab-tested (2026-12-15) |

### Net-New Live Microsoft 365 Copilot & Cowork Solutions (3)

| Solution | Scope | Status |
|---|---|---|
| [Microsoft 365 Copilot Readiness Audit](/solutions/m365-copilot-readiness-audit/) | Graph v1.0 subscribed SKUs, SharePoint tenant sharing posture, site sampling | Lab-tested (2026-12-15) |
| [Microsoft 365 Copilot DLP & Sensitivity Audit](/solutions/m365-copilot-dlp-sensitivity-audit/) | Purview IPPSSession sensitivity labels, label policies, DLP policies & Copilot location | Lab-tested (2026-12-15) |
| [Microsoft 365 Copilot Audit & Retention Check](/solutions/m365-copilot-audit-retention-check/) | Exchange Online unified audit, 24h `CopilotInteraction` count (zero prompt text), retention policies | Lab-tested (2026-12-15) |

## Wave 3.2 Solutions (Lab-Tested 2026-12-15)

| Solution | Scope | Status |
|---|---|---|
| [Microsoft 365 Copilot License & Access Audit](/solutions/m365-copilot-license-access-audit/) | Graph v1.0 subscribed SKUs, aggregate licensed/disabled user counts (zero PII), Entra access-review definitions | Lab-tested (2026-12-15) |
| [Cowork Edge Browser Policy Check](/solutions/cowork-edge-browser-policy-check/) | Graph v1.0 Intune device configuration & MAM policies for Edge for Business / Cowork browser controls | Lab-tested (2026-12-15) |
| [Copilot Agent Inventory](/solutions/copilot-agent-inventory/) | Power Platform BAP environments + Entra app registrations & service principals | Lab-tested (2026-12-15) |
| [Environment Lifecycle Management Audit](/solutions/environment-lifecycle-management/) | Power Platform environment SKU distribution, Managed Environment ratio, security-group & region posture | Lab-tested (2026-12-15) |

## Wave 3.3 Solutions — Entra, Graph & BAP Governance (Lab-Tested 2026-12-15)

| Solution | Scope | Status |
|---|---|---|
| [Message Center Monitor](/solutions/message-center-monitor/) | Graph v1.0 `/admin/serviceAnnouncement/messages` filtered for Copilot, Agent, Purview & Power Platform changes | Lab-tested (2026-12-15) |
| [Cross-Tenant External Sharing Governance](/solutions/cross-tenant-external-sharing-governance/) | Graph v1.0 Entra cross-tenant access policies + SharePoint tenant sharing posture | Lab-tested (2026-12-15) |
| [Session Security Configurator (Audit)](/solutions/session-security-configurator/) | Graph v1.0 Conditional Access session controls (sign-in frequency, persistent browser, CAS/app-enforced) | Lab-tested (2026-12-15) |
| [Inactivity Timeout Enforcement (Audit)](/solutions/inactivity-timeout-enforcement/) | SharePoint idle session sign-out settings + Conditional Access sign-in frequency posture | Lab-tested (2026-12-15) |
| [Credential Oversharing Detector](/solutions/credential-oversharing-detector/) | Entra application client secrets & certificates — expired, multi-secret, and long-lived (>365d) sprawl | Lab-tested (2026-12-15) |
| [Agent Sharing & Access Restriction Detector](/solutions/agent-sharing-access-restriction-detector/) | Power Platform security-group environment boundaries + Entra open `appRoleAssignmentRequired=false` apps | Lab-tested (2026-12-15) |
| [Agent 365 Lifecycle Governance](/solutions/agent-365-lifecycle-governance/) | Ownerless Entra application registrations + unmanaged Power Platform environment lifecycle inventory | Lab-tested (2026-12-15) |
| [Agent Communication Restriction Detector](/solutions/agent-communication-restriction-detector/) | Power Platform connector DLP block coverage + Entra `authorizationPolicy` guest invite posture | Lab-tested (2026-12-15) |

## Wave 3.4 Solutions — Copilot Studio, RAG & Content Moderation (Lab-Tested 2026-12-16)

| Solution | Scope | Status |
|---|---|---|
| [Action Confirmation Auditor](/solutions/action-confirmation-auditor/) | Power Platform BAP connector DLP segregation + Entra CA MFA grant controls | Lab-tested (2026-12-16) |
| [Agent Knowledge Source Scanner](/solutions/agent-knowledge-source-scanner/) | Graph v1.0 SharePoint tenant sharing + site grounding exposure | Lab-tested (2026-12-16) |
| [Content Moderation Monitor](/solutions/content-moderation-monitor/) | Purview DLP policies, sensitivity labels + Power Platform connector DLP | Lab-tested (2026-12-16) |
| [File Upload Security Audit](/solutions/file-upload-security/) | SharePoint sharing/unmanaged-sync + Intune MAM policy audit | Lab-tested (2026-12-16) |
| [Generative AI Config Auditor](/solutions/generative-ai-config-auditor/) | Power Platform Managed Environments, DLP + Copilot/AI subscribed SKUs | Lab-tested (2026-12-16) |
| [HITL Workflow Governance Audit](/solutions/hitl-workflow-governance/) | Entra directory roles + ID Governance access-review definitions | Lab-tested (2026-12-16) |
| [RAG Source Validator](/solutions/rag-source-validator/) | SharePoint grounding sharing posture + Purview sensitivity label coverage | Lab-tested (2026-12-16) |
| [Work IQ Usage Detection](/solutions/work-iq-usage-detection/) | EXO unified audit ingestion, 24h `CopilotInteraction` count (zero prompt text) + Copilot SKUs | Lab-tested (2026-12-16) |

## Wave 3.5 Solutions — Billing, Analytics, Drift & SoD (Lab-Tested 2026-12-16)

| Solution | Scope | Status |
|---|---|---|
| [Agent Cost Reporting](/solutions/agent-cost-reporting/) | Graph v1.0 subscribed SKU consumption + Power Platform environment footprint | Lab-tested (2026-12-16) |
| [Copilot Billing Governance](/solutions/copilot-billing-governance/) | Subscribed SKU capability status + unassigned seat-capacity analysis | Lab-tested (2026-12-16) |
| [Copilot Studio Analytics](/solutions/copilot-studio-analytics/) | Power Platform Prod vs. Non-Prod tier breakdown + Entra app baseline | Lab-tested (2026-12-16) |
| [Compliance Dashboard Rollup](/solutions/compliance-dashboard/) | Cross-plane Entra CA, Power Platform Managed/DLP + EXO unified audit rollup | Lab-tested (2026-12-16) |
| [Deny Event Correlation Report](/solutions/deny-event-correlation-report/) | Entra CA block policies + Power Platform DLP blocked-connector posture | Lab-tested (2026-12-16) |
| [Scope Drift Monitor](/solutions/scope-drift-monitor/) | Graph v1.0 OAuth2 `AllPrincipals` consents + high-privilege scope sprawl | Lab-tested (2026-12-16) |
| [Segregation of Duties Detector](/solutions/segregation-detector/) | Entra directory-role overlap (aggregate multi-role counts; zero PII) | Lab-tested (2026-12-16) |

## Wave 3.6 Solutions — Intake, Registry, MRM & Pipelines (Lab-Tested 2026-12-16)

| Solution | Scope | Status |
|---|---|---|
| [Agent Eligibility Gateway](/solutions/agent-eligibility-gateway/) | Managed Environment + security-group boundary prerequisites + enabled SKUs | Lab-tested (2026-12-16) |
| [Agent Intake Audit](/solutions/agent-intake/) | Newly registered Entra apps (last 90d) + Power Platform environment intake | Lab-tested (2026-12-16) |
| [Agent Observability Foundation](/solutions/agent-observability-foundation/) | EXO unified audit, Purview custom audit retention + Graph service announcements | Lab-tested (2026-12-16) |
| [Agent Registry Automation](/solutions/agent-registry-automation/) | Cross-plane Entra apps, service principals + Power Platform catalog snapshot | Lab-tested (2026-12-16) |
| [Cross-Solution Integration Check](/solutions/cross-solution-integration/) | Cryptographic SHA-256 verifier across all Trailwright solution evidence manifests | Lab-tested (2026-12-16) |
| [Model Risk Management Automation](/solutions/model-risk-management-automation/) | MRM-style inventory inputs across app ownership, CA + Managed Environments (firm-owned governance choice; OCC 2026-13 / SR 26-2 exclude GenAI) | Lab-tested (2026-12-16) |
| [Pipeline Governance Cleanup Audit](/solutions/pipeline-governance-cleanup/) | Trial, Developer, Sandbox & Default unmanaged non-production hygiene | Lab-tested (2026-12-16) |

## Wave 3.7 Solutions — Testing, DR, Eval & Restrictions (Lab-Tested 2026-12-16)

| Solution | Scope | Status |
|---|---|---|
| [Conflict-of-Interest (COI) Testing Readiness](/solutions/coi-testing/) | Power Platform security-group isolation + Purview DLP segmentation readiness | Lab-tested (2026-12-16) |
| [DR Testing Framework Readiness](/solutions/dr-testing-framework/) | Power Platform regional distribution + Purview retention resilience baseline | Lab-tested (2026-12-16) |
| [Early Release Validation](/solutions/early-release-validation/) | Message Center major/action-required changes + non-prod validation environments | Lab-tested (2026-12-16) |
| [Eval Gate Readiness Check](/solutions/eval-gate/) | Pre-release control gate across CA, Managed Environments + connector DLP | Lab-tested (2026-12-16) |
| [Hallucination Tracker Readiness](/solutions/hallucination-tracker/) | Unified audit, Purview custom retention + SharePoint grounding scope readiness | Lab-tested (2026-12-16) |
| [MIME-Type Restrictions Audit](/solutions/mime-type-restrictions/) | SharePoint excluded sync extensions + Intune device configuration profiles | Lab-tested (2026-12-15) |

All **46 Project Trailwright solutions** (41 surviving `FSI-AgentGov-Solutions` + 5 net-new Microsoft 365 Copilot & Cowork solutions) are lab-tested and live. See the [Solutions Roadmap](/solutions/roadmap/) for legacy disposition and retired-stub mapping.
