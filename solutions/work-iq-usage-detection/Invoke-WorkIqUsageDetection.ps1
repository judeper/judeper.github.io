#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only Microsoft 365 Work IQ / Copilot interaction & audit telemetry detector (Wave 3.4).
.DESCRIPTION
  Checks Exchange Online unified audit log ingestion status and 24-hour CopilotInteraction record
  counts (zero prompt/response content stored) alongside Graph subscribed Copilot SKUs to verify
  Work IQ / Copilot usage detection readiness. Makes NO tenant writes and NO compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'work-iq-usage-detection'
$modules = @('Microsoft.Graph.Authentication', 'ExchangeOnlineManagement')

if ($DryRun) {
    $raw = @{ unified_audit_enabled = $true; copilot_interactions_24h = 0; copilot_skus = 2 }
    $summary = @(
        [pscustomobject]@{ Check = 'UnifiedAuditLogIngestion'; Observed = 'True'; Note = '24h CopilotInteraction count: 0 (dry-run)' }
        [pscustomobject]@{ Check = 'CopilotSkusObserved'; Observed = '2'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }
$skuResp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/subscribedSkus' -ErrorAction Stop
$copilotSkus = @($skuResp.value | Where-Object { [string]$_['skuPartNumber'] -match '(?i)COPILOT' }).Count

$auditEnabled = 'exo-not-connected'
$copilotEvents = 0
try {
    if (Get-Command Get-AdminAuditLogConfig -ErrorAction SilentlyContinue) {
        $cfg = Get-AdminAuditLogConfig -ErrorAction Stop
        $auditEnabled = [string]$cfg.UnifiedAuditLogIngestionEnabled
    }
    if (Get-Command Search-UnifiedAuditLog -ErrorAction SilentlyContinue) {
        $end = (Get-Date).ToUniversalTime()
        $start = $end.AddHours(-24)
        $events = @(Search-UnifiedAuditLog -StartDate $start -EndDate $end -RecordType CopilotInteraction -ResultSize 10 -ErrorAction Stop)
        $copilotEvents = $events.Count
    }
} catch {
    $auditEnabled = "unavailable: $($_.Exception.Message)"
}

$raw = @{ unified_audit_enabled = $auditEnabled; copilot_interactions_24h = $copilotEvents; copilot_skus = $copilotSkus }
$summary = @(
    [pscustomobject]@{ Check = 'UnifiedAuditLogIngestion'; Observed = $auditEnabled; Note = "24h CopilotInteraction count: $copilotEvents (zero prompt text)" }
    [pscustomobject]@{ Check = 'CopilotSkusObserved'; Observed = [string]$copilotSkus; Note = 'Graph v1.0 /subscribedSkus' }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-work-iq-usage-detection-audit' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
