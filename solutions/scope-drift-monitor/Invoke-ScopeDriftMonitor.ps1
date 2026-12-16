#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only OAuth2 permission grant & API scope drift monitor (Wave 3.5).
.DESCRIPTION
  Audits Microsoft Entra OAuth2 delegated permission grants (/oauth2PermissionGrants?$top=100)
  via Graph v1.0 to count tenant-wide (AllPrincipals) admin consents and detect high-privilege
  scope sprawl. Makes NO tenant writes and makes NO compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'scope-drift-monitor'
$modules = @('Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{ total_oauth2_grants = 15; all_principals_grants = 6; write_or_all_scope_grants = 3 }
    $summary = @(
        [pscustomobject]@{ Check = 'OAuth2PermissionGrantsSampled'; Observed = '15'; Note = 'AllPrincipals tenant-wide grants: 6 (dry-run)' }
        [pscustomobject]@{ Check = 'HighPrivilegeWriteAllGrants'; Observed = '3'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }

$grants = @((Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/oauth2PermissionGrants?$top=100' -ErrorAction Stop).value)
$allPrinc = @($grants | Where-Object { $_['consentType'] -eq 'AllPrincipals' }).Count
$highPriv = @($grants | Where-Object { [string]($_['scope'] ?? '') -match '(?i)ReadWrite\.All|Directory\.AccessAsUser\.All|Mail\.Send' }).Count

$raw = @{ total_oauth2_grants = $grants.Count; all_principals_grants = $allPrinc; write_or_all_scope_grants = $highPriv }
$summary = @(
    [pscustomobject]@{ Check = 'OAuth2PermissionGrantsSampled'; Observed = [string]$grants.Count; Note = "AllPrincipals tenant-wide grants: $allPrinc (Graph v1.0 /oauth2PermissionGrants)" }
    [pscustomobject]@{ Check = 'HighPrivilegeWriteAllGrants'; Observed = [string]$highPriv; Note = 'Grants containing ReadWrite.All / Directory.AccessAsUser.All / Mail.Send' }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-oauth-scope-drift-monitor' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
