#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only Microsoft Agent 365 & Copilot Studio lifecycle governance auditor (Wave 3.3).
.DESCRIPTION
  Audits Entra application registrations for missing owners (ownerless apps/agents) via Graph v1.0
  and Power Platform environment lifecycle state via BAP Admin REST API.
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

$slug = 'agent-365-lifecycle-governance'
$modules = @('Az.Accounts', 'Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{
        applications_checked     = 10
        ownerless_applications   = 2
        environments_checked     = 5
        unmanaged_environments   = 2
    }
    $summary = @(
        [pscustomobject]@{ Check = 'OwnerlessEntraApplications'; Observed = '2/10'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'UnmanagedPowerPlatformEnvs'; Observed = '2/5'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }

$appsResp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/applications?$select=id,displayName,createdDateTime&$expand=owners($select=id)&$top=100' -ErrorAction Stop
$apps = @($appsResp.value)
$ownerless = @($apps | Where-Object { @($_['owners']).Count -eq 0 }).Count

$bap = Get-TrailwrightPowerPlatformBapData -IncludeEnvironments
$envs = @($bap.environments)
$unmanaged = @($envs | Where-Object { $_['is_managed'] -ne $true }).Count

$raw = @{
    applications_checked   = $apps.Count
    ownerless_applications = $ownerless
    environments_checked   = $envs.Count
    unmanaged_environments = $unmanaged
}

$summary = @(
    [pscustomobject]@{ Check = 'OwnerlessEntraApplications'; Observed = "$ownerless/$($apps.Count)"; Note = 'Graph v1.0 /applications?$expand=owners' }
    [pscustomobject]@{ Check = 'UnmanagedPowerPlatformEnvs'; Observed = "$unmanaged/$($envs.Count)"; Note = 'Power Platform BAP Admin REST API' }
)

Write-TrailwrightEvidence `
    -Slug $slug `
    -Scenario 'live-ga-tenant-agent-365-lifecycle-governance-audit' `
    -OutputRoot $OutputRoot `
    -RawData $raw `
    -SummaryRows $summary `
    -ModuleNames $modules
