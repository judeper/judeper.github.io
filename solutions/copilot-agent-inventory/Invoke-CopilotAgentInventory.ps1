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

$startedUtc = (Get-Date).ToUniversalTime()
$bap = Get-TrailwrightPowerPlatformBapData -IncludeEnvironments
$envs = @($bap.environments)

$ctx = Get-MgContext
if (-not $ctx) {
    throw "No active Microsoft Graph session. Run Connect-MgGraph first."
}

$appsPaged = Invoke-TrailwrightGraphPagedRequest -Uri 'https://graph.microsoft.com/v1.0/applications?$select=id,displayName,signInAudience,createdDateTime&$top=100'
$apps = @($appsPaged.items)
$multiTenantApps = @($apps | Where-Object { $_['signInAudience'] -match 'MultipleOrgs|Personal' }).Count
$agentNamedApps = @($apps | Where-Object { [string]($_['displayName'] ?? '') -match '(?i)agent|copilot|bot|fsi' }).Count

$spPaged = Invoke-TrailwrightGraphPagedRequest -Uri 'https://graph.microsoft.com/v1.0/servicePrincipals?$select=id,displayName,servicePrincipalType&$top=100'
$sps = @($spPaged.items)

$totalPages = [int]$bap.pages_read + [int]$appsPaged.pages_read + [int]$spPaged.pages_read
$totalRetries = [int]$bap.retry_count + [int]$appsPaged.retry_count + [int]$spPaged.retry_count
$unresolved = [bool]($bap.pagination_unresolved -or $appsPaged.pagination_unresolved -or $spPaged.pagination_unresolved)
$totalItems = $envs.Count + $apps.Count + $sps.Count

$raw = @{
    environment_count               = $envs.Count
    environments                    = $envs
    entra_app_count                 = $apps.Count
    multi_tenant_app_count          = $multiTenantApps
    agent_named_app_count           = $agentNamedApps
    entra_service_principal_count   = $sps.Count
}

$summary = @(
    [pscustomobject]@{ Check = 'PowerPlatformEnvironments'; Observed = [string]$envs.Count; Note = 'Power Platform BAP Admin REST API (paginated)' }
    [pscustomobject]@{ Check = 'EntraApplicationRegistrations'; Observed = [string]$apps.Count; Note = "Multi-tenant: $multiTenantApps; Agent/Copilot-named: $agentNamedApps (paginated)" }
    [pscustomobject]@{ Check = 'EntraServicePrincipalsSampled'; Observed = [string]$sps.Count; Note = 'Graph v1.0 /servicePrincipals (paginated)' }
)

Write-TrailwrightEvidence `
    -Slug $slug `
    -Scenario 'live-ga-tenant-copilot-agent-and-entra-app-inventory' `
    -OutputRoot $OutputRoot `
    -StartedUtc $startedUtc `
    -ApiVersion 'graph-v1.0+bap-2023-06-01' `
    -QueryScope 'paginated-readonly-inventory' `
    -ItemsSeen $totalItems `
    -ItemsEmitted $totalItems `
    -PagesRead $totalPages `
    -RetryCount $totalRetries `
    -PaginationUnresolved:$unresolved `
    -RawData $raw `
    -SummaryRows $summary `
    -ModuleNames $modules
