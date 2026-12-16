#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only action confirmation & high-impact connector governance auditor (Wave 3.4).
.DESCRIPTION
  Audits Power Platform connector DLP policies via BAP Admin REST API to identify policies lacking
  blocked or business-segregated connector controls, alongside Entra Conditional Access grant
  controls requiring MFA or stronger authentication for high-impact actions.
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

$slug = 'action-confirmation-auditor'
$modules = @('Az.Accounts', 'Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{ dlp_policies = 1; policies_with_business_group = 1; mfa_grant_ca_policies = 2 }
    $summary = @(
        [pscustomobject]@{ Check = 'PowerPlatformDlpPolicies'; Observed = '1'; Note = 'Policies with business-group segregation: 1 (dry-run)' }
        [pscustomobject]@{ Check = 'CaPoliciesRequiringMfa'; Observed = '2'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$bap = Get-TrailwrightPowerPlatformBapData -IncludeDlpPolicies
$dlps = @($bap.dlp_policies)
$withBiz = @($dlps | Where-Object { $_['business_connectors'] -gt 0 }).Count

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }
$caResp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/identity/conditionalAccess/policies' -ErrorAction Stop
$caPolicies = @($caResp.value)
$mfaPolicies = @($caPolicies | Where-Object {
    $_['grantControls'] -and $_['grantControls']['builtInControls'] -and (@($_['grantControls']['builtInControls']) -contains 'mfa')
}).Count

$raw = @{ dlp_policies = $dlps.Count; policies_with_business_group = $withBiz; total_ca_policies = $caPolicies.Count; mfa_grant_ca_policies = $mfaPolicies }
$summary = @(
    [pscustomobject]@{ Check = 'PowerPlatformDlpPolicies'; Observed = [string]$dlps.Count; Note = "Policies with business-group segregation: $withBiz (BAP REST)" }
    [pscustomobject]@{ Check = 'CaPoliciesRequiringMfa'; Observed = "$mfaPolicies/$($caPolicies.Count)"; Note = 'Graph v1.0 /identity/conditionalAccess/policies' }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-action-confirmation-and-connector-audit' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
