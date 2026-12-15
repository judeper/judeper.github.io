#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only Microsoft 365 & SharePoint inactivity timeout posture auditor (Wave 3.3).
.DESCRIPTION
  Audits SharePoint idle session sign-out settings via Graph v1.0 /admin/sharepoint/settings
  and Entra Conditional Access sign-in frequency controls via /identity/conditionalAccess/policies.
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

$slug = 'inactivity-timeout-enforcement'
$modules = @('Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{
        idle_session_sign_out_enabled = $true
        sign_out_after_seconds        = 3600
        ca_sign_in_frequency_policies = 2
    }
    $summary = @(
        [pscustomobject]@{ Check = 'SharePointIdleSessionSignOut'; Observed = 'True'; Note = 'SignOutAfterSeconds: 3600 (dry-run)' }
        [pscustomobject]@{ Check = 'CaSignInFrequencyPolicies'; Observed = '2'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }

$idleEnabled = $false
$idleSeconds = 0
$idleNote = 'Graph v1.0 /admin/sharepoint/settings (idleSessionSignOut)'
try {
    $sp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/admin/sharepoint/settings' -ErrorAction Stop
    $iso = $sp['idleSessionSignOut']
    if ($iso) {
        $idleEnabled = [bool]($iso['isEnabled'] ?? $false)
        $idleSeconds = [int]($iso['signOutAfterInSeconds'] ?? 0)
    }
} catch {
    $idleNote = "unavailable: $($_.Exception.Message)"
}

$caResp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/identity/conditionalAccess/policies' -ErrorAction Stop
$sifPolicies = @($caResp.value | Where-Object {
    $sc = $_['sessionControls']
    ($sc -and $sc['signInFrequency'] -and $sc['signInFrequency']['isEnabled'] -eq $true)
})

$raw = @{
    idle_session_sign_out_enabled = $idleEnabled
    sign_out_after_seconds        = $idleSeconds
    ca_sign_in_frequency_policies = $sifPolicies.Count
}

$summary = @(
    [pscustomobject]@{ Check = 'SharePointIdleSessionSignOut'; Observed = [string]$idleEnabled; Note = "SignOutAfterSeconds: $idleSeconds ($idleNote)" }
    [pscustomobject]@{ Check = 'CaSignInFrequencyPolicies'; Observed = [string]$sifPolicies.Count; Note = 'Graph v1.0 /identity/conditionalAccess/policies' }
)

Write-TrailwrightEvidence `
    -Slug $slug `
    -Scenario 'live-ga-tenant-inactivity-timeout-posture-audit' `
    -OutputRoot $OutputRoot `
    -RawData $raw `
    -SummaryRows $summary `
    -ModuleNames $modules
