#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only agent communication and connector restriction detector (Wave 3.3).
.DESCRIPTION
  Audits Power Platform connector DLP policies via BAP Admin REST API (apiPolicies) to verify
  whether tenant-wide connector blocks exist, plus Microsoft Graph authorizationPolicy guest
  and external-user communication posture. Makes NO tenant writes and NO compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'agent-communication-restriction-detector'
$modules = @('Az.Accounts', 'Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{
        dlp_policy_count         = 1
        policies_with_blocked    = 1
        allow_invites_from       = 'adminsAndGuestInviters'
    }
    $summary = @(
        [pscustomobject]@{ Check = 'PowerPlatformDlpPolicies'; Observed = '1'; Note = 'Policies blocking >=1 connector: 1 (dry-run)' }
        [pscustomobject]@{ Check = 'EntraAllowInvitesFrom'; Observed = 'adminsAndGuestInviters'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$bap = Get-TrailwrightPowerPlatformBapData -IncludeDlpPolicies
$dlps = @($bap.dlp_policies)
$withBlocked = @($dlps | Where-Object { $_['blocked_connectors'] -gt 0 }).Count

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }

$allowInvites = 'unavailable'
try {
    $authPol = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/policies/authorizationPolicy' -ErrorAction Stop
    $allowInvites = [string]($authPol['allowInvitesFrom'] ?? 'unavailable')
} catch {
    $allowInvites = "unavailable: $($_.Exception.Message)"
}

$raw = @{
    dlp_policy_count      = $dlps.Count
    policies_with_blocked = $withBlocked
    dlp_policies          = $dlps
    allow_invites_from    = $allowInvites
}

$summary = @(
    [pscustomobject]@{ Check = 'PowerPlatformDlpPolicies'; Observed = [string]$dlps.Count; Note = "Policies blocking >=1 connector: $withBlocked" }
    [pscustomobject]@{ Check = 'EntraAllowInvitesFrom'; Observed = $allowInvites; Note = 'Graph v1.0 /policies/authorizationPolicy' }
)

Write-TrailwrightEvidence `
    -Slug $slug `
    -Scenario 'live-ga-tenant-agent-communication-restriction-audit' `
    -OutputRoot $OutputRoot `
    -RawData $raw `
    -SummaryRows $summary `
    -ModuleNames $modules
