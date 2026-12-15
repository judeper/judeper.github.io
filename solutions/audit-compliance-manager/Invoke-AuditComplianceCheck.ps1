#Requires -Version 7.0
<#
.SYNOPSIS
  Wave 3.1 Solution: audit-compliance-manager (Read-Only)
  Validates Unified Audit Log ingestion, mailbox audit defaults, Purview audit log retention
  policies, and Power Platform Managed Environment audit posture.
.DESCRIPTION
  Read-only governance script. Makes zero tenant modifications and makes no compliance
  determination. Writes raw, sanitized, CSV, and SHA-256 manifest outputs.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$SkipPowerPlatform,
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'audit-compliance-manager'
$modules = @('ExchangeOnlineManagement', 'Microsoft.PowerApps.Administration.PowerShell')

if ($DryRun) {
    $raw = @{
        unified_audit_log_ingestion_enabled = $true
        audit_disabled_on_org               = $false
        purview_audit_retention_policies    = @(
            @{ name = 'Sample-10Yr-Copilot-Audit'; record_types = @('CopilotInteraction'); retention_duration = 'TenYears'; priority = 1 }
        )
        power_platform_environments         = @(
            @{ display_name = 'Default-Synthetic'; environment_type = 'Default'; is_managed = $true; location = 'unitedstates' }
        )
    }
    $summary = @(
        [pscustomobject]@{ Check = 'UnifiedAuditLogIngestionEnabled'; Observed = 'True'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'AuditDisabled'; Observed = 'False'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'CustomAuditRetentionPolicyCount'; Observed = '1'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'PowerPlatformManagedEnvironments'; Observed = '1/1'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$auditCfg = Get-AdminAuditLogConfig -ErrorAction Stop
$orgCfg = Get-OrganizationConfig -ErrorAction Stop

$retPolicies = @()
try {
    $retPolicies = @(Get-UnifiedAuditLogRetentionPolicy -ErrorAction Stop | ForEach-Object {
        [ordered]@{
            name               = $_.Name
            record_types       = @($_.RecordTypes)
            retention_duration = [string]$_.RetentionDuration
            priority           = $_.Priority
        }
    })
} catch {
    $retPolicies = @(@{ error = $_.Exception.Message })
}

$ppEnvs = @()
if (-not $SkipPowerPlatform) {
    try {
        $bap = Get-TrailwrightPowerPlatformBapData -IncludeEnvironments
        $ppEnvs = @($bap.environments)
    } catch {
        $ppEnvs = @(@{ error = $_.Exception.Message })
    }
}

$managedCount = @($ppEnvs | Where-Object { $_.is_managed -eq $true }).Count
$tenYearCount = @($retPolicies | Where-Object { $_.retention_duration -eq 'TenYears' }).Count

$raw = @{
    unified_audit_log_ingestion_enabled = [bool]$auditCfg.UnifiedAuditLogIngestionEnabled
    admin_audit_log_enabled             = [bool]$auditCfg.AdminAuditLogEnabled
    audit_disabled_on_org               = [bool]$orgCfg.AuditDisabled
    purview_audit_retention_policies    = $retPolicies
    power_platform_environments         = $ppEnvs
}

$summary = @(
    [pscustomobject]@{ Check = 'UnifiedAuditLogIngestionEnabled'; Observed = [string]$raw.unified_audit_log_ingestion_enabled; Note = 'Exchange Online Get-AdminAuditLogConfig' }
    [pscustomobject]@{ Check = 'OrgAuditDisabled'; Observed = [string]$raw.audit_disabled_on_org; Note = 'Exchange Online Get-OrganizationConfig (False = mailbox auditing active by default)' }
    [pscustomobject]@{ Check = 'CustomAuditRetentionPolicies'; Observed = [string]$retPolicies.Count; Note = "TenYears policies observed: $tenYearCount" }
    [pscustomobject]@{ Check = 'PowerPlatformManagedEnvironments'; Observed = "$managedCount/$($ppEnvs.Count)"; Note = 'Power Platform Get-AdminPowerAppEnvironment' }
)

Write-TrailwrightEvidence `
    -Slug $slug `
    -Scenario 'live-ga-tenant-audit-and-pp-read-only-check' `
    -OutputRoot $OutputRoot `
    -RawData $raw `
    -SummaryRows $summary `
    -ModuleNames $modules
