#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only agent registry & cross-plane Entra/Power Platform catalog synchronizer (Wave 3.6).
.DESCRIPTION
  Builds a sanitized read-only cross-plane registry snapshot combining Entra application
  registrations, Entra service principals, and Power Platform environments (with owner/managed
  flags) for reconciliation against an enterprise AI inventory. Makes NO tenant writes and NO
  compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'agent-registry-automation'
$modules = @('Az.Accounts', 'Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{ entra_apps = 16; entra_service_principals = 100; power_platform_envs = 5 }
    $summary = @(
        [pscustomobject]@{ Check = 'EntraAppsAndServicePrincipals'; Observed = '16 apps / 100 SPs'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'PowerPlatformEnvironments'; Observed = '5'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }
$apps = @((Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/applications?$select=id,displayName,signInAudience&$top=100' -ErrorAction Stop).value)
$sps = @((Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/servicePrincipals?$select=id,displayName,servicePrincipalType&$top=100' -ErrorAction Stop).value)

$bap = Get-TrailwrightPowerPlatformBapData -IncludeEnvironments
$envs = @($bap.environments)

$raw = @{ entra_apps = $apps.Count; entra_service_principals = $sps.Count; power_platform_envs = $envs.Count }
$summary = @(
    [pscustomobject]@{ Check = 'EntraAppsAndServicePrincipals'; Observed = "$($apps.Count) apps / $($sps.Count) SPs"; Note = 'Graph v1.0 /applications & /servicePrincipals ($top=100)' }
    [pscustomobject]@{ Check = 'PowerPlatformEnvironments'; Observed = [string]$envs.Count; Note = 'Power Platform BAP Admin REST API' }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-agent-registry-snapshot' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
