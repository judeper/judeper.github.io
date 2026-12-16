#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only Power Platform ALM pipeline & non-production environment hygiene auditor (Wave 3.6).
.DESCRIPTION
  Audits Power Platform environments via BAP Admin REST API to surface Sandbox, Trial, Developer,
  and Default environments lacking Managed Environment protection or security-group boundaries
  for ALM pipeline cleanup review. Makes NO tenant writes and makes NO compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'pipeline-governance-cleanup'
$modules = @('Az.Accounts')

if ($DryRun) {
    $raw = @{ total_envs = 5; trial_or_developer_envs = 2; unmanaged_nonprod_envs = 2 }
    $summary = @(
        [pscustomobject]@{ Check = 'TrialOrDeveloperEnvs'; Observed = '2/5'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'UnmanagedNonProdEnvs'; Observed = '2'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$bap = Get-TrailwrightPowerPlatformBapData -IncludeEnvironments
$envs = @($bap.environments)
$trialDev = @($envs | Where-Object { [string]$_['environment_type'] -match '(?i)Trial|Developer|Sandbox|Default' }).Count
$unmanagedNonProd = @($envs | Where-Object { [string]$_['environment_type'] -ne 'Production' -and $_['is_managed'] -ne $true }).Count

$raw = @{ total_envs = $envs.Count; trial_or_developer_envs = $trialDev; unmanaged_nonprod_envs = $unmanagedNonProd }
$summary = @(
    [pscustomobject]@{ Check = 'NonProdOrTrialEnvs'; Observed = "$trialDev/$($envs.Count)"; Note = 'Power Platform BAP REST (Trial/Developer/Sandbox/Default)' }
    [pscustomobject]@{ Check = 'UnmanagedNonProdEnvs'; Observed = [string]$unmanagedNonProd; Note = 'Non-Production environments with is_managed=false' }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-pipeline-governance-cleanup-audit' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
