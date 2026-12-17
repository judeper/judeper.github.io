---
title: "Code Generation and Execution Governance"
description: "Separate execution, sandbox, network, GitHub connection, and audit control profiles for Microsoft Copilot Code, Cowork execution, Code Interpreter, Python in Excel, and Copilot Studio code actions."
page_kind: guide
cutoff_date: "2026-12-13"
last_reviewed: "2026-12-16"
surfaces:
  - microsoft-365-copilot
  - microsoft-365-copilot-cowork
  - copilot-studio-agents
azure_dependency: saas-only
necessity: optional-pattern
obligation_tiers:
  - trailwright-implementation-choice
claim_bearing: false
---

> **Status:** `Mixed — Copilot Code (GA phased rollout) | Code Interpreter (GA) | Python in Excel & Copilot Studio code actions (Unverified — primary-source check pending)`
> **Scope boundary:** **GitHub Copilot** remains excluded from Trailwright for January 2027. Only **Copilot Code** inside Microsoft Copilot — including its GitHub connection controls — is in scope here.

## What decision does this support?

Code execution surfaces inside Microsoft Copilot do **not** share one isolation, network, or forensic capture model. Never inherit Code Interpreter's isolated-VM guarantees onto local Copilot Code, Cowork, Python in Excel, or Copilot Studio code actions. Use this matrix to decide which runtimes to allow, restrict, or block before enabling code-capable experiences.

## Execution & governance comparison matrix

| Runtime | Status (Dec 16, 2026) | Execution & Isolation | Ingress / Egress | Key Admin Controls | Audit / Retention / eDiscovery |
|---|---|---|---|---|---|
| **Copilot Code — Cloud** | `GA phased rollout` *(verify tenant availability)* | Isolated hosted environment | Eligible work context, uploads, plugins, publishing | Spending policy, cloud-only baseline setting, model/plugin governance, GitHub connection policy | Admin logging of generated code, commands, and file ops documented; full Purview eDiscovery artifact capture **unverified** |
| **Copilot Code — Local** | `GA phased rollout` | Device-local execution with documented sandbox *(shared sandbox policy applies to Cowork local code)* | Local files, approved network paths, eligible Work IQ/plugins | Execution location policy, mandatory local sandbox, filesystem & outbound network rules, approvals, GitHub connections | Admin logging documented; full forensic preservation of local terminal output/temp files **unverified** |
| **Cowork Task Execution** | `GA` | Temporary isolated Microsoft 365 service environment destroyed on completion | User-authorized files, plugins, Edge browser actions | Spending policy, models, plugins, Edge/endpoint policies | Purview Audit, retention, eDiscovery supported for interactions/outputs; intermediate runtime traces **unverified** |
| **Declarative Code Interpreter** | `GA` | Fresh isolated Azure VM per session; destroyed after session | File inputs; **no inbound or outbound VM networking** | Declarative agent manifest capability / agent settings | Generated code & downloadable output available to user; full forensic preservation **unverified** |
| **Python in Excel** | `Unverified` | *Pending primary-source verification* | *Pending primary-source verification* | *Pending primary-source verification* | *Do not substitute Code Interpreter architecture* |
| **Copilot Studio Code Actions** | `Unverified` | *Pending feature-specific primary-source verification* | *Pending verification* | *Pending verification* | *Do not substitute Code Interpreter architecture* |

## What must be configured or checked?

1. **Enforce cloud-only baseline first** for Copilot Code until local sandbox, filesystem, and outbound network policies are validated on managed devices.
2. **Restrict GitHub connections** inside Copilot Code explicitly (allowed repositories, publishing approvals) — even if standalone GitHub Copilot is out of scope.
3. **Verify Code Interpreter isolation behaviorally** in a synthetic lab: run a benign computation, attempt a harmless outbound request (confirm denial), generate an output file, and compare user-visible artifacts against Purview Audit/eDiscovery results.
4. **Do not claim GA governance** for Python in Excel or Copilot Studio code actions until their primary-source execution profiles are verified.

![Microsoft 365 admin center — Copilot Code Overview showing spending-policy coverage and Code readiness configuration checks for local Code sessions, Work IQ data, GitHub account connection, and automatic approval](/images/tw-mac-copilotcode-2026-12-16-readiness-01.png)

*Synthetic Microsoft lab tenant capture (`2026-12-16`): **Microsoft 365 admin center → Copilot → Code → Overview**, showing spending-policy coverage alongside Code readiness toggles (local Code sessions, Work IQ data, GitHub account connection, and automatic approval).*

## What evidence should exist — and what does it not establish?

- **Observable configuration evidence:** Copilot Code location/sandbox/network policy exports, Cowork spending-policy scope, and declarative agent manifests.
- **What configuration snapshots do NOT prove:** Runtime VM isolation, actual outbound network denial, or that Purview eDiscovery captures every generated source file, command, temporary artifact, or terminal output. Treat runtime isolation and eDiscovery completeness as **behavioral lab tests**, not read-only API checks.

## What to do next

- Review [Purview eDiscovery Evidence Matrix](/foundation/controls/purview-ediscovery-evidence-matrix/) for artifact preservation boundaries.
- Consult [Microsoft Learn: Copilot Code administration](https://learn.microsoft.com/en-us/copilot/code/code-admin) and [Code Interpreter security](https://learn.microsoft.com/en-us/plugins/code-interpreter-security) for current policy names and prerequisites.
