#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only agent knowledge source & SharePoint grounding scanner (Wave 3.4).
.DESCRIPTION
  Audits SharePoint Online tenant sharing settings and samples SharePoint sites via Graph v1.0
  to surface external-sharing exposure across potential Copilot Studio / M365 Copilot knowledge
  sources. Makes NO tenant writes and makes NO compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'agent-knowledge-source-scanner'
$modules = @('Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{ sites_sampled = 12; sharing_capability = 'existingExternalUserSharingOnly'; domain_restriction_mode = 'none' }
    $summary = @(
        [pscustomobject]@{ Check = 'SharePointSitesSampled'; Observed = '12'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'TenantSharingCapability'; Observed = 'existingExternalUserSharingOnly'; Note = 'DomainRestrictionMode: none (dry-run)' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }

$sp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/admin/sharepoint/settings' -ErrorAction Stop
$sitesCount = 0
$sitesStatus = 'observed'
try {
    $sitesResp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/sites?search=*&$top=50&$select=id,displayName,webUrl' -ErrorAction Stop
    $sitesCount = @($sitesResp.value).Count
} catch {
    $sitesStatus = "scope-bounded: $($_.Exception.Message)"
}

$cap = [string]($sp['sharingCapability'] ?? 'unavailable')
$domMode = [string]($sp['sharingDomainRestrictionMode'] ?? 'none')

$raw = @{ sites_sampled = $sitesCount; sites_status = $sitesStatus; sharing_capability = $cap; domain_restriction_mode = $domMode }
$summary = @(
    [pscustomobject]@{ Check = 'SharePointSitesSampled'; Observed = [string]$sitesCount; Note = "Graph v1.0 /sites ($sitesStatus)" }
    [pscustomobject]@{ Check = 'TenantSharingCapability'; Observed = $cap; Note = "DomainRestrictionMode: $domMode (Graph v1.0 /admin/sharepoint/settings)" }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-agent-knowledge-source-scan' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
