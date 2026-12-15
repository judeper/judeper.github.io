#Requires -Version 7.0
<#
.SYNOPSIS
  Owner-run interactive synthetic GA lab harness for Project Trailwright Wave 3.3 (8 solutions)
  plus Wave 3.2 scope close (re-runs 2 Graph scripts with Intune + AccessReview + ServiceMessage scopes).
.DESCRIPTION
  Connects Microsoft Graph with expanded read-only scopes (process-scoped device code; pass
  -RefreshGraphScopes:$false to reuse an existing session that already has these scopes) and reuses
  your existing Az/BAP session if open. Enforces hard Microsoft Corp tenant abort guard.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [string]$LabTenantId = '',
    [bool]$UseDeviceCode = $true,
    [bool]$RefreshGraphScopes = $true,
    [bool]$ReuseExistingAz = $true,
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
    # Wave 3.2 scope close (re-run with Intune + AccessReview scopes)
    @{ Slug = 'm365-copilot-license-access-audit';        Path = Join-Path $solutionsRoot 'm365-copilot-license-access-audit\Invoke-CopilotLicenseAccessAudit.ps1' }
    @{ Slug = 'cowork-edge-browser-policy-check';         Path = Join-Path $solutionsRoot 'cowork-edge-browser-policy-check\Invoke-CoworkEdgeBrowserPolicyCheck.ps1' }
    # Wave 3.3 (8 Entra / Graph / BAP solutions)
    @{ Slug = 'message-center-monitor';                   Path = Join-Path $solutionsRoot 'message-center-monitor\Invoke-MessageCenterMonitor.ps1' }
    @{ Slug = 'cross-tenant-external-sharing-governance'; Path = Join-Path $solutionsRoot 'cross-tenant-external-sharing-governance\Invoke-CrossTenantExternalSharingAudit.ps1' }
    @{ Slug = 'session-security-configurator';            Path = Join-Path $solutionsRoot 'session-security-configurator\Invoke-SessionSecurityAudit.ps1' }
    @{ Slug = 'inactivity-timeout-enforcement';           Path = Join-Path $solutionsRoot 'inactivity-timeout-enforcement\Invoke-InactivityTimeoutAudit.ps1' }
    @{ Slug = 'credential-oversharing-detector';          Path = Join-Path $solutionsRoot 'credential-oversharing-detector\Invoke-CredentialOversharingAudit.ps1' }
    @{ Slug = 'agent-sharing-access-restriction-detector';Path = Join-Path $solutionsRoot 'agent-sharing-access-restriction-detector\Invoke-AgentSharingRestrictionAudit.ps1' }
    @{ Slug = 'agent-365-lifecycle-governance';           Path = Join-Path $solutionsRoot 'agent-365-lifecycle-governance\Invoke-Agent365LifecycleAudit.ps1' }
    @{ Slug = 'agent-communication-restriction-detector'; Path = Join-Path $solutionsRoot 'agent-communication-restriction-detector\Invoke-AgentCommunicationRestrictionAudit.ps1' }
)

New-Item -ItemType Directory -Force -Path $OutputRoot | Out-Null

$connectedGraph = $false
$connectedAz = $false

