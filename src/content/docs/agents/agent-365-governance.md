---
title: Microsoft Agent 365 Core Governance
description: Core governance patterns for Microsoft Agent 365 covering capabilities, CLI blueprint onboarding, observability, and Frontier scope boundaries.
page_kind: guide
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-13"
surfaces:
  - microsoft-agent-365
azure_dependency: azure-supporting-service
necessity: optional-pattern
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: true
evidence_ids:
  - ms-a365-overview
  - ms-a365-onboarding-cli
  - ms-a365-sync-azure-monitor
  - ms-a365-sdk
---

## Scope note

This page summarizes what Microsoft Learn documents as of the `2026-12-13` evidence cutoff. Recorded `source_date` values: `ms-a365-overview` `2026-12-03` (the captured page body prints "Last updated on 2026-12-09"), `ms-a365-onboarding-cli` `2026-12-08`, `ms-a365-sync-azure-monitor` `2026-11-17`, `ms-a365-sdk` `2026-12-08`. Evidence is informational. Prerequisites differ per capability; no single Azure subscription prerequisite applies to all of Agent 365.

## Capabilities

Microsoft describes Agent 365 as the observability platform for AI, built on four pillars: management, governance, security, and business value.

- **Management:** the agent registry in the Microsoft 365 admin center lists agents from Microsoft, partners, and your own teams, with owner, usage, and risk information. Agent Map groups agents by platform.
- **Governance:** clear agent ownership, approval workflows, access controls, policy templates, and activity records; Microsoft Purview keeps a record of agent activity.
- **Security:** risk signals from Microsoft Defender, Microsoft Entra, and Microsoft Purview appear in the registry; a risky agent can be blocked.
- **Business value:** the Agent overview page and cost management show usage and Copilot Credits.

![Microsoft 365 admin center — Agent 365 All agents Registry view showing Total, At risk, Without owners, and Local agents counters alongside Registry, Requests, and Shadow AI tabs](/images/tw-agent365-registry-2026-12-16-ownership-01.png)

*Synthetic Microsoft lab tenant capture (`2026-12-16`): **Microsoft 365 admin center → Agents → All agents (Agent 365)** filtered to Microsoft-published agents, highlighting `Registry`, `Requests`, and `Shadow AI` views plus the `At risk`, `Without owners`, and `Local agents` governance counters.*

### Availability and licensing

Agent 365 is generally available for the Commercial segment on a per-user basis. The overview page states that Microsoft Agent 365 "works best when using Microsoft E5 as a pre-requisite" and that at least one user must be licensed with a qualifying Microsoft Agent 365 license to enable Agent 365.

## CLI blueprint onboarding

The Agent 365 CLI creates the Microsoft Entra identity objects for an agent and registers it with Agent 365. Microsoft recommends starting with one nonproduction agent. The documented config-free workflow creates an agent identity blueprint, an agent identity, delegated permission grants for on-behalf-of (OBO) authentication, an Agent 365 registration, and an `a365.generated.config.json` file.

Prerequisites documented for this walkthrough:

- A Microsoft tenant with Agent 365 enabled (nonproduction recommended)
- An Azure subscription in the same tenant, with the Contributor role
- At least the Agent ID Developer role in Microsoft Entra ID
- A Global Administrator available to grant OAuth permissions (otherwise the CLI provides consent URLs)
- Application Administrator or Global Administrator if using service-to-service (S2S) authentication
- .NET 10 or later, the Azure CLI, and the Agent 365 CLI

Run `a365 setup requirements` to validate prerequisites and `a365 setup all` with `--dry-run` to preview changes. Microsoft states not to modify the Microsoft-managed Agent 365 CLI application, and that config-free setup assumes the agent is hosted externally and creates no Azure hosting resources.

## Observability

- Within Agent 365, observability data is kept for 30 days and then deleted automatically.
- The Agent 365 SDK documentation states that observability uses the separate Microsoft OpenTelemetry Distro; Agent 365 SDK 3.0 does not publish the Agent 365 Observability SDK packages. The SDK provides identity, tooling, and notifications.

### Optional Azure Monitor sync (preview)

Agent activity sync is a preview feature that sends OpenTelemetry traces to Application Insights in your own Azure subscription. It is optional; Azure Monitor charges apply to your subscription, and retention follows your Log Analytics workspace settings. It is available to all users for first-party agents, while third-party agents require a Microsoft Agent 365 or Microsoft 365 E7 license. Setup requires the Global Administrator role in the Microsoft 365 admin center and Azure roles as documented. See [Agents Pillar 3](/agents/pillar-3-reporting/).

## Frontier scope boundary

Microsoft documents that agent users (agents with their own user account and mailbox) and the Notifications capability are available only to tenants participating in the Frontier preview program. The CLI walkthrough above does not create an agent user.

## Obligation classification

**Classification: Trailwright implementation choice.** Evidence is informational Microsoft Learn documentation, not a legal requirement.

**Trailwright implementation choice:** defer Frontier own-account capabilities (agent users, mailboxes, and notifications) from the core governance baseline, and treat Azure Monitor sync as optional.

## Evidence provenance

| Evidence ID | Source date | Learn URL |
| --- | --- | --- |
| `ms-a365-overview` | `2026-12-03` | https://learn.microsoft.com/en-us/microsoft-agent-365/overview |
| `ms-a365-onboarding-cli` | `2026-12-08` | https://learn.microsoft.com/en-us/microsoft-agent-365/admin/agent-365-onboarding-cli |
| `ms-a365-sync-azure-monitor` | `2026-11-17` | https://learn.microsoft.com/en-us/microsoft-agent-365/admin/sync-agent-activity-azure-monitor |
| `ms-a365-sdk` | `2026-12-08` | https://learn.microsoft.com/en-us/microsoft-agent-365/developer/agent-365-sdk |
