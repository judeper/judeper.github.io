---
title: Agents Pillar 3 — Reporting and Observability
description: Agent evaluation metrics, Agent 365 observability retention, OpenTelemetry Distro, and optional Azure Monitor sync.
page_kind: control
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-13"
surfaces:
  - copilot-studio-agents
  - microsoft-agent-365
azure_dependency: azure-supporting-service
necessity: optional-pattern
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: true
evidence_ids:
  - ms-cs-eval-intro
  - ms-cs-eval-overview
  - ms-a365-sync-azure-monitor
  - ms-a365-sdk
---

## Scope note

This page summarizes what Microsoft Learn documents as of the `2026-12-13` evidence cutoff. Recorded `source_date` values: `ms-cs-eval-intro` `2026-12-08`, `ms-cs-eval-overview` `2026-12-10`, `ms-a365-sync-azure-monitor` `2026-11-17`, `ms-a365-sdk` `2026-12-08`. Evidence is informational. Agent activity sync is documented as a preview feature.

## Agent evaluation metrics

Microsoft states that agent evaluation features described here are used in agents or agent flows powered by the standard harness. Evaluation runs a test set of test cases, records responses, and assigns a score to each test case. Documented test methods include Answer quality (scored out of 100%), Content safety (pass/fail), Meaning match (default passing score 50), Tool use, Keyword match, Text match, Exact match, and Custom.

Microsoft states the content safety evaluators do not guarantee an agent is safe or appropriate for every scenario. Evaluations support only agents set to No authentication or Authenticate with Microsoft. See [Harnesses and Agent Evaluation](/agents/harnesses-and-evaluation/) for the detailed methods.

## Agent 365 observability

- Agent 365 collects agent activity such as agent runs, tool usage, model calls, timing, status, and errors, which agents send in OpenTelemetry format.
- Microsoft documents that within Agent 365, observability data is kept for 30 days and then deleted automatically.
- Per the Agent 365 SDK documentation, observability uses the separate Microsoft OpenTelemetry Distro, and Agent 365 SDK 3.0 does not publish the Agent 365 Observability SDK packages. Microsoft OpenTelemetry can use either an agent identity blueprint or a standard Microsoft Entra app registration.

## Optional Azure Monitor sync (preview)

Agent activity sync sends trace information to Azure Monitor Application Insights in your own Azure subscription, as OpenTelemetry traces over OTLP/HTTP, to a traces endpoint you provide. You can add up to 10 syncs.

- Licensing: available to all users for first-party agents; third-party agents require a Microsoft Agent 365 or Microsoft 365 E7 license.
- Azure charges apply to your subscription, and retention follows your Log Analytics workspace settings.
- Documented roles: Global Administrator in the Microsoft 365 admin center; Contributor or Owner on the Azure subscription or resource group; Owner, User Access Administrator, or Role Based Access Control Administrator on the data collection rule.
- Agent 365 needs the Monitoring Metrics Publisher role on the data collection rule; without it no activity arrives.
- Synced activity can include user IDs and email addresses when the agent reports user identity; Microsoft advises ensuring access to the resource meets your organization's privacy requirements.
- Synced activity is stored in the region of your Application Insights resource.

For audit retention, see [Purview Audit Log Retention](/foundation/controls/purview-audit-retention/).

## Obligation classification

**Classification: Trailwright implementation choice.** Evidence is informational Microsoft Learn documentation, not a legal requirement.

**Trailwright implementation choice:** treat the Azure Monitor sync as an optional pattern, enable it only where your organization wants activity retained beyond the 30-day Agent 365 window, and preview status should be weighed first.

## Evidence provenance

| Evidence ID | Source date | Learn URL |
| --- | --- | --- |
| `ms-cs-eval-intro` | `2026-12-08` | https://learn.microsoft.com/en-us/microsoft-copilot-studio/analytics-agent-evaluation-intro |
| `ms-cs-eval-overview` | `2026-12-10` | https://learn.microsoft.com/en-us/microsoft-copilot-studio/analytics-agent-evaluation-overview |
| `ms-a365-sync-azure-monitor` | `2026-11-17` | https://learn.microsoft.com/en-us/microsoft-agent-365/admin/sync-agent-activity-azure-monitor |
| `ms-a365-sdk` | `2026-12-08` | https://learn.microsoft.com/en-us/microsoft-agent-365/developer/agent-365-sdk |
