#Requires -Version 7.0
<#
.SYNOPSIS
  Wave 3.1 Solution: m365-copilot-readiness-audit (Read-Only)
  Collects live Microsoft 365 Copilot license SKU posture, SharePoint tenant sharing defaults,
  and active SharePoint site inventory via Microsoft Graph.
.DESCRIPTION
  Read-only governance script using Microsoft.Graph.Authentication (Invoke-MgGraphRequest).
  Requires Organization.Read.All, Sites.Read.All, SharePointTenantSettings.Read.All (optional).
  Makes zero tenant modifications and makes no compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'm365-copilot-readiness-audit'
$modules = @('Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{
        subscribed_sku_count = 3
        copilot_skus         = @(
            @{ sku_part_number = 'Microsoft_365_Copilot'; enabled = 10; consumed = 4; capability_status = 'Enabled' }
        )
        sharepoint_settings  = @{
            sharing_capability            = 'ExistingExternalUserSharingOnly'
            is_resharing_by_external_allowed = $false
            is_legacy_auth_protocols_enabled = $false
        }
        site_sample_count    = 5
    }
    $summary = @(
        [pscustomobject]@{ Check = 'SubscribedSkuCount'; Observed = '3'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'CopilotSkusObserved'; Observed = '1'; Note = 'Consumed: 4/10 (dry-run)' }
        [pscustomobject]@{ Check = 'SharePointSharingCapability'; Observed = 'ExistingExternalUserSharingOnly'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'SharePointSitesSampled'; Observed = '5'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) {
    throw "No active Microsoft Graph session. Run Connect-MgGraph first."
}

$skusResp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/subscribedSkus' -ErrorAction Stop
$allSkus = @($skusResp.value)
$copilotSkus = @($allSkus | Where-Object { $_.skuPartNumber -match 'COPILOT|M365_F|SPE_E5|ENTERPRISEPACK' } | ForEach-Object {
    [ordered]@{
        sku_part_number   = $_.skuPartNumber
        capability_status = $_.capabilityStatus
        enabled           = [int]($_.prepaidUnits.enabled ?? 0)
        consumed          = [int]($_.consumedUnits ?? 0)
    }
})

$spSettings = @{ status = 'unavailable-or-scope-missing' }
try {
    $spResp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/admin/sharepoint/settings' -ErrorAction Stop
    $spSettings = [ordered]@{
        sharing_capability               = $spResp.sharingCapability
        is_resharing_by_external_allowed = $spResp.isResharingByExternalUsersEnabled
        is_legacy_auth_protocols_enabled = $spResp.isLegacyAuthProtocolsEnabled
        is_loop_enabled                  = $spResp.isLoopEnabled
    }
} catch {
    $spSettings = @{ note = $_.Exception.Message }
}

$siteCount = 0
$siteSample = @()
try {
    $sitesResp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/sites?search=*&$top=50&$select=id,name,displayName,webUrl,createdDateTime' -ErrorAction Stop
    $sites = @($sitesResp.value)
    $siteCount = $sites.Count
    $siteSample = @($sites | Select-Object -First 10 | ForEach-Object {
        [ordered]@{
            name         = $_.name
            display_name = $_.displayName
            created_utc  = $_.createdDateTime
        }
    })
} catch {
    $siteSample = @(@{ note = $_.Exception.Message })
}

$raw = @{
    subscribed_sku_count = $allSkus.Count
    copilot_skus         = $copilotSkus
    sharepoint_settings  = $spSettings
    site_sample_count    = $siteCount
    site_sample          = $siteSample
}

$sharingVal = if ($spSettings.Contains('sharing_capability')) { [string]$spSettings['sharing_capability'] } else { 'unavailable' }
$skuNames = @($copilotSkus | ForEach-Object { $_['sku_part_number'] }) -join ', '

$summary = @(
    [pscustomobject]@{ Check = 'SubscribedSkuCount'; Observed = [string]$allSkus.Count; Note = 'Graph v1.0 /subscribedSkus' }
    [pscustomobject]@{ Check = 'RelevantSkusObserved'; Observed = [string]$copilotSkus.Count; Note = $skuNames }
    [pscustomobject]@{ Check = 'SharePointSharingCapability'; Observed = $sharingVal; Note = 'Graph v1.0 /admin/sharepoint/settings' }
    [pscustomobject]@{ Check = 'SharePointSitesSampled'; Observed = [string]$siteCount; Note = 'Graph v1.0 /sites?search=* ($top=50)' }
)

Write-TrailwrightEvidence `
    -Slug $slug `
    -Scenario 'live-ga-tenant-m365-copilot-readiness-and-sharepoint-posture' `
    -OutputRoot $OutputRoot `
    -RawData $raw `
    -SummaryRows $summary `
    -ModuleNames $modules
