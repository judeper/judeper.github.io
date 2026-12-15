---
title: Agents Pillar 1 — Security
description: Copilot Studio security controls covering authentication, data policies, and network isolation boundaries.
page_kind: control
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-13"
surfaces:
  - copilot-studio-agents
azure_dependency: azure-supporting-service
necessity: required
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: true
evidence_ids:
  - ms-cs-security-governance
  - ms-cs-vnet-isolation
---

## Scope note

This page summarizes what Microsoft Learn documents for Copilot Studio security controls as of the `2026-12-13` evidence cutoff. Evidence is informational. Recorded `source_date` values: `ms-cs-security-governance` `2026-09-24` (the captured page body prints "Last updated on 2026-11-05"); `ms-cs-vnet-isolation` `2026-04-29`. Details may change after the cutoff.

## Documented authentication controls

- Admins can use data policies in the Power Platform admin center to govern the use and availability of Copilot Studio features and agent capabilities, including maker and user authentication.
- Admins and makers can configure agents to use Entra ID manual authentication with a certificate provider.
- Agent makers can configure tools to use the user's credentials by default.

## Data policies and data loss prevention

Microsoft documents that data policies in the Power Platform admin center can govern:

- Maker and user authentication
- Knowledge sources
- Actions, connectors, and Azure Bot Service skills
- HTTP requests
- Publication to channels
- Azure Monitor Application Insights
- Triggers

Additional documented controls:

- Admins can review connector dependencies used by agents to understand data movement risk and apply governance controls before deployment.
- Admins can manage agent capabilities with triggers using data policies.
- An admin can use the Power Platform admin center to turn off publishing of agents that use generative AI features for the tenant.
- Data movement across geographic locations for Copilot Studio generative AI features outside the United States can be disabled.
- Admins can enable customer-managed encryption keys (CMK) for Copilot Studio environments.
- Makers see security alerts before publishing when security and governance default configurations are modified, and can review continuously updated risk findings while configuring knowledge, tools, and actions.

Microsoft notes that Copilot Studio provides content moderation for predefined harmful-content categories, but Microsoft 365 Copilot governance and safety controls do not provide a tenant-configurable policy that blocks conversations based on arbitrary administrator-defined subjects or ethical categories.

### Customer Lockbox boundary

Microsoft states that Customer Lockbox does not cover all outbound data sent from Copilot Studio. Two categories are excluded: Copilot Studio security audit logging telemetry (processed by the Microsoft Purview audit logging pipeline) and certain Agent 365 governance and audit events.

## Microsoft Agent 365 and Entra network controls

Microsoft documents that Microsoft Agent 365 can serve as a control plane for Copilot Studio agents, and that for organizations that onboard Agent 365, agents can be represented as identities in Microsoft Entra and governed with controls such as Conditional Access. Admins can apply Microsoft Entra network egress and ingress controls to Copilot Studio agents through Agent 365; the page states this capability is generally available.

## Network isolation boundary

Microsoft documents that Virtual Network support in a Power Platform environment lets Copilot Studio integrate over a private endpoint for:

- Agents that retrieve keys from Azure Key Vault over HTTP
- Agents that send telemetry to a private endpoint-enabled instance of Application Insights
- Agents that use a virtual network-supported connector (such as SQL Server) to get data from Azure SQL Server

Prerequisites documented: the environment must be a Managed Environment, Virtual Network support must be enabled for the Power Platform environment, and you must be a Power Platform tenant admin or have the Environment Admin role. A prebuilt ARM template is available as an alternative to manual setup; you need only one of the two approaches.

See [Network Isolation and Virtual Network Integration](/foundation/controls/network-isolation-vnet/).

## Obligation classification

**Classification: Trailwright implementation choice.** The evidence is informational Microsoft Learn documentation, not a legal requirement.

**Trailwright implementation choice:** review the data policy categories above for each Copilot Studio environment, and record which are configured, as part of agent security governance.

## Evidence provenance

| Evidence ID | Source date | Learn URL |
| --- | --- | --- |
| `ms-cs-security-governance` | `2026-09-24` | https://learn.microsoft.com/en-us/microsoft-copilot-studio/security-and-governance |
| `ms-cs-vnet-isolation` | `2026-04-29` | https://learn.microsoft.com/en-us/microsoft-copilot-studio/admin-network-isolation-vnet |
