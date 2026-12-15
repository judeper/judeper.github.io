#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only Microsoft 365 Copilot license assignment and Entra access-review posture auditor (Wave 3.2).
.DESCRIPTION
  Queries Microsoft Graph v1.0 for subscribed SKUs, licensed user counts (aggregate counts only;
  no UPNs or display names persisted in sanitized output), and Entra ID Governance access-review
  definitions (gracefully reports permission/licensing boundary if Identity Governance is unavailable).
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

$slug = 'm365-copilot-license-access-audit'
$modules = @('Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{
        subscribed_sku_count     = 5
        licensed_user_count      = 42
        unlicensed_user_count    = 8
        access_review_count      = 2
        access_review_status     = 'observed'
    }
    $summary = @(
        [pscustomobject]@{ Check = 'SubscribedSkuCount'; Observed = '5'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'LicensedUsersSampled'; Observed = '42'; Note = 'Unlicensed: 8 (dry-run)' }
        [pscustomobject]@{ Check = 'EntraAccessReviewDefinitions'; Observed = '2'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) {
    throw "No active Microsoft Graph session. Run Connect-MgGraph first."
}

$skusResp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/subscribedSkus' -ErrorAction Stop
$skus = @($skusResp.value)
$skuSummary = @($skus | ForEach-Object {
    [ordered]@{
        sku_part_number   = $_['skuPartNumber']
        capability_status = $_['capabilityStatus']
        enabled           = [int]($_['prepaidUnits']['enabled'] ?? 0)
        consumed          = [int]($_['consumedUnits'] ?? 0)
    }
})

$usersResp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/users?$select=id,accountEnabled,assignedLicenses&$top=100' -ErrorAction Stop
$users = @($usersResp.value)
$licensedUsers = @($users | Where-Object { @($_['assignedLicenses']).Count -gt 0 }).Count
$unlicensedUsers = $users.Count - $licensedUsers
$disabledWithLicense = @($users | Where-Object { $_['accountEnabled'] -eq $false -and @($_['assignedLicenses']).Count -gt 0 }).Count

$reviewCount = 0
$reviewStatus = 'observed'
$reviewNote = 'Graph v1.0 /identityGovernance/accessReviews/definitions'
try {
    $revResp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/identityGovernance/accessReviews/definitions?$top=50' -ErrorAction Stop
    $reviewCount = @($revResp.value).Count
} catch {
    $reviewStatus = 'unavailable-or-unlicensed'
    $reviewNote = $_.Exception.Message
}

$raw = @{
    subscribed_sku_count            = $skus.Count
    skus                            = $skuSummary
    users_sampled                   = $users.Count
    licensed_user_count             = $licensedUsers
    unlicensed_user_count           = $unlicensedUsers
    disabled_users_with_licenses    = $disabledWithLicense
    access_review_definition_count  = $reviewCount
    access_review_query_status      = $reviewStatus
}

$summary = @(
    [pscustomobject]@{ Check = 'SubscribedSkuCount'; Observed = [string]$skus.Count; Note = 'Graph v1.0 /subscribedSkus' }
    [pscustomobject]@{ Check = 'LicensedUsersSampled'; Observed = "$licensedUsers/$($users.Count)"; Note = "Disabled users holding licenses: $disabledWithLicense" }
    [pscustomobject]@{ Check = 'EntraAccessReviewDefinitions'; Observed = [string]$reviewCount; Note = "$reviewStatus ($reviewNote)" }
)

Write-TrailwrightEvidence `
    -Slug $slug `
    -Scenario 'live-ga-tenant-copilot-license-and-access-review-audit' `
    -OutputRoot $OutputRoot `
    -RawData $raw `
    -SummaryRows $summary `
    -ModuleNames $modules
