#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only segregation of duties (SoD) & overlapping privileged role detector (Wave 3.5).
.DESCRIPTION
  Audits active Microsoft Entra directory roles and role member overlap via Graph v1.0
  (/directoryRoles?$expand=members) to identify accounts holding multiple privileged admin roles
  (persisting aggregate counts only, zero UPNs). Makes NO tenant writes and NO compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'segregation-detector'
$modules = @('Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{ active_roles = 6; unique_privileged_principals = 3; multi_role_principals = 1 }
    $summary = @(
        [pscustomobject]@{ Check = 'ActiveDirectoryRoles'; Observed = '6'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'MultiRolePrivilegedPrincipals'; Observed = '1/3'; Note = 'Aggregate count only; zero PII (dry-run)' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }

$roles = @((Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/directoryRoles?$select=id,displayName&$expand=members($select=id)' -ErrorAction Stop).value)
$memberRoleCounts = @{}
foreach ($r in $roles) {
    foreach ($m in @($r['members'])) {
        $mid = [string]$m['id']
        if ($mid) {
            if (-not $memberRoleCounts.ContainsKey($mid)) { $memberRoleCounts[$mid] = 0 }
            $memberRoleCounts[$mid]++
        }
    }
}
$uniquePrinc = $memberRoleCounts.Count
$multiRole = @($memberRoleCounts.Values | Where-Object { $_ -gt 1 }).Count

$raw = @{ active_roles = $roles.Count; unique_privileged_principals = $uniquePrinc; multi_role_principals = $multiRole }
$summary = @(
    [pscustomobject]@{ Check = 'ActiveDirectoryRoles'; Observed = [string]$roles.Count; Note = 'Graph v1.0 /directoryRoles?$expand=members' }
    [pscustomobject]@{ Check = 'MultiRolePrivilegedPrincipals'; Observed = "$multiRole/$uniquePrinc"; Note = 'Principals holding >1 active Entra directory role (aggregate only)' }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-segregation-of-duties-audit' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
