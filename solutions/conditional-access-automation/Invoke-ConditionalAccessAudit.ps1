#Requires -Version 7.0
<#
.SYNOPSIS
  Wave 3.1 Solution: conditional-access-automation (Read-Only)
  Exports Microsoft Entra ID Conditional Access policies, summarizes state and grant controls
  relevant to Microsoft 365 Copilot and agent workloads, and emits a drift baseline.
.DESCRIPTION
  Read-only governance script using Microsoft.Graph.Authentication (Invoke-MgGraphRequest).
  Requires Policy.Read.All. Makes zero tenant modifications and makes no compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'conditional-access-automation'
$modules = @('Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{
        policy_count            = 2
        enabled_count           = 1
        report_only_count       = 1
        disabled_count          = 0
        block_legacy_auth_count = 1
        mfa_or_strength_count   = 1
        policies                = @(
            @{ display_name = 'CA-01-Block-Legacy-Auth'; state = 'enabled'; include_apps = @('All'); grant_controls = @('block') }
            @{ display_name = 'CA-02-Require-MFA-M365'; state = 'enabledForReportingButNotEnforced'; include_apps = @('Office365'); grant_controls = @('mfa') }
        )
    }
    $summary = @(
        [pscustomobject]@{ Check = 'TotalConditionalAccessPolicies'; Observed = '2'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'EnabledPolicies'; Observed = '1'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'ReportOnlyPolicies'; Observed = '1'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'MfaOrAuthStrengthPolicies'; Observed = '1'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) {
    throw "No active Microsoft Graph session. Run Connect-MgGraph -Scopes 'Policy.Read.All' first."
}

$resp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/identity/conditionalAccess/policies' -ErrorAction Stop
$items = @($resp.value)

$policies = @($items | ForEach-Object {
    $grant = @()
    if ($_.grantControls -and $_.grantControls.builtInControls) {
        $grant = @($_.grantControls.builtInControls)
    }
    $authStrength = $null
    if ($_.grantControls -and $_.grantControls.authenticationStrength) {
        $authStrength = $_.grantControls.authenticationStrength.displayName
    }
    $clientAppTypes = @()
    if ($_.conditions -and $_.conditions.clientAppTypes) {
        $clientAppTypes = @($_.conditions.clientAppTypes)
    }
    $includeApps = @()
    if ($_.conditions -and $_.conditions.applications -and $_.conditions.applications.includeApplications) {
        $includeApps = @($_.conditions.applications.includeApplications)
    }
    [ordered]@{
        id              = $_.id
        display_name    = $_.displayName
        state           = $_.state
        include_apps    = $includeApps
        client_apps     = $clientAppTypes
        grant_controls  = $grant
        auth_strength   = $authStrength
        modified_utc    = $_.modifiedDateTime
    }
})

$enabled = @($policies | Where-Object { $_.state -eq 'enabled' }).Count
$reportOnly = @($policies | Where-Object { $_.state -eq 'enabledForReportingButNotEnforced' }).Count
$disabled = @($policies | Where-Object { $_.state -eq 'disabled' }).Count
$mfaOrStrength = @($policies | Where-Object { ($_.grant_controls -contains 'mfa') -or (-not [string]::IsNullOrEmpty($_.auth_strength)) }).Count
$legacyBlock = @($policies | Where-Object { ($_.grant_controls -contains 'block') -and (($_.client_apps -contains 'exchangeActiveSync') -or ($_.client_apps -contains 'other')) }).Count

$raw = @{
    policy_count            = $policies.Count
    enabled_count           = $enabled
    report_only_count       = $reportOnly
    disabled_count          = $disabled
    block_legacy_auth_count = $legacyBlock
    mfa_or_strength_count   = $mfaOrStrength
    policies                = $policies
}

$summary = @(
    [pscustomobject]@{ Check = 'TotalConditionalAccessPolicies'; Observed = [string]$policies.Count; Note = 'Graph v1.0 /identity/conditionalAccess/policies' }
    [pscustomobject]@{ Check = 'EnabledPolicies'; Observed = [string]$enabled; Note = "Report-only: $reportOnly; Disabled: $disabled" }
    [pscustomobject]@{ Check = 'LegacyAuthBlockPolicies'; Observed = [string]$legacyBlock; Note = 'Policies blocking exchangeActiveSync/other clientAppTypes' }
    [pscustomobject]@{ Check = 'MfaOrAuthStrengthPolicies'; Observed = [string]$mfaOrStrength; Note = 'Policies requiring MFA or Authentication Strength' }
)

Write-TrailwrightEvidence `
    -Slug $slug `
    -Scenario 'live-ga-tenant-conditional-access-baseline-export' `
    -OutputRoot $OutputRoot `
    -RawData $raw `
    -SummaryRows $summary `
    -ModuleNames $modules
