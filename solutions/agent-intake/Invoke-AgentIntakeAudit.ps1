#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only agent intake & newly registered Entra/Power Platform asset scanner (Wave 3.6).
.DESCRIPTION
  Scans Entra application registrations created within the last 90 days (Graph v1.0 /applications)
  and Power Platform environments (BAP REST API) to surface newly onboarded assets requiring
  intake review. Makes NO tenant writes and makes NO compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'agent-intake'
$modules = @('Az.Accounts', 'Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{ total_apps = 16; apps_created_last_90d = 3; total_environments = 5 }
    $summary = @(
        [pscustomobject]@{ Check = 'AppsCreatedLast90Days'; Observed = '3/16'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'PowerPlatformEnvironments'; Observed = '5'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }
$apps = @((Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/applications?$select=id,displayName,createdDateTime&$top=100' -ErrorAction Stop).value)
$cutoff = (Get-Date).ToUniversalTime().AddDays(-90)
$recent = @($apps | Where-Object { $_['createdDateTime'] -and ([datetime]::Parse([string]$_['createdDateTime']).ToUniversalTime() -ge $cutoff) }).Count

$bap = Get-TrailwrightPowerPlatformBapData -IncludeEnvironments
$envs = @($bap.environments)

$raw = @{ total_apps = $apps.Count; apps_created_last_90d = $recent; total_environments = $envs.Count }
$summary = @(
    [pscustomobject]@{ Check = 'AppsCreatedLast90Days'; Observed = "$recent/$($apps.Count)"; Note = 'Graph v1.0 /applications (createdDateTime >= -90d)' }
    [pscustomobject]@{ Check = 'PowerPlatformEnvironments'; Observed = [string]$envs.Count; Note = 'Power Platform BAP Admin REST API' }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-agent-intake-baseline' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
