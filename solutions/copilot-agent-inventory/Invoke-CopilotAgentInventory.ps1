#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only Copilot Studio & Entra agent/application inventory collector (Wave 3.2).
.DESCRIPTION
  Inventories Power Platform environments via BAP Admin REST API (Az.Accounts process-scoped token)
  and Microsoft Entra ID application registrations and enterprise service principals via Graph v1.0
  to establish a unified agent/app governance baseline. Makes NO tenant writes and NO compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'copilot-agent-inventory'
$modules = @('Az.Accounts', 'Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{
        environment_count        = 4
        entra_app_count          = 12
        multi_tenant_app_count   = 2
        agent_named_app_count    = 3
    }
    $summary = @(
        [pscustomobject]@{ Check = 'PowerPlatformEnvironments'; Observed = '4'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'EntraApplicationRegistrations'; Observed = '12'; Note = 'Multi-tenant: 2; Agent/Copilot-named: 3 (dry-run)' }
        [pscustomobject]@{ Check = 'EntraServicePrincipalsSampled'; Observed = '25'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$bap = Get-TrailwrightPowerPlatformBapData -IncludeEnvironments
$envs = @($bap.environments)

$ctx = Get-MgContext
if (-not $ctx) {
    throw "No active Microsoft Graph session. Run Connect-MgGraph first."
}

$appsResp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/applications?$select=id,displayName,signInAudience,createdDateTime&$top=100' -ErrorAction Stop
$apps = @($appsResp.value)
$multiTenantApps = @($apps | Where-Object { $_['signInAudience'] -match 'MultipleOrgs|Personal' }).Count
$agentNamedApps = @($apps | Where-Object { [string]($_['displayName'] ?? '') -match '(?i)agent|copilot|bot|fsi' }).Count

$spResp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/servicePrincipals?$select=id,displayName,servicePrincipalType&$top=100' -ErrorAction Stop
$sps = @($spResp.value)

$raw = @{
    environment_count               = $envs.Count
    environments                    = $envs
    entra_app_count                 = $apps.Count
    multi_tenant_app_count          = $multiTenantApps
    agent_named_app_count           = $agentNamedApps
    entra_service_principal_count   = $sps.Count
}

$summary = @(
    [pscustomobject]@{ Check = 'PowerPlatformEnvironments'; Observed = [string]$envs.Count; Note = 'Power Platform BAP Admin REST API' }
    [pscustomobject]@{ Check = 'EntraApplicationRegistrations'; Observed = [string]$apps.Count; Note = "Multi-tenant: $multiTenantApps; Agent/Copilot-named: $agentNamedApps" }
    [pscustomobject]@{ Check = 'EntraServicePrincipalsSampled'; Observed = [string]$sps.Count; Note = 'Graph v1.0 /servicePrincipals ($top=100)' }
)

Write-TrailwrightEvidence `
    -Slug $slug `
    -Scenario 'live-ga-tenant-copilot-agent-and-entra-app-inventory' `
    -OutputRoot $OutputRoot `
    -RawData $raw `
    -SummaryRows $summary `
    -ModuleNames $modules