try {
    if (-not $DryRun) {
        Write-Host "=== 1/2 Microsoft Graph (Expanded Read-Only Scopes; ContextScope=Process) ===" -ForegroundColor Cyan
        $mgCtx = Get-MgContext -ErrorAction SilentlyContinue
        if ($mgCtx -and $mgCtx.Account -and -not $RefreshGraphScopes) {
            Assert-NotCorpIdentity -TenantId $mgCtx.TenantId -Account $mgCtx.Account -Channel 'Microsoft Graph'
            Write-Host "  Reusing existing Graph session: $($mgCtx.Account) [Tenant: $($mgCtx.TenantId)]" -ForegroundColor Green
        } else {
            if (-not $LabTenantId -and $mgCtx -and $mgCtx.TenantId) { $LabTenantId = $mgCtx.TenantId }
            $graphParams = @{
                Scopes       = @(
                    'Policy.Read.All',
                    'Organization.Read.All',
                    'Directory.Read.All',
                    'Application.Read.All',
                    'User.Read.All',
                    'SharePointTenantSettings.Read.All',
                    'ServiceMessage.Read.All',
                    'DeviceManagementConfiguration.Read.All',
                    'DeviceManagementApps.Read.All',
                    'AccessReview.Read.All'
                )
                ContextScope = 'Process'
                NoWelcome    = $true
            }
            if ($UseDeviceCode) { $graphParams['UseDeviceCode'] = $true }
            if ($LabTenantId)   { $graphParams['TenantId'] = $LabTenantId }
            Connect-MgGraph @graphParams
            $connectedGraph = $true
            $mgCtx = Get-MgContext
            Assert-NotCorpIdentity -TenantId $mgCtx.TenantId -Account $mgCtx.Account -Channel 'Microsoft Graph'
            Write-Host "  Graph connected (process-scoped): $($mgCtx.Account) [Tenant: $($mgCtx.TenantId)]" -ForegroundColor Green
        }
        if (-not $LabTenantId -and $mgCtx.TenantId) { $LabTenantId = $mgCtx.TenantId }

        Write-Host "`n=== 2/2 Power Platform BAP API via Az.Accounts (Process-Scoped) ===" -ForegroundColor Cyan
        $azCtx = if ($ReuseExistingAz) { Get-AzContext -ErrorAction SilentlyContinue } else { $null }
        if ($azCtx -and $azCtx.Account -and $azCtx.Tenant) {
            Assert-NotCorpIdentity -TenantId $azCtx.Tenant.Id -Account $azCtx.Account.Id -Channel 'Az/PowerPlatform'
            Write-Host "  Reusing existing Az/BAP session: $($azCtx.Account.Id) [Tenant: $($azCtx.Tenant.Id)]" -ForegroundColor Green
        } else {
            $azParams = @{
                Scope                 = 'Process'
                SkipContextPopulation = $true
                WarningAction         = 'SilentlyContinue'
            }
            if ($UseDeviceCode) { $azParams['UseDeviceAuthentication'] = $true }
            if ($LabTenantId)   { $azParams['Tenant'] = $LabTenantId }
            Connect-AzAccount @azParams | Out-Null
            $connectedAz = $true
            $azCtx = Get-AzContext
            if ($azCtx -and $azCtx.Tenant) {
                Assert-NotCorpIdentity -TenantId $azCtx.Tenant.Id -Account $azCtx.Account.Id -Channel 'Az/PowerPlatform'
                Write-Host "  Az/BAP connected (process-scoped): $($azCtx.Account.Id) [Tenant: $($azCtx.Tenant.Id)]" -ForegroundColor Green
            }
        }
    }

    $results = [System.Collections.Generic.List[object]]::new()
    foreach ($s in $scripts) {
        Write-Host "`n--- Running $($s.Slug) (DryRun=$([bool]$DryRun)) ---" -ForegroundColor Yellow
        try {
            $invokeParams = @{ OutputRoot = $OutputRoot }
            if ($DryRun) { $invokeParams['DryRun'] = $true }
            $res = & $s.Path @invokeParams
            $results.Add([pscustomobject]@{
                slug       = $s.Slug
                status     = 'PASS'
                badge_text = $res.BadgeText
                manifest   = $res.ManifestJson
            })
            Write-Host "  [PASS] $($s.Slug) -> $($res.ManifestJson)" -ForegroundColor Green
        } catch {
            $results.Add([pscustomobject]@{
                slug   = $s.Slug
                status = 'FAIL'
                error  = $_.Exception.Message
            })
            Write-Host "  [FAIL] $($s.Slug): $($_.Exception.Message)" -ForegroundColor Red
        }
    }

    $summaryPath = Join-Path $OutputRoot 'wave-3-3-run-summary.json'
    $summaryObj = [ordered]@{
        wave         = '3.3'
        executed_utc = (Get-Date).ToUniversalTime().ToString('o')
        dry_run      = [bool]$DryRun
        results      = $results
    }
    [System.IO.File]::WriteAllText($summaryPath, ($summaryObj | ConvertTo-Json -Depth 6), [System.Text.UTF8Encoding]::new($false))
    Write-Host "`nMaster summary written to: $summaryPath" -ForegroundColor Cyan
    $results | Format-Table -AutoSize
} finally {
    if (-not $KeepSessions) {
        if ($connectedAz) {
            try { Disconnect-AzAccount -Scope Process -ErrorAction SilentlyContinue | Out-Null } catch {}
        }
        if ($connectedGraph) {
            try { Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null } catch {}
        }
    }
}
