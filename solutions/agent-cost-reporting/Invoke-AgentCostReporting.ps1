#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only agent cost & Power Platform/Copilot SKU consumption reporter (Wave 3.5).
.DESCRIPTION
  Collects Microsoft Graph v1.0 subscribed SKU consumption (enabled vs. consumed units across
  Copilot and Power Platform SKUs) alongside Power Platform environment SKU breakdown via BAP
  Admin REST API. Makes NO tenant writes and makes NO compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'agent-cost-reporting'
$modules = @('Az.Accounts', 'Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{ total_skus = 20; total_consumed_units = 50; environments = 5 }
    $summary = @(
        [pscustomobject]@{ Check = 'SubscribedSkusAndUnits'; Observed = '20 SKUs / 50 consumed'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'PowerPlatformEnvironments'; Observed = '5'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }
$skus = @((Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/subscribedSkus' -ErrorAction Stop).value)
$consumed = 0
foreach ($s in $skus) { $consumed += [int]($s['consumedUnits'] ?? 0) }

$bap = Get-TrailwrightPowerPlatformBapData -IncludeEnvironments
$envs = @($bap.environments)

$raw = @{ total_skus = $skus.Count; total_consumed_units = $consumed; environments = $envs.Count }
$summary = @(
    [pscustomobject]@{ Check = 'SubscribedSkusAndUnits'; Observed = "$($skus.Count) SKUs / $consumed consumed"; Note = 'Graph v1.0 /subscribedSkus' }
    [pscustomobject]@{ Check = 'PowerPlatformEnvironments'; Observed = [string]$envs.Count; Note = 'Power Platform BAP Admin REST API' }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-agent-cost-reporting-audit' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
