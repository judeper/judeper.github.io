#Requires -Version 7.0
<#
.SYNOPSIS
  Wave 3.1 Solution: m365-copilot-dlp-sensitivity-audit (Read-Only)
  Audits Microsoft Purview sensitivity labels, published label policies, and DLP policies
  relevant to Microsoft 365 Copilot and Copilot Cowork.
.DESCRIPTION
  Read-only governance script using ExchangeOnlineManagement (Connect-IPPSSession).
  Notes explicitly that Purview DLP Copilot location cannot scan files uploaded directly
  into prompts (per 2026-12-13 evidence baseline). Makes zero tenant modifications and makes
  no compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'm365-copilot-dlp-sensitivity-audit'
$modules = @('ExchangeOnlineManagement')

if ($DryRun) {
    $raw = @{
        sensitivity_label_count = 4
        label_policy_count      = 1
        dlp_policy_count        = 2
        dlp_enabled_count       = 1
        dlp_simulation_count    = 1
        labels                  = @(
            @{ display_name = 'Confidential'; disabled = $false; priority = 2; has_encryption = $true }
        )
        dlp_policies            = @(
            @{ name = 'FSI-Copilot-DLP-Sim'; mode = 'TestWithNotifications'; enabled = $true; copilot_location_configured = $true }
        )
        known_platform_boundary = 'Purview DLP Copilot location cannot scan files uploaded directly into prompts; external-email grounding block is unsupported for Cowork.'
    }
    $summary = @(
        [pscustomobject]@{ Check = 'SensitivityLabels'; Observed = '4'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'PublishedLabelPolicies'; Observed = '1'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'PurviewDlpPolicies'; Observed = '2'; Note = 'Enabled: 1; Simulation/Test: 1 (dry-run)' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$labels = @(Get-Label -ErrorAction Stop | ForEach-Object {
    $hasEnc = $false
    if ($_.PSObject.Properties['EncryptionEnabled'] -and $_.EncryptionEnabled -eq $true) {
        $hasEnc = $true
    } elseif ($_.PSObject.Properties['Settings'] -and $_.Settings) {
        $hasEnc = [bool](@($_.Settings) -match 'encryptionenabled,\s*true')
    }
    [ordered]@{
        display_name   = if ($_.PSObject.Properties['DisplayName']) { $_.DisplayName } else { $_.Name }
        name           = $_.Name
        disabled       = if ($_.PSObject.Properties['Disabled']) { [bool]$_.Disabled } else { $false }
        priority       = if ($_.PSObject.Properties['Priority']) { $_.Priority } else { $null }
        content_type   = if ($_.PSObject.Properties['ContentType']) { [string]$_.ContentType } else { '' }
        has_encryption = $hasEnc
    }
})

$labelPolicies = @(Get-LabelPolicy -ErrorAction Stop | ForEach-Object {
    [ordered]@{
        name        = $_.Name
        enabled     = if ($_.PSObject.Properties['Enabled']) { [bool]$_.Enabled } else { $true }
        label_count = if ($_.PSObject.Properties['Labels']) { @($_.Labels).Count } else { 0 }
    }
})

$dlpPolicies = @(Get-DlpCompliancePolicy -ErrorAction Stop | ForEach-Object {
    $copilotLoc = $false
    if ($_.PSObject.Properties['CopilotLocation'] -and $_.CopilotLocation) {
        $copilotLoc = $true
    }
    [ordered]@{
        name                        = $_.Name
        mode                        = if ($_.PSObject.Properties['Mode']) { [string]$_.Mode } else { '' }
        enabled                     = if ($_.PSObject.Properties['Enabled']) { [bool]$_.Enabled } else { $false }
        workload                    = if ($_.PSObject.Properties['Workload']) { [string]$_.Workload } else { '' }
        copilot_location_configured = $copilotLoc
    }
})

$dlpEnabled = @($dlpPolicies | Where-Object { $_.mode -eq 'Enable' }).Count
$dlpSim = @($dlpPolicies | Where-Object { $_.mode -match 'Test|Audit' }).Count
$dlpCopilot = @($dlpPolicies | Where-Object { $_.copilot_location_configured -eq $true }).Count

$raw = @{
    sensitivity_label_count = $labels.Count
    label_policy_count      = $labelPolicies.Count
    dlp_policy_count        = $dlpPolicies.Count
    dlp_enabled_count       = $dlpEnabled
    dlp_simulation_count    = $dlpSim
    dlp_copilot_loc_count   = $dlpCopilot
    labels                  = $labels
    label_policies          = $labelPolicies
    dlp_policies            = $dlpPolicies
    known_platform_boundary = 'Purview DLP Copilot location cannot scan files uploaded directly into prompts; external-email grounding block is unsupported for Cowork.'
}

$summary = @(
    [pscustomobject]@{ Check = 'SensitivityLabels'; Observed = [string]$labels.Count; Note = 'IPPSSession Get-Label' }
    [pscustomobject]@{ Check = 'PublishedLabelPolicies'; Observed = [string]$labelPolicies.Count; Note = 'IPPSSession Get-LabelPolicy' }
    [pscustomobject]@{ Check = 'PurviewDlpPolicies'; Observed = [string]$dlpPolicies.Count; Note = "Enable: $dlpEnabled; Simulation/Test: $dlpSim; CopilotLocation: $dlpCopilot" }
)

Write-TrailwrightEvidence `
    -Slug $slug `
    -Scenario 'live-ga-tenant-purview-labels-and-dlp-posture' `
    -OutputRoot $OutputRoot `
    -RawData $raw `
    -SummaryRows $summary `
    -ModuleNames $modules
