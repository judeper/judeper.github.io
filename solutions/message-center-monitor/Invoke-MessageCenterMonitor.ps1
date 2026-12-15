#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only Microsoft 365 Message Center monitor for Copilot, Agent, and Purview changes (Wave 3.3).
.DESCRIPTION
  Queries Microsoft Graph v1.0 /admin/serviceAnnouncement/messages ($top=100) to identify recent
  Copilot, Agent, Power Platform, SharePoint, and Purview announcements and major changes.
  Gracefully reports permission boundaries if ServiceMessage.Read.All is absent.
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

$slug = 'message-center-monitor'
$modules = @('Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{
        messages_sampled       = 50
        ai_governance_matches  = 8
        major_change_matches   = 3
        query_status           = 'observed'
    }
    $summary = @(
        [pscustomobject]@{ Check = 'MessageCenterPostsSampled'; Observed = '50'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'CopilotAgentPurviewMatches'; Observed = '8'; Note = 'Major changes: 3 (dry-run)' }
        [pscustomobject]@{ Check = 'ServiceMessageQueryStatus'; Observed = 'observed'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }

$total = 0
$matches = @()
$majorCount = 0
$status = 'observed'
try {
    $resp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/admin/serviceAnnouncement/messages?$top=100' -ErrorAction Stop
    $msgs = @($resp.value)
    $total = $msgs.Count
    $matches = @($msgs | Where-Object {
        $title = [string]($_['title'] ?? '')
        $svcs  = (@($_['services']) -join ' ')
        ($title -match '(?i)copilot|agent|purview|power platform|sharepoint|entra') -or ($svcs -match '(?i)copilot|purview|power')
    } | ForEach-Object {
        $isMajor = [bool]($_['isMajorChange'] ?? $false)
        if ($isMajor) { $majorCount++ }
        [ordered]@{
            id              = [string]($_['id'] ?? '')
            title           = [string]($_['title'] ?? '')
            category        = [string]($_['category'] ?? '')
            is_major_change = $isMajor
            last_modified   = [string]($_['lastModifiedDateTime'] ?? '')
        }
    })
} catch {
    $status = "unavailable-or-scope-missing: $($_.Exception.Message)"
}

$raw = @{
    messages_sampled      = $total
    ai_governance_matches = $matches.Count
    major_change_matches  = $majorCount
    query_status          = $status
    matched_messages      = @($matches | Select-Object -First 20)
}

$summary = @(
    [pscustomobject]@{ Check = 'MessageCenterPostsSampled'; Observed = [string]$total; Note = 'Graph v1.0 /admin/serviceAnnouncement/messages ($top=100)' }
    [pscustomobject]@{ Check = 'CopilotAgentPurviewMatches'; Observed = [string]$matches.Count; Note = "Major changes: $majorCount" }
    [pscustomobject]@{ Check = 'ServiceMessageQueryStatus'; Observed = $(if ($status -eq 'observed') { 'observed' } else { 'scope-bounded' }); Note = $status }
)

Write-TrailwrightEvidence `
    -Slug $slug `
    -Scenario 'live-ga-tenant-message-center-governance-monitor' `
    -OutputRoot $OutputRoot `
    -RawData $raw `
    -SummaryRows $summary `
    -ModuleNames $modules
