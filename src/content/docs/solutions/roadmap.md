---
title: Solutions Roadmap (Phase 3)
description: Transparent disposition of deferred legacy solution items and planned net-new live Microsoft 365 Copilot and Cowork solutions.
page_kind: roadmap
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-15"
claim_bearing: false
---

All technical solutions published under Project Trailwright require synthetic GA commercial lab execution and sanitized machine-output evidence before publication.

## Stage 2 Class-Based Intake Summary

- **Legacy `FSI-AgentGov-Solutions` (43 triaged):** All 43 solutions fall into the `prose-and-scripts` artifact class (`0` Dataverse `.zip` packages, `0` symlinks or reparse points, `0` secrets detected, MIT license provenance confirmed). One item (`finra-supervision-workflow`) is retired to the [FINRA Scope Notice](/foundation/regulatory/finra-scope-notice/) under the hard no-contact boundary, and one overlapping item (`unrestricted-agent-sharing-detector`) is consolidated into `#agent-sharing-access-restriction-detector`. The remaining **41 surviving solutions** are scheduled across Wave 3.1 (3 flagship candidates) and Waves 3.2+ (38 deferred items).
- **Legacy `FSI-CopilotGov-Solutions` (23 offline stubs retired):** All 23 offline-only legacy stubs are retired rather than migrated unverified — see [Retired & Out-of-Scope Index](/retired/#offline-stub) — and replaced in Phase 3 by **5–8 net-new live Microsoft 365 Copilot and Microsoft 365 Copilot Cowork governance scripts**.

## Wave 3.1 Flagship Solutions (Lab-Tested 2026-12-15 — Unlocks Cutover 4B)

### Surviving `FSI-AgentGov-Solutions` Hardening Candidates (3)

- <span id="audit-compliance-manager">**[Audit Compliance Manager](/solutions/audit-compliance-manager/)** (`audit-compliance-manager`)</span> — Lab-tested 2026-12-15; unified Exchange Online, Purview, and Power Platform BAP audit-configuration validator.
- <span id="conditional-access-automation">**[Conditional Access Automation](/solutions/conditional-access-automation/)** (`conditional-access-automation`)</span> — Lab-tested 2026-12-15; Microsoft Graph v1.0 Entra ID Conditional Access baseline exporter and posture summary.
- <span id="agent-access-monitor">**[Agent Access Monitor](/solutions/agent-access-monitor/)** (`agent-access-monitor`)</span> — Lab-tested 2026-12-15; Power Platform environment, connector DLP, and Entra app registration inventory.

### Net-New Live Microsoft 365 Copilot & Cowork Solutions (3 Wave 3.1 + 2 Wave 3.2)

- <span id="m365-copilot-readiness-audit">**[Microsoft 365 Copilot Readiness Audit](/solutions/m365-copilot-readiness-audit/)** (`m365-copilot-readiness-audit`)</span> — Lab-tested 2026-12-15; live Microsoft Graph and SharePoint Online readiness and sharing posture collector (Wave 3.1).
- <span id="m365-copilot-dlp-sensitivity-audit">**[Microsoft 365 Copilot DLP & Sensitivity Audit](/solutions/m365-copilot-dlp-sensitivity-audit/)** (`m365-copilot-dlp-sensitivity-audit`)</span> — Lab-tested 2026-12-15; live Microsoft Purview sensitivity label and DLP policy posture auditor (Wave 3.1).
- <span id="m365-copilot-audit-retention-check">**[Microsoft 365 Copilot Audit & Retention Check](/solutions/m365-copilot-audit-retention-check/)** (`m365-copilot-audit-retention-check`)</span> — Lab-tested 2026-12-15; live Exchange Online and Purview unified audit (`CopilotInteraction` count only) and retention verifier (Wave 3.1).
- <span id="m365-copilot-license-access-audit">**[Microsoft 365 Copilot License & Access Audit](/solutions/m365-copilot-license-access-audit/)** (`m365-copilot-license-access-audit`)</span> — Lab-tested 2026-12-15; live Microsoft 365 Copilot license assignment and Entra access-review auditor (Wave 3.2).
- <span id="cowork-edge-browser-policy-check">**[Cowork Edge Browser Policy Check](/solutions/cowork-edge-browser-policy-check/)** (`cowork-edge-browser-policy-check`)</span> — Lab-tested 2026-12-15; live Microsoft Edge for Business and Cowork Intune browser-control policy verifier (Wave 3.2).

## Waves 3.2+ Deferred Surviving `FSI-AgentGov-Solutions` (38)

Each item below is triaged as `defer-phase-3` pending dependency locking, PowerShell hardening, and synthetic GA lab execution:

- <span id="action-confirmation-auditor">`action-confirmation-auditor`</span>
- <span id="agent-365-lifecycle-governance">**[Agent 365 Lifecycle Governance](/solutions/agent-365-lifecycle-governance/)** (`agent-365-lifecycle-governance`)</span> *(Lab-tested 2026-12-15, Wave 3.3)*
- <span id="agent-communication-restriction-detector">**[Agent Communication Restriction Detector](/solutions/agent-communication-restriction-detector/)** (`agent-communication-restriction-detector`)</span> *(Lab-tested 2026-12-15, Wave 3.3)*
- <span id="agent-cost-reporting">`agent-cost-reporting`</span>
- <span id="agent-eligibility-gateway">`agent-eligibility-gateway`</span>
- <span id="agent-intake">`agent-intake`</span>
- <span id="agent-knowledge-source-scanner">`agent-knowledge-source-scanner`</span>
- <span id="agent-observability-foundation">`agent-observability-foundation`</span>
- <span id="agent-registry-automation">`agent-registry-automation`</span>
- <span id="agent-sharing-access-restriction-detector">**[Agent Sharing & Access Restriction Detector](/solutions/agent-sharing-access-restriction-detector/)** (`agent-sharing-access-restriction-detector`)</span> *(Lab-tested 2026-12-15, Wave 3.3; consolidates legacy `unrestricted-agent-sharing-detector`)*
- <span id="coi-testing">`coi-testing`</span>
- <span id="compliance-dashboard">`compliance-dashboard`</span>
- <span id="content-moderation-monitor">`content-moderation-monitor`</span>
- <span id="copilot-agent-inventory">**[Copilot Agent Inventory](/solutions/copilot-agent-inventory/)** (`copilot-agent-inventory`)</span> *(Lab-tested 2026-12-15, Wave 3.2)*
- <span id="copilot-billing-governance">`copilot-billing-governance`</span>
- <span id="copilot-studio-analytics">`copilot-studio-analytics`</span>
- <span id="credential-oversharing-detector">**[Credential Oversharing Detector](/solutions/credential-oversharing-detector/)** (`credential-oversharing-detector`)</span> *(Lab-tested 2026-12-15, Wave 3.3)*
- <span id="cross-solution-integration">`cross-solution-integration`</span>
- <span id="cross-tenant-external-sharing-governance">**[Cross-Tenant External Sharing Governance](/solutions/cross-tenant-external-sharing-governance/)** (`cross-tenant-external-sharing-governance`)</span> *(Lab-tested 2026-12-15, Wave 3.3)*
- <span id="deny-event-correlation-report">`deny-event-correlation-report`</span>
- <span id="dr-testing-framework">`dr-testing-framework`</span>
- <span id="early-release-validation">`early-release-validation`</span>
- <span id="environment-lifecycle-management">**[Environment Lifecycle Management Audit](/solutions/environment-lifecycle-management/)** (`environment-lifecycle-management`)</span> *(Lab-tested 2026-12-15, Wave 3.2)*
- <span id="eval-gate">`eval-gate`</span>
- <span id="file-upload-security">`file-upload-security`</span>
- <span id="generative-ai-config-auditor">`generative-ai-config-auditor`</span>
- <span id="hallucination-tracker">`hallucination-tracker`</span>
- <span id="hitl-workflow-governance">`hitl-workflow-governance`</span>
- <span id="inactivity-timeout-enforcement">**[Inactivity Timeout Enforcement (Audit)](/solutions/inactivity-timeout-enforcement/)** (`inactivity-timeout-enforcement`)</span> *(Lab-tested 2026-12-15, Wave 3.3)*
- <span id="message-center-monitor">**[Message Center Monitor](/solutions/message-center-monitor/)** (`message-center-monitor`)</span> *(Lab-tested 2026-12-15, Wave 3.3)*
- <span id="mime-type-restrictions">`mime-type-restrictions`</span>
- <span id="model-risk-management-automation">`model-risk-management-automation`</span>
- <span id="pipeline-governance-cleanup">`pipeline-governance-cleanup`</span>
- <span id="rag-source-validator">`rag-source-validator`</span>
- <span id="scope-drift-monitor">`scope-drift-monitor`</span>
- <span id="segregation-detector">`segregation-detector`</span>
- <span id="session-security-configurator">**[Session Security Configurator (Audit)](/solutions/session-security-configurator/)** (`session-security-configurator`)</span> *(Lab-tested 2026-12-15, Wave 3.3)*
- <span id="work-iq-usage-detection">`work-iq-usage-detection`</span>

## Retired Legacy `FSI-CopilotGov-Solutions` Offline Stubs (23)

All 23 offline stubs from `FSI-CopilotGov-Solutions` are retired (`04-finra-supervision-workflow` maps to the [FINRA Scope Notice](/foundation/regulatory/finra-scope-notice/), and `13-dora-resilience-monitor` maps to [Retired Out-of-Scope Surfaces](/retired/#out-of-scope)):

- <span id="retired-01-copilot-readiness-scanner">`01-copilot-readiness-scanner`</span> — replaced by `#m365-copilot-readiness-audit`
- <span id="retired-02-oversharing-risk-assessment">`02-oversharing-risk-assessment`</span> — replaced by `#m365-copilot-readiness-audit`
- <span id="retired-03-sensitivity-label-auditor">`03-sensitivity-label-auditor`</span> — replaced by `#m365-copilot-dlp-sensitivity-audit`
- <span id="retired-05-dlp-policy-governance">`05-dlp-policy-governance`</span> — replaced by `#m365-copilot-dlp-sensitivity-audit`
- <span id="retired-06-audit-trail-manager">`06-audit-trail-manager`</span> — replaced by `#m365-copilot-audit-retention-check`
- <span id="retired-07-conditional-access-automation">`07-conditional-access-automation`</span> — consolidated into `#conditional-access-automation`
- <span id="retired-08-license-governance-roi">`08-license-governance-roi`</span> — replaced by `#m365-copilot-license-access-audit`
- <span id="retired-09-feature-management-controller">`09-feature-management-controller`</span> — retired offline stub
- <span id="retired-10-connector-plugin-governance">`10-connector-plugin-governance`</span> — retired offline stub
- <span id="retired-11-risk-tiered-rollout">`11-risk-tiered-rollout`</span> — retired offline stub
- <span id="retired-12-regulatory-compliance-dashboard">`12-regulatory-compliance-dashboard`</span> — retired offline stub
- <span id="retired-14-communication-compliance-config">`14-communication-compliance-config`</span> — retired offline stub
- <span id="retired-15-pages-notebooks-gap-monitor">`15-pages-notebooks-gap-monitor`</span> — replaced by `#m365-copilot-audit-retention-check`
- <span id="retired-16-item-level-oversharing-scanner">`16-item-level-oversharing-scanner`</span> — replaced by `#m365-copilot-readiness-audit`
- <span id="retired-17-sharepoint-permissions-drift">`17-sharepoint-permissions-drift`</span> — replaced by `#m365-copilot-readiness-audit`
- <span id="retired-18-entra-access-reviews">`18-entra-access-reviews`</span> — replaced by `#m365-copilot-license-access-audit`
- <span id="retired-19-copilot-tuning-governance">`19-copilot-tuning-governance`</span> — retired offline stub
- <span id="retired-20-generative-ai-model-governance-monitor">`20-generative-ai-model-governance-monitor`</span> — retired offline stub
- <span id="retired-21-cross-tenant-agent-federation-auditor">`21-cross-tenant-agent-federation-auditor`</span> — retired offline stub
- <span id="retired-22-pages-notebooks-retention-tracker">`22-pages-notebooks-retention-tracker`</span> — replaced by `#m365-copilot-audit-retention-check`
- <span id="retired-23-copilot-studio-lifecycle-tracker">`23-copilot-studio-lifecycle-tracker`</span> — consolidated into `#agent-365-lifecycle-governance`

