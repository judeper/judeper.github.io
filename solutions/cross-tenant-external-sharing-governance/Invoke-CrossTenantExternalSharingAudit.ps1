#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only Microsoft Entra cross-tenant access and external sharing governance auditor (Wave 3.3).
.DESCRIPTION
  Queries Microsoft Graph v1.0 for Entra cross-tenant access default policy, partner overrides,
  and SharePoint external sharing capability. Makes NO tenant writes and NO compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'cross-tenant-external-sharing-governance'
$modules = @('Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{
        partner_override_count  = 1
        b2b_inbound_configured  = $true
        sharepoint_sharing_mode = 'ExternalUserSharingOnly'
    }
    $summary = @(
        [pscustomobject]@{ Check = 'CrossTenantPartnerOverrides'; Observed = '1'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'CrossTenantDefaultPolicyObserved'; Observed = 'True'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'SharePointSharingCapability'; Observed = 'ExternalUserSharingOnly'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }

$defaultObserved = $false
$defaultNote = 'Graph v1.0 /policies/crossTenantAccessPolicy/default'
$defaultSummary = @{}
try {
    $def = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/policies/crossTenantAccessPolicy/default' -ErrorAction Stop
    $defaultObserved = $true
    $defaultSummary = [ordered]@{
        is_service_default         = [bool]($def['isServiceDefault'] ?? $false)
        has_b2b_inbound            = ($null -ne $def['b2bCollaborationInbound'])
        has_b2b_outbound           = ($null -ne $def['b2bCollaborationOutbound'])
        has_b2b_direct_connect_in  = ($null -ne $def['b2bDirectConnectInbound'])
    }
} catch {
    $defaultNote = "unavailable-or-scope-missing: $($_.Exception.Message)"
}

$partnerCount = 0
$partnerNote = 'Graph v1.0 /policies/crossTenantAccessPolicy/partners'
try {
    $partnersResp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/policies/crossTenantAccessPolicy/partners' -ErrorAction Stop
    $partnerCount = @($partnersResp.value).Count
} catch {
    $partnerNote = "unavailable-or-scope-missing: $($_.Exception.Message)"
}

$spSharing = 'unavailable'
try {
    $sp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/admin/sharepoint/settings' -ErrorAction Stop
    $spSharing = [string]($sp['sharingCapability'] ?? 'unavailable')
} catch {
    $spSharing = "unavailable: $($_.Exception.Message)"
}

$raw = @{
    cross_tenant_default_observed = $defaultObserved
    cross_tenant_default          = $defaultSummary
    partner_override_count        = $partnerCount
    sharepoint_sharing_capability = $spSharing
}

$summary = @(
    [pscustomobject]@{ Check = 'CrossTenantPartnerOverrides'; Observed = [string]$partnerCount; Note = $partnerNote }
    [pscustomobject]@{ Check = 'CrossTenantDefaultPolicyObserved'; Observed = [string]$defaultObserved; Note = $defaultNote }
    [pscustomobject]@{ Check = 'SharePointSharingCapability'; Observed = $spSharing; Note = 'Graph v1.0 /admin/sharepoint/settings' }
)

Write-TrailwrightEvidence `
    -Slug $slug `
    -Scenario 'live-ga-tenant-cross-tenant-external-sharing-audit' `
    -OutputRoot $OutputRoot `
    -RawData $raw `
    -SummaryRows $summary `
    -ModuleNames $modules
