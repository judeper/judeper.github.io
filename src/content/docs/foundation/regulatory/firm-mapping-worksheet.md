---
title: Firm-Owned Regulatory Mapping Worksheet
description: Blank, institution-owned template for mapping US FSI regulatory obligations to Trailwright control objectives and technical evidence without external regulator content.
page_kind: regulatory
legal_status: informational
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-16"
claim_bearing: false
---

> **Notice-only regulatory boundary:** Project Trailwright does not access, link to, quote, paraphrase, or evaluate compliance with FINRA rules or finra.org content. Broker-dealer firms subject to FINRA oversight must consult official FINRA publications and qualified legal or compliance counsel directly.

## How Regulated Firms Use This Worksheet

1. **Trailwright** publishes reusable technical control objectives, read-only evidence collectors, and documented limitations.
2. **Your Legal / Compliance team** independently identifies applicable statutes, binding rules, supervisory guidance, and state bulletins using authorized internal processes.
3. **Your Governance Lead** maps those firm-identified obligations to Trailwright control IDs and scripts in a **firm-controlled register** (outside Trailwright).
4. **Your Technical & Internal Audit teams** collect sanitized evidence, check `coverage_status`, and record independent supervisory conclusions.

## Mandatory Eight-Field Mapping Schema

Every regulatory mapping maintained inside your institution should populate all eight fields so implementation choices are never conflated with binding legal requirements:

| # | Field | Purpose |
|---|---|---|
| 1 | **Authority** | Issuing agency, state regulator, or self-regulatory organization (identified by firm counsel) |
| 2 | **Legal status** | `statute`, `binding-rule`, `supervisory-guidance`, `examiner-resource`, `proposal`, `model-bulletin-state-adoption`, `withdrawn-guidance`, `rfi`, or `informational` |
| 3 | **Applicability** | Institution charter, asset-size threshold (for example, banks above $30B), or state adoption status |
| 4 | **Effective / as-of date** | Effective date, compliance deadline, or version date verified by firm counsel |
| 5 | **Control objective** | What governance outcome the firm is establishing (for example, audit retention, least-privilege access, human oversight) |
| 6 | **Implementation choice** | Specific Microsoft control and Trailwright solution slug selected by the firm |
| 7 | **Evidence limitations** | Known API scope, pagination, runtime-visibility, or product caveats (for example, Cowork Purview limitations) |
| 8 | **Firm validation required** | Independent reviewer role, testing frequency, exception process, and sign-off owner |

## Blank Institution-Specific Starter Matrix

Copy this table into your institution's GRC platform or internal compliance register. Leave Trailwright strictly as the technical evidence reference.

| Institution Type | Priority Governance Area (Firm-Scoped) | Authority & Legal Status *(Firm-Filled)* | Applicability & Effective Date *(Firm-Filled)* | Candidate Trailwright Control / Solution | Known Evidence Limitation | Responsible Reviewer *(Firm-Filled)* |
|---|---|---|---|---|---|---|
| **Banks** | AI inventory, consequence-based autonomy, third-party dependence, operational resilience, independent challenge | *(Insert firm-verified federal/state banking citations; note OCC 2026-13 / Fed SR 26-2 exclude GenAI/agentic AI)* | *(Charter / asset tier)* | [Agent Registry Automation](/solutions/agent-registry-automation/), [Model Risk Management Automation](/solutions/model-risk-management-automation/), [DR Testing Framework](/solutions/dr-testing-framework/) | Point-in-time config snapshot; does not prove runtime model behavior or shadow-AI absence | *(2nd Line / MRM / Internal Audit)* |
| **Broker-Dealers** | Books & records, communications supervision, approval authority, incident response, customer-information protection | *(Firm legal/compliance fills independently from authorized sources)* | *(Firm-verified effective dates & deadlines)* | [Audit Compliance Manager](/solutions/audit-compliance-manager/), [Microsoft 365 Copilot Audit & Retention Check](/solutions/m365-copilot-audit-retention-check/), [HITL Workflow Governance](/solutions/hitl-workflow-governance/) | Verifies retention/audit config and 24h aggregate count; does not validate legal sufficiency of archive or supervisory review | *(Chief Compliance Officer / Supervisory Principal)* |
| **Investment Advisers** | Marketing claims, fiduciary & supervisory accountability, AI-supported recommendation oversight, customer-data safeguards | *(Firm legal/compliance fills independently — e.g., SEC Reg S-P incident-response & notification timelines)* | *(SEC / state RIA registration)* | [Microsoft 365 Copilot DLP & Sensitivity Audit](/solutions/m365-copilot-dlp-sensitivity-audit/), [Cross-Tenant External Sharing Governance](/solutions/cross-tenant-external-sharing-governance/), [Scope Drift Monitor](/solutions/scope-drift-monitor/) | DLP/label config does not establish prompt-level suitability or marketing-claim accuracy | *(CCO / Privacy & Security)* |
| **Insurers** | AI-supported underwriting/claims oversight, third-party models, state-specific supervisory expectations | *(Firm legal/compliance fills per adopted state bulletins — NAIC AI Model Bulletin requires state-by-state verification)* | *(Licensed states / lines of business)* | [Agent Intake Audit](/solutions/agent-intake/), [Content Moderation Monitor](/solutions/content-moderation-monitor/), [Compliance Dashboard Rollup](/solutions/compliance-dashboard/) | Technical config does not test underwriting fairness, bias, or state-filing compliance | *(Actuarial / Risk / State Compliance)* |

See also: [US FSI Regulatory Baseline](/foundation/regulatory/us-fsi-baseline/) | [FINRA Scope Notice](/foundation/regulatory/finra-scope-notice/) | [Control-to-Evidence Matrix](/solutions/control-evidence-matrix/).
