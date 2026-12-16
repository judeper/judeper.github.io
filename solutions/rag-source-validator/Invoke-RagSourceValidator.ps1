#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only RAG grounding source & SharePoint/Purview labeling validator (Wave 3.4).
.DESCRIPTION
  Validates SharePoint tenant sharing posture via Graph v1.0 alongside Purview sensitivity label
  inventory (if IPPSSession is active) to assess retrieval-augmented generation (RAG) source
  governance. Makes NO tenant writes and makes NO compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'rag-source-validator'
$modules = @('Microsoft.Graph.Authentication', 'ExchangeOnlineManagement')

if ($DryRun) {
    $raw = @{ sharing_capability = 'existingExternalUserSharingOnly'; sensitivity_labels = 5; label_policies = 1 }
    $summary = @(
        [pscustomobject]@{ Check = 'SharePointGroundingSharing'; Observed = 'existingExternalUserSharingOnly'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'PurviewSensitivityLabels'; Observed = '5'; Note = 'Label policies: 1 (dry-run)' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }
$sp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/admin/sharepoint/settings' -ErrorAction Stop
$cap = [string]($sp['sharingCapability'] ?? 'unavailable')

$labels = 0
$labelPols = 0
$purviewStatus = 'observed'
try {
    if (Get-Command Get-Label -ErrorAction SilentlyContinue) { $labels = @(Get-Label -ErrorAction Stop).Count } else { $purviewStatus = 'ipps-session-not-connected' }
    if (Get-Command Get-LabelPolicy -ErrorAction SilentlyContinue) { $labelPols = @(Get-LabelPolicy -ErrorAction Stop).Count }
} catch {
    $purviewStatus = "unavailable: $($_.Exception.Message)"
}

$raw = @{ sharing_capability = $cap; sensitivity_labels = $labels; label_policies = $labelPols; purview_status = $purviewStatus }
$summary = @(
    [pscustomobject]@{ Check = 'SharePointGroundingSharing'; Observed = $cap; Note = 'Graph v1.0 /admin/sharepoint/settings' }
    [pscustomobject]@{ Check = 'PurviewSensitivityLabels'; Observed = [string]$labels; Note = "Label policies: $labelPols ($purviewStatus)" }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-rag-source-validation-audit' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
