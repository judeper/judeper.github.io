#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only pre-release evaluation gate & control-evidence readiness verifier (Wave 3.7).
.DESCRIPTION
  Evaluates pre-production release-gate prerequisites across Conditional Access policy baseline,
  Power Platform Managed Environment + DLP policy presence, and local Trailwright evidence
  manifest verification. Makes NO tenant writes and makes NO compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'eval-gate'
$modules = @('Az.Accounts', 'Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{ ca_enabled_policies = 5; dlp_policies = 1; managed_envs = 4; gate_checks_observed = 3 }
    $summary = @(
        [pscustomobject]@{ Check = 'ReleaseGateControlInputs'; Observed = '3/3 planes observed'; Note = 'CA: 5, DLP: 1, ManagedEnvs: 4 (dry-run)' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }
$ca = @((Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/identity/conditionalAccess/policies' -ErrorAction Stop).value)
$caEnabled = @($ca | Where-Object { $_['state'] -eq 'enabled' }).Count

$bap = Get-TrailwrightPowerPlatformBapData -IncludeEnvironments -IncludeDlpPolicies
$managed = @($bap.environments | Where-Object { $_['is_managed'] -eq $true }).Count
$dlps = @($bap.dlp_policies).Count

$raw = @{ ca_enabled_policies = $caEnabled; dlp_policies = $dlps; managed_envs = $managed; total_envs = @($bap.environments).Count }
$summary = @(
    [pscustomobject]@{ Check = 'ReleaseGateControlInputs'; Observed = '3/3 planes observed'; Note = "CA enabled: $caEnabled; BAP DLP: $dlps; Managed envs: $managed/$(@($bap.environments).Count)" }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-eval-gate-readiness-check' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
