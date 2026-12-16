#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only generative AI environment & tenant configuration auditor (Wave 3.4).
.DESCRIPTION
  Audits Power Platform environments (Managed Environment protection level, SKU types, and DLP
  coverage) via BAP Admin REST API alongside Microsoft 365 Copilot / AI-related subscribed SKUs
  via Graph v1.0. Makes NO tenant writes and makes NO compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'generative-ai-config-auditor'
$modules = @('Az.Accounts', 'Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{ environments = 5; managed_environments = 3; ai_copilot_skus = 2 }
    $summary = @(
        [pscustomobject]@{ Check = 'ManagedEnvironmentCoverage'; Observed = '3/5'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'AiAndCopilotSkus'; Observed = '2'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$bap = Get-TrailwrightPowerPlatformBapData -IncludeEnvironments -IncludeDlpPolicies
$envs = @($bap.environments)
$managed = @($envs | Where-Object { $_['is_managed'] -eq $true }).Count

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }
$skuResp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/subscribedSkus' -ErrorAction Stop
$skus = @($skuResp.value)
$aiSkus = @($skus | Where-Object { [string]$_['skuPartNumber'] -match '(?i)COPILOT|AI|STUDIO|POWER_VIRTUAL' })

$raw = @{ environments = $envs.Count; managed_environments = $managed; dlp_policies = @($bap.dlp_policies).Count; total_skus = $skus.Count; ai_copilot_skus = $aiSkus.Count }
$summary = @(
    [pscustomobject]@{ Check = 'ManagedEnvironmentCoverage'; Observed = "$managed/$($envs.Count)"; Note = "Power Platform BAP REST (DLP policies: $(@($bap.dlp_policies).Count))" }
    [pscustomobject]@{ Check = 'AiAndCopilotSkus'; Observed = "$($aiSkus.Count)/$($skus.Count)"; Note = 'Graph v1.0 /subscribedSkus matching Copilot/AI/Studio' }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-generative-ai-config-audit' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
