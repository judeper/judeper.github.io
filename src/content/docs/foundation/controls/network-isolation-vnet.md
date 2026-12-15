---
title: Network Isolation and Virtual Network Integration
description: Supporting Azure Virtual Network integration and network isolation boundaries for Copilot Studio Agents.
page_kind: control
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-13"
surfaces:
  - copilot-studio-agents
azure_dependency: azure-supporting-service
necessity: optional-pattern
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: true
evidence_ids:
  - ms-cs-vnet-isolation
  - ms-cs-security-governance
---

## Scope note

This page describes Virtual Network (VNet) support for Copilot Studio agents as documented by Microsoft. It is an optional supporting pattern that depends on Azure and Power Platform resources. Sections labeled **Microsoft-documented platform behavior** restate the cited Learn pages; the section labeled **Trailwright implementation choice** is editorial.

Source dates: the VNet page has recorded `source_date` `2026-04-29` (the captured body prints "Last updated on 2026-04-29"). The security and governance page has recorded `source_date` `2026-09-24` (the captured body prints "Last updated on 2026-11-05").

## Microsoft-documented platform behavior

### What VNet support provides

With Virtual Network support in a Power Platform environment, you can connect Power Platform and Dataverse components to cloud services, or to services hosted inside your private enterprise network, without exposing them to the public internet. Copilot Studio integrates over a private endpoint for these scenarios:

- Agents that retrieve keys from Azure Key Vault over HTTP
- Agents that send telemetry to a private endpoint-enabled Application Insights instance
- Agents that use a virtual network-supported connector (for example, the SQL Server connector) to get data from Azure SQL Server

When the virtual network is set up and Copilot Studio is enabled for Application Insights telemetry or HTTP requests over it, calls from Power Platform to Azure resources and Application Insights go through your private network.

### Prerequisites

- The environment must be a Managed Environment in Power Platform.
- Virtual Network support must be enabled for the Power Platform environment.
- You must be a Power Platform tenant admin or have the Environment Admin role.

Network setup can be done manually (create virtual networks and delegate subnets) or with a prebuilt ARM template from the Microsoft Copilot Studio samples repository. Microsoft states you need only one of the two methods.

### Scenario requirements

- **Key Vault over HTTP**: set up and validate an Azure Private Link and endpoint for Key Vault, then add an HTTP Request node in an agent in an environment with VNet support enabled.
- **Application Insights telemetry**: create an Azure Monitor Private Link Scope (AMPLS), connect Application Insights resources to it, create a private endpoint, and validate the link. Then connect Copilot Studio using the connection string for the private endpoint-enabled resource.
- **Connectors**: you can use any connector with native virtual network support, such as to Azure SQL or SQL Server over private endpoints.

### Related governance controls (security and governance page)

- Admins can use Power Platform data policies to govern Copilot Studio capabilities, including HTTP requests and Azure Monitor Application Insights.
- Admins can apply Microsoft Entra network egress and ingress controls to Copilot Studio agents through Microsoft Agent 365; the page identifies this capability as generally available.
- Copilot Studio supports securely accessing customer data using Customer Lockbox, and the page states that the configured Lockbox does not cover all outbound data sent from Copilot Studio: Copilot Studio security audit logging telemetry (processed by the Microsoft Purview audit logging pipeline) and certain Agent 365 governance and audit events are excluded from Lockbox coverage.

### Not established by the evidence

The cited pages do not tie VNet support to any specific regulatory requirement.

## Trailwright implementation choice

- **Trailwright implementation choice:** treat VNet integration as optional and adopt it only where a defined private-connectivity requirement exists for Key Vault, Application Insights, or connector traffic.
- **Trailwright implementation choice:** confirm that the environment is a Managed Environment and that the owner holds the required admin role before design work begins.
- **Trailwright implementation choice:** review the Customer Lockbox exclusions above when documenting data flows for audit and governance telemetry.

## Related pages

- [Purview Audit Log Retention](/foundation/controls/purview-audit-retention/)
- [Immutable Blob Storage and Purview Preservation Lock](/foundation/controls/immutable-storage-and-preservation-lock/)
