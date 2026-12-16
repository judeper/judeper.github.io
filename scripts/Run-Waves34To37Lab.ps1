#Requires -Version 7.0
<#
.SYNOPSIS
  Owner-run interactive synthetic GA lab harness for Project Trailwright Waves 3.4, 3.5, 3.6, and 3.7
  (all 28 remaining FSI-AgentGov-Solutions).
.DESCRIPTION
  Reuses your already-open Microsoft Graph (expanded scopes), Az/BAP, Exchange Online, and Purview
  IPPS sessions with ZERO re-authentication when run in the same PowerShell 7 window after
  Run-Wave33Lab.ps1 -KeepSessions. Enforces the hard Microsoft Corp tenant abort guard.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [string]$LabTenantId = '',
    [bool]$UseDeviceCode = $true,
    [string[]]$OnlySlugs = @(),
    [switch]$KeepSessions,
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$corpTenantId = '72f988bf-86f1-41af-91ab-2d7cd011db47'
function Assert-NotCorpIdentity {
    param([string]$TenantId, [string]$Account, [string]$Channel)
    if ($TenantId -eq $corpTenantId -or ($Account -and $Account -match '(?i)@microsoft\.com$')) {
        throw "SAFETY ABORT [$Channel]: Connected to Microsoft Corp ($Account / $TenantId). Re-run using your synthetic GA lab admin account."
    }
}

