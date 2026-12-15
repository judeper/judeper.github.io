#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only Power Platform environment lifecycle governance auditor (Wave 3.2).
.DESCRIPTION
  Audits Power Platform environment SKU distribution (Default, Production, Sandbox, Developer, Trial),
  Managed Environment activation ratio, security-group scoping, and region sprawl via the native
  BAP Admin REST API (Az.Accounts process-scoped token). Makes NO tenant writes and NO compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'environment-lifecycle-management'
$modules = @('Az.Accounts')

if ($DryRun) {
    $raw = @{
        total_environments       = 5
        managed_environments     = 3
        unmanaged_environments   = 2
        security_group_scoped    = 2
        sku_breakdown            = @{ Default = 1; Production = 2; Sandbox = 1; Developer = 1 }
    }
    $summary = @(
        [pscustomobject]@{ Check = 'TotalPowerPlatformEnvironments'; Observed = '5'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'ManagedEnvironmentRatio'; Observed = '3/5'; Note = 'Unmanaged: 2 (dry-run)' }
        [pscustomobject]@{ Check = 'SecurityGroupScopedEnvironments'; Observed = '2/5'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$bap = Get-TrailwrightPowerPlatformBapData -IncludeEnvironments
$envs = @($bap.environments)

$managed = @($envs | Where-Object { $_['is_managed'] -eq $true }).Count
$unmanaged = $envs.Count - $managed
$secGroup = @($envs | Where-Object { $_['has_security_group'] -eq $true }).Count

$skuCounts = [ordered]@{}
foreach ($e in $envs) {
    $sku = [string]($e['environment_type'] ?? 'Unknown')
    if (-not $skuCounts.Contains($sku)) { $skuCounts[$sku] = 0 }
    $skuCounts[$sku]++
}

$regionCounts = [ordered]@{}
foreach ($e in $envs) {
    $loc = [string]($e['location'] ?? 'Unknown')
    if (-not $regionCounts.Contains($loc)) { $regionCounts[$loc] = 0 }
    $regionCounts[$loc]++
}

$skuSummaryText = (@($skuCounts.GetEnumerator() | ForEach-Object { "$($_.Key)=$($_.Value)" }) -join ', ')

$raw = @{
    total_environments       = $envs.Count
    managed_environments     = $managed
    unmanaged_environments   = $unmanaged
    security_group_scoped    = $secGroup
    sku_breakdown            = $skuCounts
    region_breakdown         = $regionCounts
    environments             = $envs
}

$summary = @(
    [pscustomobject]@{ Check = 'TotalPowerPlatformEnvironments'; Observed = [string]$envs.Count; Note = $skuSummaryText }
    [pscustomobject]@{ Check = 'ManagedEnvironmentRatio'; Observed = "$managed/$($envs.Count)"; Note = "Unmanaged environments: $unmanaged" }
    [pscustomobject]@{ Check = 'SecurityGroupScopedEnvironments'; Observed = "$secGroup/$($envs.Count)"; Note = "Regions observed: $($regionCounts.Count)" }
)

Write-TrailwrightEvidence `
    -Slug $slug `
    -Scenario 'live-ga-tenant-power-platform-environment-lifecycle-audit' `
    -OutputRoot $OutputRoot `
    -RawData $raw `
    -SummaryRows $summary `
    -ModuleNames $modules
