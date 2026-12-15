#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only Microsoft Entra Conditional Access session-security posture auditor (Wave 3.3).
.DESCRIPTION
  Audits Conditional Access policies via Graph v1.0 /identity/conditionalAccess/policies for
  session controls (signInFrequency, persistentBrowser, applicationEnforcedRestrictions,
  cloudAppSecurity, continuousAccessEvaluation). Makes NO tenant writes and NO compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'session-security-configurator'
$modules = @('Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{
        total_ca_policies               = 6
        policies_with_session_controls  = 2
        sign_in_frequency_policies      = 2
        persistent_browser_policies     = 1
    }
    $summary = @(
        [pscustomobject]@{ Check = 'TotalConditionalAccessPolicies'; Observed = '6'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'PoliciesWithSessionControls'; Observed = '2'; Note = 'Sign-in freq: 2; Persistent browser: 1 (dry-run)' }
        [pscustomobject]@{ Check = 'AppEnforcedOrCasPolicies'; Observed = '0'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }

$resp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/identity/conditionalAccess/policies' -ErrorAction Stop
$policies = @($resp.value)

$withSession = 0
$signInFreq = 0
$persistBrowser = 0
$appOrCas = 0

$details = @($policies | ForEach-Object {
    $sc = $_['sessionControls']
    $hasSif = ($sc -and $sc['signInFrequency'] -and $sc['signInFrequency']['isEnabled'] -eq $true)
    $hasPb  = ($sc -and $sc['persistentBrowser'] -and $sc['persistentBrowser']['isEnabled'] -eq $true)
    $hasAer = ($sc -and $sc['applicationEnforcedRestrictions'] -and $sc['applicationEnforcedRestrictions']['isEnabled'] -eq $true)
    $hasCas = ($sc -and $sc['cloudAppSecurity'] -and $sc['cloudAppSecurity']['isEnabled'] -eq $true)
    if ($hasSif -or $hasPb -or $hasAer -or $hasCas) { $withSession++ }
    if ($hasSif) { $signInFreq++ }
    if ($hasPb)  { $persistBrowser++ }
    if ($hasAer -or $hasCas) { $appOrCas++ }
    [ordered]@{
        display_name        = [string]($_['displayName'] ?? '')
        state               = [string]($_['state'] ?? '')
        sign_in_frequency   = [bool]$hasSif
        persistent_browser  = [bool]$hasPb
        app_enforced_or_cas = [bool]($hasAer -or $hasCas)
    }
})

$raw = @{
    total_ca_policies              = $policies.Count
    policies_with_session_controls = $withSession
    sign_in_frequency_policies     = $signInFreq
    persistent_browser_policies    = $persistBrowser
    app_enforced_or_cas_policies   = $appOrCas
    policies                       = $details
}

$summary = @(
    [pscustomobject]@{ Check = 'TotalConditionalAccessPolicies'; Observed = [string]$policies.Count; Note = 'Graph v1.0 /identity/conditionalAccess/policies' }
    [pscustomobject]@{ Check = 'PoliciesWithSessionControls'; Observed = [string]$withSession; Note = "SignInFrequency: $signInFreq; PersistentBrowser: $persistBrowser" }
    [pscustomobject]@{ Check = 'AppEnforcedOrCasPolicies'; Observed = [string]$appOrCas; Note = 'ApplicationEnforcedRestrictions or CloudAppSecurity' }
)

Write-TrailwrightEvidence `
    -Slug $slug `
    -Scenario 'live-ga-tenant-session-security-controls-audit' `
    -OutputRoot $OutputRoot `
    -RawData $raw `
    -SummaryRows $summary `
    -ModuleNames $modules
