#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only agent eligibility & environment/license prerequisite gateway auditor (Wave 3.6).
.DESCRIPTION
  Verifies tenant readiness prerequisites for agent deployment: Power Platform Managed Environments
  with security-group boundaries (BAP REST API) and active Copilot/Power Platform SKUs (Graph v1.0).
  Makes NO tenant writes and makes NO compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'agent-eligibility-gateway'
$modules = @('Az.Accounts', 'Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{ eligible_managed_secgroup_envs = 1; total_envs = 5; enabled_skus = 18 }
    $summary = @(
        [pscustomobject]@{ Check = 'ManagedAndSecGroupEnvs'; Observed = '1/5'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'EnabledTenantSkus'; Observed = '18'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$bap = Get-TrailwrightPowerPlatformBapData -IncludeEnvironments
$envs = @($bap.environments)
$eligible = @($envs | Where-Object { $_['is_managed'] -eq $true -and $_['has_security_group'] -eq $true }).Count

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }
$skus = @((Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/subscribedSkus' -ErrorAction Stop).value)
$enabledSkus = @($skus | Where-Object { $_['capabilityStatus'] -eq 'Enabled' }).Count

$raw = @{ eligible_managed_secgroup_envs = $eligible; total_envs = $envs.Count; enabled_skus = $enabledSkus }
$summary = @(
    [pscustomobject]@{ Check = 'ManagedAndSecGroupEnvs'; Observed = "$eligible/$($envs.Count)"; Note = 'Power Platform BAP REST (is_managed=true AND has_security_group=true)' }
    [pscustomobject]@{ Check = 'EnabledTenantSkus'; Observed = "$enabledSkus/$($skus.Count)"; Note = 'Graph v1.0 /subscribedSkus' }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-agent-eligibility-gateway-audit' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
