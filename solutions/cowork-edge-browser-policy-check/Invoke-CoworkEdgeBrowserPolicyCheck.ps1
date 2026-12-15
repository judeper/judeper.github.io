#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only Microsoft Edge for Business and Copilot Cowork browser-control policy verifier (Wave 3.2).
.DESCRIPTION
  Queries Microsoft Graph for Intune device configuration profiles and App Protection (MAM) policies
  relevant to Microsoft Edge for Business / Copilot Cowork browser controls. Gracefully records
  permission or Intune-licensing boundaries when DeviceManagement scopes are absent.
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

$slug = 'cowork-edge-browser-policy-check'
$modules = @('Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{
        device_config_profile_count = 3
        edge_related_profile_count  = 1
        mam_policy_count            = 2
        intune_query_status         = 'observed'
    }
    $summary = @(
        [pscustomobject]@{ Check = 'DeviceConfigurationProfiles'; Observed = '3'; Note = 'Edge/Browser-named profiles: 1 (dry-run)' }
        [pscustomobject]@{ Check = 'AppProtectionMamPolicies'; Observed = '2'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'IntunePolicyQueryStatus'; Observed = 'observed'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) {
    throw "No active Microsoft Graph session. Run Connect-MgGraph first."
}

$dcCount = 0
$edgeCount = 0
$dcStatus = 'observed'
$dcProfiles = @()
try {
    $dcResp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/deviceManagement/deviceConfigurations?$top=100' -ErrorAction Stop
    $items = @($dcResp.value)
    $dcCount = $items.Count
    $dcProfiles = @($items | ForEach-Object {
        $name = [string]($_['displayName'] ?? '')
        $isEdge = ($name -match '(?i)edge|browser|cowork|copilot')
        if ($isEdge) { $edgeCount++ }
        [ordered]@{
            display_name   = $name
            odata_type     = [string]($_['@odata.type'] ?? '')
            is_edge_named  = $isEdge
        }
    })
} catch {
    $dcStatus = "unavailable-or-scope-missing: $($_.Exception.Message)"
}

$mamCount = 0
$mamStatus = 'observed'
try {
    $mamResp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/deviceAppManagement/managedAppPolicies?$top=100' -ErrorAction Stop
    $mamCount = @($mamResp.value).Count
} catch {
    $mamStatus = "unavailable-or-scope-missing: $($_.Exception.Message)"
}

$raw = @{
    device_configuration_count  = $dcCount
    edge_named_profile_count    = $edgeCount
    device_configurations       = $dcProfiles
    device_config_query_status  = $dcStatus
    mam_policy_count            = $mamCount
    mam_query_status            = $mamStatus
}

$summary = @(
    [pscustomobject]@{ Check = 'DeviceConfigurationProfiles'; Observed = [string]$dcCount; Note = "Edge/Cowork-named: $edgeCount ($dcStatus)" }
    [pscustomobject]@{ Check = 'AppProtectionMamPolicies'; Observed = [string]$mamCount; Note = $mamStatus }
    [pscustomobject]@{ Check = 'IntunePolicyQueryStatus'; Observed = $(if ($dcStatus -eq 'observed' -or $mamStatus -eq 'observed') { 'observed' } else { 'scope-or-license-bounded' }); Note = 'Graph v1.0 deviceManagement & deviceAppManagement' }
)

Write-TrailwrightEvidence `
    -Slug $slug `
    -Scenario 'live-ga-tenant-cowork-edge-browser-policy-check' `
    -OutputRoot $OutputRoot `
    -RawData $raw `
    -SummaryRows $summary `
    -ModuleNames $modules
