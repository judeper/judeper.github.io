#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only hallucination & AI feedback/audit telemetry readiness tracker (Wave 3.7).
.DESCRIPTION
  Checks Exchange Online unified audit ingestion, Purview custom audit retention policies, and
  SharePoint grounding sharing posture to verify baseline auditability prerequisites for tracking
  hallucination incidents and user feedback loops (never reads prompt/response text). Makes NO
  tenant writes and makes NO compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'hallucination-tracker'
$modules = @('Microsoft.Graph.Authentication', 'ExchangeOnlineManagement')

if ($DryRun) {
    $raw = @{ unified_audit_enabled = 'True'; custom_audit_retention_policies = 1; sharepoint_sharing = 'existingExternalUserSharingOnly' }
    $summary = @(
        [pscustomobject]@{ Check = 'AuditTrailReadiness'; Observed = 'True (1 custom retention)'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'GroundingScopePosture'; Observed = 'existingExternalUserSharingOnly'; Note = 'Synthetic dry-run fixture' }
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
$sp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/admin/sharepoint/settings' -ErrorAction Stop
$cap = [string]($sp['sharingCapability'] ?? 'unavailable')

$raw = @{ unified_audit_enabled = $auditEnabled; custom_audit_retention_policies = $retCount; sharepoint_sharing = $cap }
$summary = @(
    [pscustomobject]@{ Check = 'AuditTrailReadiness'; Observed = "$auditEnabled ($retCount custom retention)"; Note = 'EXO Get-AdminAuditLogConfig + Purview retention' }
    [pscustomobject]@{ Check = 'GroundingScopePosture'; Observed = $cap; Note = 'Graph v1.0 /admin/sharepoint/settings' }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-hallucination-tracker-readiness' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
