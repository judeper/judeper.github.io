#Requires -Version 7.0
<#
.SYNOPSIS
  Wave 3.1 Solution: m365-copilot-audit-retention-check (Read-Only)
  Verifies Unified Audit Log status, 24-hour CopilotInteraction audit record presence (count only,
  zero prompt/response content exported), Purview Audit Log Retention policies, and Microsoft 365
  retention compliance policies.
.DESCRIPTION
  Read-only governance script using ExchangeOnlineManagement (Exchange Online + IPPSSession).
  Makes zero tenant modifications and makes no compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [int]$LookbackHours = 24,
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'm365-copilot-audit-retention-check'
$modules = @('ExchangeOnlineManagement')

if ($DryRun) {
    $raw = @{
        unified_audit_log_ingestion_enabled = $true
        lookback_hours                      = $LookbackHours
        copilot_interaction_records_found   = 3
        audit_retention_policy_count        = 1
        m365_retention_policy_count         = 2
        audit_retention_policies            = @(
            @{ name = 'FSI-Copilot-10Yr'; retention_duration = 'TenYears'; record_types = @('CopilotInteraction') }
        )
        m365_retention_policies             = @(
            @{ name = 'FSI-Copilot-Interactions-Retention'; enabled = $true; mode = 'Enforce' }
        )
    }
    $summary = @(
        [pscustomobject]@{ Check = 'UnifiedAuditLogIngestionEnabled'; Observed = 'True'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'CopilotInteractionRecords24h'; Observed = '3'; Note = 'Count only; zero prompt content exported (dry-run)' }
        [pscustomobject]@{ Check = 'PurviewAuditRetentionPolicies'; Observed = '1'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'M365RetentionCompliancePolicies'; Observed = '2'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$auditCfg = Get-AdminAuditLogConfig -ErrorAction Stop

$endUtc = (Get-Date).ToUniversalTime()
$startUtc = $endUtc.AddHours(-$LookbackHours)
$copilotCount = 0
$copilotQueryNote = 'Search-UnifiedAuditLog RecordType=CopilotInteraction (count only)'
try {
    $hits = @(Search-UnifiedAuditLog -StartDate $startUtc -EndDate $endUtc -RecordType CopilotInteraction -ResultSize 100 -ErrorAction Stop)
    $copilotCount = $hits.Count
} catch {
    $copilotCount = -1
    $copilotQueryNote = $_.Exception.Message
}

$auditRetPolicies = @()
try {
    $auditRetPolicies = @(Get-UnifiedAuditLogRetentionPolicy -ErrorAction Stop | ForEach-Object {
        [ordered]@{
            name               = $_.Name
            retention_duration = [string]$_.RetentionDuration
            record_types       = @($_.RecordTypes)
            priority           = $_.Priority
        }
    })
} catch {
    $auditRetPolicies = @(@{ error = $_.Exception.Message })
}

$m365RetPolicies = @()
try {
    $m365RetPolicies = @(Get-RetentionCompliancePolicy -ErrorAction Stop | ForEach-Object {
        [ordered]@{
            name     = $_.Name
            enabled  = [bool]$_.Enabled
            mode     = [string]$_.Mode
            workload = [string]$_.Workload
        }
    })
} catch {
    $m365RetPolicies = @(@{ error = $_.Exception.Message })
}

$raw = @{
    unified_audit_log_ingestion_enabled = [bool]$auditCfg.UnifiedAuditLogIngestionEnabled
    lookback_hours                      = $LookbackHours
    copilot_interaction_records_found   = $copilotCount
    copilot_query_note                  = $copilotQueryNote
    audit_retention_policy_count        = $auditRetPolicies.Count
    m365_retention_policy_count         = $m365RetPolicies.Count
    audit_retention_policies            = $auditRetPolicies
    m365_retention_policies             = $m365RetPolicies
}

$summary = @(
    [pscustomobject]@{ Check = 'UnifiedAuditLogIngestionEnabled'; Observed = [string]$raw.unified_audit_log_ingestion_enabled; Note = 'Exchange Online Get-AdminAuditLogConfig' }
    [pscustomobject]@{ Check = "CopilotInteractionRecords${LookbackHours}h"; Observed = [string]$copilotCount; Note = $copilotQueryNote }
    [pscustomobject]@{ Check = 'PurviewAuditRetentionPolicies'; Observed = [string]$auditRetPolicies.Count; Note = 'IPPSSession Get-UnifiedAuditLogRetentionPolicy' }
    [pscustomobject]@{ Check = 'M365RetentionCompliancePolicies'; Observed = [string]$m365RetPolicies.Count; Note = 'IPPSSession Get-RetentionCompliancePolicy' }
)

Write-TrailwrightEvidence `
    -Slug $slug `
    -Scenario 'live-ga-tenant-copilot-audit-and-retention-verification' `
    -OutputRoot $OutputRoot `
    -RawData $raw `
    -SummaryRows $summary `
    -ModuleNames $modules
