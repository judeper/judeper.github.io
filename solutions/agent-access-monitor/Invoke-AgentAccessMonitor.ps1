#Requires -Version 7.0
<#
.SYNOPSIS
  Wave 3.1 Solution: agent-access-monitor (Read-Only)
  Inventories Power Platform environments, Managed Environment protection levels, Power Platform
  connector DLP policies, and Microsoft Entra agent/bot application registrations.
.DESCRIPTION
  Read-only governance script. Makes zero tenant modifications and makes no compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'agent-access-monitor'
$modules = @('Microsoft.PowerApps.Administration.PowerShell', 'Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{
        environment_count     = 2
        managed_env_count     = 1
        pp_dlp_policy_count   = 1
        entra_app_count       = 3
        environments          = @(
            @{ display_name = 'Default-Synthetic'; type = 'Default'; is_managed = $false; has_security_group = $false }
            @{ display_name = 'FSI-Prod-Agents'; type = 'Production'; is_managed = $true; has_security_group = $true }
        )
        pp_dlp_policies       = @(
            @{ display_name = 'FSI-Baseline-Connector-DLP'; environment_type = 'AllEnvironments'; blocked_connector_count = 12 }
        )
    }
    $summary = @(
        [pscustomobject]@{ Check = 'PowerPlatformEnvironments'; Observed = '2'; Note = 'Managed: 1; Security-group scoped: 1 (dry-run)' }
        [pscustomobject]@{ Check = 'PowerPlatformConnectorDlpPolicies'; Observed = '1'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'EntraApplicationRegistrations'; Observed = '3'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$bap = Get-TrailwrightPowerPlatformBapData -IncludeEnvironments -IncludeDlpPolicies
$envs = @($bap.environments)
$dlpPolicies = @($bap.dlp_policies)

$entraAppsCount = 0
try {
    $ctx = Get-MgContext
    if ($ctx) {
        $appsResp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/applications?$select=id,displayName,signInAudience&$top=100' -ErrorAction Stop
        $entraAppsCount = @($appsResp.value).Count
    }
} catch {
    $entraAppsCount = -1
}

$managedCount = @($envs | Where-Object { $_.is_managed -eq $true }).Count
$secGroupCount = @($envs | Where-Object { $_.has_security_group -eq $true }).Count

$raw = @{
    environment_count   = $envs.Count
    managed_env_count   = $managedCount
    sec_group_env_count = $secGroupCount
    pp_dlp_policy_count = $dlpPolicies.Count
    entra_app_count     = $entraAppsCount
    environments        = $envs
    pp_dlp_policies     = $dlpPolicies
}

$summary = @(
    [pscustomobject]@{ Check = 'PowerPlatformEnvironments'; Observed = [string]$envs.Count; Note = "Managed: $managedCount; Security-group scoped: $secGroupCount" }
    [pscustomobject]@{ Check = 'PowerPlatformConnectorDlpPolicies'; Observed = [string]$dlpPolicies.Count; Note = 'Power Platform Get-AdminDlpPolicy (distinct from Purview DLP)' }
    [pscustomobject]@{ Check = 'EntraApplicationRegistrations'; Observed = [string]$entraAppsCount; Note = 'Graph v1.0 /applications ($top=100)' }
)

Write-TrailwrightEvidence `
    -Slug $slug `
    -Scenario 'live-ga-tenant-power-platform-and-agent-access-posture' `
    -OutputRoot $OutputRoot `
    -RawData $raw `
    -SummaryRows $summary `
    -ModuleNames $modules