$solutionsRoot = Join-Path $PSScriptRoot '..\solutions'
$scripts = @(
    # Wave 3.4 (8)
    @{ Wave = '3.4'; Slug = 'action-confirmation-auditor';       Path = Join-Path $solutionsRoot 'action-confirmation-auditor\Invoke-ActionConfirmationAudit.ps1' }
    @{ Wave = '3.4'; Slug = 'agent-knowledge-source-scanner';    Path = Join-Path $solutionsRoot 'agent-knowledge-source-scanner\Invoke-AgentKnowledgeSourceScan.ps1' }
    @{ Wave = '3.4'; Slug = 'content-moderation-monitor';        Path = Join-Path $solutionsRoot 'content-moderation-monitor\Invoke-ContentModerationMonitor.ps1' }
    @{ Wave = '3.4'; Slug = 'file-upload-security';              Path = Join-Path $solutionsRoot 'file-upload-security\Invoke-FileUploadSecurityAudit.ps1' }
    @{ Wave = '3.4'; Slug = 'generative-ai-config-auditor';      Path = Join-Path $solutionsRoot 'generative-ai-config-auditor\Invoke-GenerativeAiConfigAudit.ps1' }
    @{ Wave = '3.4'; Slug = 'hitl-workflow-governance';          Path = Join-Path $solutionsRoot 'hitl-workflow-governance\Invoke-HitlWorkflowGovernanceAudit.ps1' }
    @{ Wave = '3.4'; Slug = 'rag-source-validator';              Path = Join-Path $solutionsRoot 'rag-source-validator\Invoke-RagSourceValidator.ps1' }
    @{ Wave = '3.4'; Slug = 'work-iq-usage-detection';           Path = Join-Path $solutionsRoot 'work-iq-usage-detection\Invoke-WorkIqUsageDetection.ps1' }
    # Wave 3.5 (7)
    @{ Wave = '3.5'; Slug = 'agent-cost-reporting';              Path = Join-Path $solutionsRoot 'agent-cost-reporting\Invoke-AgentCostReporting.ps1' }
    @{ Wave = '3.5'; Slug = 'copilot-billing-governance';        Path = Join-Path $solutionsRoot 'copilot-billing-governance\Invoke-CopilotBillingGovernance.ps1' }
    @{ Wave = '3.5'; Slug = 'copilot-studio-analytics';          Path = Join-Path $solutionsRoot 'copilot-studio-analytics\Invoke-CopilotStudioAnalytics.ps1' }
    @{ Wave = '3.5'; Slug = 'compliance-dashboard';              Path = Join-Path $solutionsRoot 'compliance-dashboard\Invoke-ComplianceDashboardRollup.ps1' }
    @{ Wave = '3.5'; Slug = 'deny-event-correlation-report';     Path = Join-Path $solutionsRoot 'deny-event-correlation-report\Invoke-DenyEventCorrelationReport.ps1' }
    @{ Wave = '3.5'; Slug = 'scope-drift-monitor';               Path = Join-Path $solutionsRoot 'scope-drift-monitor\Invoke-ScopeDriftMonitor.ps1' }
    @{ Wave = '3.5'; Slug = 'segregation-detector';              Path = Join-Path $solutionsRoot 'segregation-detector\Invoke-SegregationDetector.ps1' }
    # Wave 3.6 (7)
    @{ Wave = '3.6'; Slug = 'agent-eligibility-gateway';         Path = Join-Path $solutionsRoot 'agent-eligibility-gateway\Invoke-AgentEligibilityGatewayAudit.ps1' }
    @{ Wave = '3.6'; Slug = 'agent-intake';                      Path = Join-Path $solutionsRoot 'agent-intake\Invoke-AgentIntakeAudit.ps1' }
    @{ Wave = '3.6'; Slug = 'agent-observability-foundation';    Path = Join-Path $solutionsRoot 'agent-observability-foundation\Invoke-AgentObservabilityFoundationAudit.ps1' }
    @{ Wave = '3.6'; Slug = 'agent-registry-automation';         Path = Join-Path $solutionsRoot 'agent-registry-automation\Invoke-AgentRegistrySnapshot.ps1' }
    @{ Wave = '3.6'; Slug = 'cross-solution-integration';        Path = Join-Path $solutionsRoot 'cross-solution-integration\Invoke-CrossSolutionIntegrationCheck.ps1' }
    @{ Wave = '3.6'; Slug = 'model-risk-management-automation';  Path = Join-Path $solutionsRoot 'model-risk-management-automation\Invoke-MrmInventoryCollector.ps1' }
    @{ Wave = '3.6'; Slug = 'pipeline-governance-cleanup';       Path = Join-Path $solutionsRoot 'pipeline-governance-cleanup\Invoke-PipelineGovernanceCleanupAudit.ps1' }
    # Wave 3.7 (6)
    @{ Wave = '3.7'; Slug = 'coi-testing';                       Path = Join-Path $solutionsRoot 'coi-testing\Invoke-CoiTestingReadiness.ps1' }
    @{ Wave = '3.7'; Slug = 'dr-testing-framework';              Path = Join-Path $solutionsRoot 'dr-testing-framework\Invoke-DrTestingReadiness.ps1' }
    @{ Wave = '3.7'; Slug = 'early-release-validation';          Path = Join-Path $solutionsRoot 'early-release-validation\Invoke-EarlyReleaseValidation.ps1' }
    @{ Wave = '3.7'; Slug = 'eval-gate';                         Path = Join-Path $solutionsRoot 'eval-gate\Invoke-EvalGateCheck.ps1' }
    @{ Wave = '3.7'; Slug = 'hallucination-tracker';             Path = Join-Path $solutionsRoot 'hallucination-tracker\Invoke-HallucinationTrackerAudit.ps1' }
    @{ Wave = '3.7'; Slug = 'mime-type-restrictions';            Path = Join-Path $solutionsRoot 'mime-type-restrictions\Invoke-MimeTypeRestrictionsAudit.ps1' }
)

New-Item -ItemType Directory -Force -Path $OutputRoot | Out-Null

