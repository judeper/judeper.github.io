#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only agent sharing and access restriction posture detector (Wave 3.3).
.DESCRIPTION
  Consolidates legacy unrestricted-agent-sharing-detector. Audits Power Platform environments
  (Managed Environment + security-group boundary coverage) via BAP Admin REST API and Microsoft Entra
  service principals where appRoleAssignmentRequired is false (open tenant-wide access).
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

$slug = 'agent-sharing-access-restriction-detector'
$modules = @('Az.Accounts', 'Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{
        total_environments              = 5
        unrestricted_environments       = 3
        service_principals_sampled      = 25
        open_assignment_sp_count        = 18
    }
    $summary = @(
        [pscustomobject]@{ Check = 'EnvironmentsWithoutSecGroup'; Observed = '3/5'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'OpenAppRoleAssignmentSPs'; Observed = '18/25'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$bap = Get-TrailwrightPowerPlatformBapData -IncludeEnvironments
$envs = @($bap.environments)
$noSecGroup = @($envs | Where-Object { $_['has_security_group'] -ne $true }).Count

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }

$spResp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/servicePrincipals?$select=id,displayName,appRoleAssignmentRequired&$top=100' -ErrorAction Stop
$sps = @($spResp.value)
$openSps = @($sps | Where-Object { $_['appRoleAssignmentRequired'] -eq $false }).Count

$raw = @{
    total_environments         = $envs.Count
    unrestricted_environments  = $noSecGroup
    service_principals_sampled = $sps.Count
    open_assignment_sp_count   = $openSps
}

$summary = @(
    [pscustomobject]@{ Check = 'EnvironmentsWithoutSecGroup'; Observed = "$noSecGroup/$($envs.Count)"; Note = 'Power Platform BAP Admin REST API (missing securityGroupId)' }
    [pscustomobject]@{ Check = 'OpenAppRoleAssignmentSPs'; Observed = "$openSps/$($sps.Count)"; Note = 'Graph v1.0 /servicePrincipals (appRoleAssignmentRequired=false)' }
)

Write-TrailwrightEvidence `
    -Slug $slug `
    -Scenario 'live-ga-tenant-agent-sharing-restriction-audit' `
    -OutputRoot $OutputRoot `
    -RawData $raw `
    -SummaryRows $summary `
    -ModuleNames $modules
