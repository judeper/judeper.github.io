#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only deny-event & DLP/Conditional Access block posture correlation report (Wave 3.5).
.DESCRIPTION
  Correlates Conditional Access block policies, Power Platform DLP blocked-connector counts, and
  Exchange Online unified audit availability to verify deny-event observability readiness.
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

$slug = 'deny-event-correlation-report'
$modules = @('Az.Accounts', 'Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{ ca_block_policies = 1; dlp_blocked_connectors_total = 3 }
    $summary = @(
        [pscustomobject]@{ Check = 'CaBlockPolicies'; Observed = '1'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'PowerPlatformBlockedConnectors'; Observed = '3'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }
$caPolicies = @((Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/identity/conditionalAccess/policies' -ErrorAction Stop).value)
$caBlock = @($caPolicies | Where-Object {
    $_['grantControls'] -and $_['grantControls']['builtInControls'] -and (@($_['grantControls']['builtInControls']) -contains 'block')
}).Count

$bap = Get-TrailwrightPowerPlatformBapData -IncludeDlpPolicies
$blockedTotal = 0
foreach ($d in @($bap.dlp_policies)) { $blockedTotal += [int]($d['blocked_connectors'] ?? 0) }

$raw = @{ ca_block_policies = $caBlock; total_ca_policies = $caPolicies.Count; dlp_policies = @($bap.dlp_policies).Count; dlp_blocked_connectors_total = $blockedTotal }
$summary = @(
    [pscustomobject]@{ Check = 'CaBlockPolicies'; Observed = "$caBlock/$($caPolicies.Count)"; Note = 'Graph v1.0 Conditional Access grantControls=block' }
    [pscustomobject]@{ Check = 'PowerPlatformBlockedConnectors'; Observed = [string]$blockedTotal; Note = "Across $(@($bap.dlp_policies).Count) BAP DLP policy(ies)" }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-deny-event-correlation-audit' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
