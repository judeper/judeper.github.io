#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only disaster recovery (DR) & multi-region/backup readiness verifier (Wave 3.7).
.DESCRIPTION
  Audits Power Platform environment regional distribution and Managed Environment status via BAP
  Admin REST API alongside Purview retention policy coverage (if IPPS connected) to establish
  DR & resilience baseline metrics. Makes NO tenant writes and makes NO compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'dr-testing-framework'
$modules = @('Az.Accounts', 'ExchangeOnlineManagement')

if ($DryRun) {
    $raw = @{ total_envs = 5; distinct_regions = 1; retention_policies = 2 }
    $summary = @(
        [pscustomobject]@{ Check = 'EnvironmentRegionsObserved'; Observed = '1 distinct region across 5 envs'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'PurviewRetentionPolicies'; Observed = '2'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$bap = Get-TrailwrightPowerPlatformBapData -IncludeEnvironments
$envs = @($bap.environments)
$regions = @($envs | ForEach-Object { [string]($_['location'] ?? 'unknown') } | Select-Object -Unique)

$retCount = 0
$retStatus = 'observed'
try {
    if (Get-Command Get-RetentionCompliancePolicy -ErrorAction SilentlyContinue) {
        $retCount = @(Get-RetentionCompliancePolicy -ErrorAction Stop).Count
    } else { $retStatus = 'ipps-session-not-connected' }
} catch { $retStatus = "unavailable: $($_.Exception.Message)" }

$raw = @{ total_envs = $envs.Count; distinct_regions = $regions.Count; regions = $regions; retention_policies = $retCount; retention_status = $retStatus }
$summary = @(
    [pscustomobject]@{ Check = 'EnvironmentRegionsObserved'; Observed = "$($regions.Count) region(s) across $($envs.Count) envs"; Note = "Regions: $($regions -join ', ')" }
    [pscustomobject]@{ Check = 'PurviewRetentionPolicies'; Observed = [string]$retCount; Note = "Purview Get-RetentionCompliancePolicy ($retStatus)" }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-dr-resilience-baseline' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
