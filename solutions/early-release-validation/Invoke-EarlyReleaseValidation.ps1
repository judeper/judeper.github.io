#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only early-release & Message Center upcoming major-change validator (Wave 3.7).
.DESCRIPTION
  Queries Microsoft Graph v1.0 /admin/serviceAnnouncement/messages ($top=100) for major changes
  (isMajorChange=true) and action-required announcements, paired with Power Platform non-production
  validation environment availability via BAP Admin REST API. Makes NO tenant writes and NO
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

$slug = 'early-release-validation'
$modules = @('Az.Accounts', 'Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{ major_change_posts = 12; action_required_posts = 4; sandbox_or_dev_envs = 3 }
    $summary = @(
        [pscustomobject]@{ Check = 'UpcomingMajorChanges'; Observed = '12 major / 4 action-required'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'ValidationSandboxEnvs'; Observed = '3'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }
$msgs = @((Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/admin/serviceAnnouncement/messages?$top=100&$select=id,title,isMajorChange,actionRequiredByDateTime' -ErrorAction Stop).value)
$major = @($msgs | Where-Object { $_['isMajorChange'] -eq $true }).Count
$actionReq = @($msgs | Where-Object { $null -ne $_['actionRequiredByDateTime'] }).Count

$bap = Get-TrailwrightPowerPlatformBapData -IncludeEnvironments
$nonProd = @($bap.environments | Where-Object { [string]$_['environment_type'] -ne 'Production' }).Count

$raw = @{ posts_sampled = $msgs.Count; major_change_posts = $major; action_required_posts = $actionReq; validation_nonprod_envs = $nonProd }
$summary = @(
    [pscustomobject]@{ Check = 'UpcomingMajorChanges'; Observed = "$major major / $actionReq action-required"; Note = "Graph v1.0 /admin/serviceAnnouncement/messages (n=$($msgs.Count))" }
    [pscustomobject]@{ Check = 'ValidationNonProdEnvs'; Observed = [string]$nonProd; Note = 'Power Platform BAP Admin REST API' }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-early-release-validation-check' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
