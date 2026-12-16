#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only MIME-type & file-extension upload restriction auditor (Wave 3.7).
.DESCRIPTION
  Audits SharePoint Online tenant file-type/sync exclusion settings via Graph v1.0
  (/admin/sharepoint/settings -> excludedFileExtensionsForSyncApp) alongside Intune device
  configuration profiles to verify attachment and MIME-type restriction controls.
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

$slug = 'mime-type-restrictions'
$modules = @('Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{ excluded_sync_extensions_count = 3; device_config_profiles = 1 }
    $summary = @(
        [pscustomobject]@{ Check = 'SharePointExcludedFileExtensions'; Observed = '3'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'IntuneDeviceConfigProfiles'; Observed = '1'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }
$sp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/admin/sharepoint/settings' -ErrorAction Stop
$excluded = @($sp['excludedFileExtensionsForSyncApp'])

$dcCount = 0
$dcStatus = 'observed'
try {
    $dc = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/deviceManagement/deviceConfigurations?$top=100' -ErrorAction Stop
    $dcCount = @($dc.value).Count
} catch { $dcStatus = "scope-bounded: $($_.Exception.Message)" }

$raw = @{ excluded_sync_extensions_count = $excluded.Count; excluded_sync_extensions = $excluded; device_config_profiles = $dcCount; device_config_status = $dcStatus }
$summary = @(
    [pscustomobject]@{ Check = 'SharePointExcludedFileExtensions'; Observed = [string]$excluded.Count; Note = 'Graph v1.0 /admin/sharepoint/settings (excludedFileExtensionsForSyncApp)' }
    [pscustomobject]@{ Check = 'IntuneDeviceConfigProfiles'; Observed = [string]$dcCount; Note = "Graph v1.0 /deviceManagement/deviceConfigurations ($dcStatus)" }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-mime-type-restrictions-audit' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