if (-not $DryRun) {
    Write-Host "=== 1/3 Microsoft Graph (Reusing existing process-scoped session) ===" -ForegroundColor Cyan
    $mgCtx = Get-MgContext -ErrorAction SilentlyContinue
    if ($mgCtx -and $mgCtx.Account) {
        Assert-NotCorpIdentity -TenantId $mgCtx.TenantId -Account $mgCtx.Account -Channel 'Microsoft Graph'
        Write-Host "  Reusing existing Graph session: $($mgCtx.Account) [Tenant: $($mgCtx.TenantId)]" -ForegroundColor Green
    } else {
        $graphParams = @{
            Scopes = @('Policy.Read.All','Organization.Read.All','Directory.Read.All','Application.Read.All','User.Read.All','SharePointTenantSettings.Read.All','ServiceMessage.Read.All','DeviceManagementConfiguration.Read.All','DeviceManagementApps.Read.All','AccessReview.Read.All')
            ContextScope = 'Process'
            NoWelcome = $true
        }
        if ($UseDeviceCode) { $graphParams['UseDeviceCode'] = $true }
        if ($LabTenantId)   { $graphParams['TenantId'] = $LabTenantId }
        Connect-MgGraph @graphParams
        $mgCtx = Get-MgContext
        Assert-NotCorpIdentity -TenantId $mgCtx.TenantId -Account $mgCtx.Account -Channel 'Microsoft Graph'
        Write-Host "  Graph connected: $($mgCtx.Account) [Tenant: $($mgCtx.TenantId)]" -ForegroundColor Green
    }

    Write-Host "`n=== 2/3 Power Platform BAP API via Az.Accounts (Reusing existing session) ===" -ForegroundColor Cyan
    $azCtx = Get-AzContext -ErrorAction SilentlyContinue
    if ($azCtx -and $azCtx.Account -and $azCtx.Tenant) {
        Assert-NotCorpIdentity -TenantId $azCtx.Tenant.Id -Account $azCtx.Account.Id -Channel 'Az/PowerPlatform'
        Write-Host "  Reusing existing Az/BAP session: $($azCtx.Account.Id) [Tenant: $($azCtx.Tenant.Id)]" -ForegroundColor Green
    } else {
        $azParams = @{ Scope = 'Process'; SkipContextPopulation = $true; WarningAction = 'SilentlyContinue' }
        if ($UseDeviceCode) { $azParams['UseDeviceAuthentication'] = $true }
        if ($mgCtx.TenantId) { $azParams['Tenant'] = $mgCtx.TenantId }
        Connect-AzAccount @azParams | Out-Null
        $azCtx = Get-AzContext
        Assert-NotCorpIdentity -TenantId $azCtx.Tenant.Id -Account $azCtx.Account.Id -Channel 'Az/PowerPlatform'
        Write-Host "  Az/BAP connected: $($azCtx.Account.Id) [Tenant: $($azCtx.Tenant.Id)]" -ForegroundColor Green
    }

    Write-Host "`n=== 3/3 Exchange Online & Purview IPPS (Reusing existing sessions if open) ===" -ForegroundColor Cyan
    $hasExo = [bool](Get-Command Get-AdminAuditLogConfig -ErrorAction SilentlyContinue)
    $hasIpps = [bool](Get-Command Get-DlpCompliancePolicy -ErrorAction SilentlyContinue)
    Write-Host "  EXO active: $hasExo | Purview IPPS active: $hasIpps" -ForegroundColor Green
}

$results = [System.Collections.Generic.List[object]]::new()
$runList = if ($OnlySlugs.Count -gt 0) { @($scripts | Where-Object { $OnlySlugs -contains $_.Slug }) } else { $scripts }
foreach ($s in $runList) {
    Write-Host "`n--- [Wave $($s.Wave)] Running $($s.Slug) (DryRun=$([bool]$DryRun)) ---" -ForegroundColor Yellow
    try {
        $invokeParams = @{ OutputRoot = $OutputRoot }
        if ($DryRun) { $invokeParams['DryRun'] = $true }
        $res = & $s.Path @invokeParams
        $results.Add([pscustomobject]@{
            wave       = $s.Wave
            slug       = $s.Slug
            status     = 'PASS'
            badge_text = $res.BadgeText
            manifest   = $res.ManifestJson
        })
        Write-Host "  [PASS] $($s.Slug)" -ForegroundColor Green
    } catch {
        $results.Add([pscustomobject]@{
            wave   = $s.Wave
            slug   = $s.Slug
            status = 'FAIL'
            error  = $_.Exception.Message
        })
        Write-Host "  [FAIL] $($s.Slug): $($_.Exception.Message)" -ForegroundColor Red
    }
}

$summaryPath = Join-Path $OutputRoot 'waves-3-4-to-3-7-run-summary.json'
$summaryObj = [ordered]@{
    waves        = @('3.4','3.5','3.6','3.7')
    executed_utc = (Get-Date).ToUniversalTime().ToString('o')
    dry_run      = [bool]$DryRun
    results      = $results
}
[System.IO.File]::WriteAllText($summaryPath, ($summaryObj | ConvertTo-Json -Depth 6), [System.Text.UTF8Encoding]::new($false))
Write-Host "`nMaster summary written to: $summaryPath" -ForegroundColor Cyan
$results | Format-Table wave, slug, status -AutoSize
