---
title: Lab-Validated US FSI Solutions
description: Phase 3 lab-validated governance solutions for Copilot Studio, Microsoft Agent 365, Microsoft 365 Copilot, and Copilot Cowork.
page_kind: hub
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-15"
claim_bearing: false
---

All technical solutions published here are **read-only**, executed interactively in a dedicated synthetic GA commercial tenant, backed by sanitized JSON/CSV outputs and SHA-256 manifests, and make **no compliance determination**.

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

See the [Solutions Roadmap](/solutions/roadmap/) for Wave 3.4+ deferred solutions and legacy disposition mapping.
