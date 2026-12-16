#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only Copilot Studio environment & agent footprint analytics collector (Wave 3.5).
.DESCRIPTION
  Aggregates Power Platform environments by SKU and Managed Environment tier via BAP Admin REST API
  alongside Entra application registrations to establish a tenant-wide Copilot Studio footprint
  baseline. Makes NO tenant writes and makes NO compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'copilot-studio-analytics'
$modules = @('Az.Accounts', 'Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{ environments = 5; production_envs = 2; sandbox_or_dev_envs = 3; entra_apps = 10 }
    $summary = @(
        [pscustomobject]@{ Check = 'EnvironmentTierBreakdown'; Observed = 'Prod: 2 / Non-Prod: 3'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'EntraRegisteredApps'; Observed = '10'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$bap = Get-TrailwrightPowerPlatformBapData -IncludeEnvironments
$envs = @($bap.environments)
$prod = @($envs | Where-Object { [string]$_['environment_type'] -eq 'Production' }).Count
$nonProd = $envs.Count - $prod

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }
$apps = @((Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/applications?$select=id,displayName&$top=100' -ErrorAction Stop).value)

$raw = @{ environments = $envs.Count; production_envs = $prod; non_production_envs = $nonProd; entra_apps = $apps.Count }
$summary = @(
    [pscustomobject]@{ Check = 'EnvironmentTierBreakdown'; Observed = "Prod: $prod / Non-Prod: $nonProd"; Note = 'Power Platform BAP Admin REST API' }
    [pscustomobject]@{ Check = 'EntraRegisteredApps'; Observed = [string]$apps.Count; Note = 'Graph v1.0 /applications ($top=100)' }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-copilot-studio-analytics-baseline' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
