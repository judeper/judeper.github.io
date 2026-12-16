#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only model risk management (MRM / SR 11-7) inventory & control evidence collector (Wave 3.6).
.DESCRIPTION
  Collects read-only MRM inventory inputs across Entra app registrations (owner coverage),
  Conditional Access policy state, and Power Platform Managed Environment + DLP coverage to support
  US FSI model inventory and validation workflows. Makes NO tenant writes and NO compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'model-risk-management-automation'
$modules = @('Az.Accounts', 'Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{ apps_with_owners = 7; total_apps = 16; managed_envs = 4; total_envs = 11; enabled_ca_policies = 5 }
    $summary = @(
        [pscustomobject]@{ Check = 'AppInventoryOwnerCoverage'; Observed = '7/16'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'ManagedEnvsAndCaBaseline'; Observed = '4/11 managed; 5 CA enabled'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }
$apps = @((Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/applications?$select=id,displayName&$expand=owners($select=id)&$top=100' -ErrorAction Stop).value)
$withOwners = @($apps | Where-Object { @($_['owners']).Count -gt 0 }).Count
$ca = @((Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/identity/conditionalAccess/policies' -ErrorAction Stop).value)
$caEnabled = @($ca | Where-Object { $_['state'] -eq 'enabled' }).Count

$bap = Get-TrailwrightPowerPlatformBapData -IncludeEnvironments -IncludeDlpPolicies
$envs = @($bap.environments)
$managed = @($envs | Where-Object { $_['is_managed'] -eq $true }).Count

$raw = @{ apps_with_owners = $withOwners; total_apps = $apps.Count; managed_envs = $managed; total_envs = $envs.Count; dlp_policies = @($bap.dlp_policies).Count; enabled_ca_policies = $caEnabled }
$summary = @(
    [pscustomobject]@{ Check = 'AppInventoryOwnerCoverage'; Observed = "$withOwners/$($apps.Count)"; Note = 'Graph v1.0 /applications?$expand=owners' }
    [pscustomobject]@{ Check = 'ManagedEnvsAndCaBaseline'; Observed = "$managed/$($envs.Count) managed; $caEnabled CA enabled"; Note = 'Power Platform BAP REST + Graph CA policies' }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-mrm-inventory-evidence-collector' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
