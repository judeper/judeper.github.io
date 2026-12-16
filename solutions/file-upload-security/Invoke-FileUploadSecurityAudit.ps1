#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only file upload & SharePoint/Intune content-handling security auditor (Wave 3.4).
.DESCRIPTION
  Audits SharePoint Online tenant file-sharing and anonymous link settings via Graph v1.0
  /admin/sharepoint/settings alongside Intune device configuration & MAM policies to verify
  file-upload and browser-upload guardrails. Makes NO tenant writes and NO compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'file-upload-security'
$modules = @('Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{ default_sharing_link_type = 'internal'; is_file_sync_restricted = $false; mam_policies = 1 }
    $summary = @(
        [pscustomobject]@{ Check = 'SharePointDefaultLinkType'; Observed = 'internal'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'IntuneMamPolicies'; Observed = '1'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }

$sp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/admin/sharepoint/settings' -ErrorAction Stop
$linkType = [string]($sp['sharingCapability'] ?? 'unavailable')
$syncRestricted = [bool]($sp['isUnmanagedSyncAppForTenantRestricted'] ?? $false)

$mamCount = 0
$mamStatus = 'observed'
try {
    $mamResp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/deviceAppManagement/managedAppPolicies?$top=100' -ErrorAction Stop
    $mamCount = @($mamResp.value).Count
} catch {
    $mamStatus = "scope-bounded: $($_.Exception.Message)"
}

$raw = @{ sharing_capability = $linkType; unmanaged_sync_restricted = $syncRestricted; mam_policies = $mamCount; mam_status = $mamStatus }
$summary = @(
    [pscustomobject]@{ Check = 'SharePointSharingAndSync'; Observed = $linkType; Note = "UnmanagedSyncRestricted: $syncRestricted (Graph v1.0 /admin/sharepoint/settings)" }
    [pscustomobject]@{ Check = 'IntuneMamPolicies'; Observed = [string]$mamCount; Note = "Graph v1.0 /deviceAppManagement/managedAppPolicies ($mamStatus)" }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-file-upload-security-audit' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
