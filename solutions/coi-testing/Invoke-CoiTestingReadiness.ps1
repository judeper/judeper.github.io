#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only conflict-of-interest (COI) & information-barrier/DLP readiness tester (Wave 3.7).
.DESCRIPTION
  Audits Microsoft Purview DLP policies (if IPPS connected) and Power Platform security-group
  environment isolation (BAP REST API) to verify technical segmentation prerequisites supporting
  US FSI conflict-of-interest / information-barrier testing. Makes NO tenant writes and NO
  compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'coi-testing'
$modules = @('Az.Accounts', 'ExchangeOnlineManagement')

if ($DryRun) {
    $raw = @{ secgroup_isolated_envs = 1; total_envs = 5; purview_dlp_policies = 2 }
    $summary = @(
        [pscustomobject]@{ Check = 'SecurityGroupIsolatedEnvs'; Observed = '1/5'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'PurviewDlpPolicies'; Observed = '2'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$bap = Get-TrailwrightPowerPlatformBapData -IncludeEnvironments
$envs = @($bap.environments)
$isolated = @($envs | Where-Object { $_['has_security_group'] -eq $true }).Count

$dlpCount = 0
$dlpStatus = 'observed'
try {
    if (Get-Command Get-DlpCompliancePolicy -ErrorAction SilentlyContinue) {
        $dlpCount = @(Get-DlpCompliancePolicy -ErrorAction Stop).Count
    } else { $dlpStatus = 'ipps-session-not-connected' }
} catch { $dlpStatus = "unavailable: $($_.Exception.Message)" }

$raw = @{ secgroup_isolated_envs = $isolated; total_envs = $envs.Count; purview_dlp_policies = $dlpCount; purview_status = $dlpStatus }
$summary = @(
    [pscustomobject]@{ Check = 'SecurityGroupIsolatedEnvs'; Observed = "$isolated/$($envs.Count)"; Note = 'Power Platform BAP Admin REST API' }
    [pscustomobject]@{ Check = 'PurviewDlpPolicies'; Observed = [string]$dlpCount; Note = "Purview Get-DlpCompliancePolicy ($dlpStatus)" }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-coi-segmentation-readiness-check' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
