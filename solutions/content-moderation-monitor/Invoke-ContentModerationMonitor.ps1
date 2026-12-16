#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only content moderation & Purview DLP/sensitivity guardrail monitor (Wave 3.4).
.DESCRIPTION
  Verifies Microsoft Purview DLP policies and sensitivity labels (if IPPSSession is active) alongside
  Power Platform connector DLP policies via BAP Admin REST API to inventory active content-moderation
  and data-loss prevention layers. Makes NO tenant writes and makes NO compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'content-moderation-monitor'
$modules = @('Az.Accounts', 'ExchangeOnlineManagement')

if ($DryRun) {
    $raw = @{ purview_dlp_policies = 2; sensitivity_labels = 5; power_platform_dlp_policies = 1 }
    $summary = @(
        [pscustomobject]@{ Check = 'PurviewDlpPolicies'; Observed = '2'; Note = 'Sensitivity labels: 5 (dry-run)' }
        [pscustomobject]@{ Check = 'PowerPlatformDlpPolicies'; Observed = '1'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$bap = Get-TrailwrightPowerPlatformBapData -IncludeDlpPolicies
$ppDlps = @($bap.dlp_policies).Count

$purviewDlpCount = 0
$labelCount = 0
$purviewStatus = 'observed'
try {
    if (Get-Command Get-DlpCompliancePolicy -ErrorAction SilentlyContinue) {
        $purviewDlpCount = @(Get-DlpCompliancePolicy -ErrorAction Stop).Count
    } else {
        $purviewStatus = 'ipps-session-not-connected'
    }
    if (Get-Command Get-Label -ErrorAction SilentlyContinue) {
        $labelCount = @(Get-Label -ErrorAction Stop).Count
    }
} catch {
    $purviewStatus = "unavailable: $($_.Exception.Message)"
}

$raw = @{ purview_dlp_policies = $purviewDlpCount; sensitivity_labels = $labelCount; purview_status = $purviewStatus; power_platform_dlp_policies = $ppDlps }
$summary = @(
    [pscustomobject]@{ Check = 'PurviewDlpPolicies'; Observed = [string]$purviewDlpCount; Note = "Sensitivity labels: $labelCount ($purviewStatus)" }
    [pscustomobject]@{ Check = 'PowerPlatformDlpPolicies'; Observed = [string]$ppDlps; Note = 'Power Platform BAP Admin REST API (apiPolicies)' }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-content-moderation-and-dlp-monitor' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
