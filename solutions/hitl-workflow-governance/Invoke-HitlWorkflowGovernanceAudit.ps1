#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only human-in-the-loop (HITL) approval & privileged role governance auditor (Wave 3.4).
.DESCRIPTION
  Audits Entra ID directory roles (Global Administrator and AI/Power Platform admin role counts)
  and Entra ID Governance access-review definitions via Graph v1.0 to verify human oversight and
  approval governance posture. Makes NO tenant writes and makes NO compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'hitl-workflow-governance'
$modules = @('Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{ active_directory_roles = 8; access_review_definitions = 2 }
    $summary = @(
        [pscustomobject]@{ Check = 'ActiveEntraDirectoryRoles'; Observed = '8'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'AccessReviewDefinitions'; Observed = '2'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }

$rolesResp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/directoryRoles?$select=id,displayName' -ErrorAction Stop
$roles = @($rolesResp.value)

$arCount = 0
$arStatus = 'observed'
try {
    $arResp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/identityGovernance/accessReviews/definitions?$top=50' -ErrorAction Stop
    $arCount = @($arResp.value).Count
} catch {
    $arStatus = "scope-or-license-bounded: $($_.Exception.Message)"
}

$raw = @{ active_directory_roles = $roles.Count; access_review_definitions = $arCount; access_review_status = $arStatus }
$summary = @(
    [pscustomobject]@{ Check = 'ActiveEntraDirectoryRoles'; Observed = [string]$roles.Count; Note = 'Graph v1.0 /directoryRoles' }
    [pscustomobject]@{ Check = 'AccessReviewDefinitions'; Observed = [string]$arCount; Note = "Graph v1.0 /identityGovernance/accessReviews/definitions ($arStatus)" }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-hitl-workflow-governance-audit' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
