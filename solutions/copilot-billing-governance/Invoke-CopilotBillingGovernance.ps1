#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only Copilot billing & license utilization governance auditor (Wave 3.5).
.DESCRIPTION
  Audits Microsoft 365 Copilot & Power Platform subscribed SKUs for unassigned/over-provisioned
  capacity and capabilityStatus via Graph v1.0 /subscribedSkus.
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

$slug = 'copilot-billing-governance'
$modules = @('Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{ active_skus = 18; warning_or_suspended_skus = 0; unassigned_seat_capacity = 120 }
    $summary = @(
        [pscustomobject]@{ Check = 'ActiveVsSuspendedSkus'; Observed = '18 active / 0 warning-suspended'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'UnassignedSeatCapacity'; Observed = '120'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }
$skus = @((Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/subscribedSkus' -ErrorAction Stop).value)

$active = 0; $warnSusp = 0; $unassigned = 0
foreach ($s in $skus) {
    $st = [string]($s['capabilityStatus'] ?? '')
    if ($st -eq 'Enabled') { $active++ } else { $warnSusp++ }
    $enabled = if ($s['prepaidUnits'] -and $s['prepaidUnits']['enabled']) { [int]$s['prepaidUnits']['enabled'] } else { 0 }
    $cons = [int]($s['consumedUnits'] ?? 0)
    if ($enabled -lt 100000 -and $enabled -gt $cons) { $unassigned += ($enabled - $cons) }
}

$raw = @{ total_skus = $skus.Count; active_skus = $active; warning_or_suspended_skus = $warnSusp; unassigned_seat_capacity = $unassigned }
$summary = @(
    [pscustomobject]@{ Check = 'ActiveVsSuspendedSkus'; Observed = "$active active / $warnSusp non-enabled"; Note = 'Graph v1.0 /subscribedSkus' }
    [pscustomobject]@{ Check = 'UnassignedSeatCapacity'; Observed = [string]$unassigned; Note = 'Excludes viral/unlimited (>100k) plans' }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-copilot-billing-governance-audit' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
