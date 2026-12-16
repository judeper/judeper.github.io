#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only agent observability foundation & audit/telemetry readiness checker (Wave 3.6).
.DESCRIPTION
  Verifies Exchange Online unified audit log ingestion, Purview custom audit retention policy count
  (if IPPS connected), and Graph service health/message center accessibility to validate baseline
  telemetry observability. Makes NO tenant writes and makes NO compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'agent-observability-foundation'
$modules = @('Microsoft.Graph.Authentication', 'ExchangeOnlineManagement')

if ($DryRun) {
    $raw = @{ unified_audit_enabled = 'True'; custom_audit_retention_policies = 1; service_announcements_accessible = $true }
    $summary = @(
        [pscustomobject]@{ Check = 'UnifiedAuditAndRetention'; Observed = 'True (1 custom policy)'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'GraphServiceAnnouncements'; Observed = 'True'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$auditEnabled = 'exo-not-connected'
$retCount = 0
try {
    if (Get-Command Get-AdminAuditLogConfig -ErrorAction SilentlyContinue) {
        $auditEnabled = [string](Get-AdminAuditLogConfig -ErrorAction Stop).UnifiedAuditLogIngestionEnabled
    }
    if (Get-Command Get-UnifiedAuditLogRetentionPolicy -ErrorAction SilentlyContinue) {
        $retCount = @(Get-UnifiedAuditLogRetentionPolicy -ErrorAction Stop).Count
    }
} catch { $auditEnabled = "unavailable: $($_.Exception.Message)" }

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }
$msgAccessible = $false
try {
    $null = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/admin/serviceAnnouncement/messages?$top=1&$select=id' -ErrorAction Stop
    $msgAccessible = $true
} catch { $msgAccessible = $false }

$raw = @{ unified_audit_enabled = $auditEnabled; custom_audit_retention_policies = $retCount; service_announcements_accessible = $msgAccessible }
$summary = @(
    [pscustomobject]@{ Check = 'UnifiedAuditAndRetention'; Observed = "$auditEnabled ($retCount custom policies)"; Note = 'EXO Get-AdminAuditLogConfig + Purview Get-UnifiedAuditLogRetentionPolicy' }
    [pscustomobject]@{ Check = 'GraphServiceAnnouncements'; Observed = [string]$msgAccessible; Note = 'Graph v1.0 /admin/serviceAnnouncement/messages' }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-agent-observability-foundation-audit' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
