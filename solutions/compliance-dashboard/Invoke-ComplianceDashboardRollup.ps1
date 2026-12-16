#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only unified FSI AI governance posture & compliance dashboard aggregator (Wave 3.5).
.DESCRIPTION
  Produces a single read-only cross-plane posture rollup across Microsoft Entra Conditional Access,
  Power Platform Managed Environments & DLP policies, and Exchange Online unified audit ingestion.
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

$slug = 'compliance-dashboard'
$modules = @('Az.Accounts', 'Microsoft.Graph.Authentication', 'ExchangeOnlineManagement')

if ($DryRun) {
    $raw = @{ enabled_ca_policies = 4; managed_envs = 3; total_envs = 5; dlp_policies = 1; unified_audit = 'True' }
    $summary = @(
        [pscustomobject]@{ Check = 'EntraConditionalAccessEnabled'; Observed = '4'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'PowerPlatformManagedAndDlp'; Observed = '3/5 managed; 1 DLP'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'UnifiedAuditIngestion'; Observed = 'True'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }
$caPolicies = @((Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/identity/conditionalAccess/policies' -ErrorAction Stop).value)
$caEnabled = @($caPolicies | Where-Object { $_['state'] -eq 'enabled' }).Count

$bap = Get-TrailwrightPowerPlatformBapData -IncludeEnvironments -IncludeDlpPolicies
$envs = @($bap.environments)
$managed = @($envs | Where-Object { $_['is_managed'] -eq $true }).Count
$dlps = @($bap.dlp_policies).Count

$auditState = 'exo-not-connected'
try {
    if (Get-Command Get-AdminAuditLogConfig -ErrorAction SilentlyContinue) {
        $auditState = [string](Get-AdminAuditLogConfig -ErrorAction Stop).UnifiedAuditLogIngestionEnabled
    }
} catch { $auditState = "unavailable: $($_.Exception.Message)" }

$raw = @{ enabled_ca_policies = $caEnabled; total_ca_policies = $caPolicies.Count; managed_envs = $managed; total_envs = $envs.Count; dlp_policies = $dlps; unified_audit = $auditState }
$summary = @(
    [pscustomobject]@{ Check = 'EntraConditionalAccessEnabled'; Observed = "$caEnabled/$($caPolicies.Count)"; Note = 'Graph v1.0 /identity/conditionalAccess/policies' }
    [pscustomobject]@{ Check = 'PowerPlatformManagedAndDlp'; Observed = "$managed/$($envs.Count) managed; $dlps DLP"; Note = 'Power Platform BAP Admin REST API' }
    [pscustomobject]@{ Check = 'UnifiedAuditIngestion'; Observed = $auditState; Note = 'Exchange Online Get-AdminAuditLogConfig' }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-compliance-dashboard-rollup' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
