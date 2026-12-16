#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only cross-solution evidence manifest & integrity verifier (Wave 3.6).
.DESCRIPTION
  Scans the local Trailwright evidence directory for existing solution manifest.sha256.json files,
  verifies SHA-256 hashes of every sanitized-output.json and summary.csv on disk, and emits a
  consolidated integrity report. Makes NO tenant writes and makes NO compliance determination.
#>

[CmdletBinding()]
param(
    [string]$OutputRoot = 'C:\dev\trailwright-checker\lab-evidence',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\_common\TrailwrightEvidence.psm1') -Force

$slug = 'cross-solution-integration'
$modules = @('TrailwrightEvidence')

if ($DryRun) {
    $raw = @{ manifests_scanned = 10; manifests_verified = 10; hash_mismatches = 0 }
    $summary = @(
        [pscustomobject]@{ Check = 'EvidenceManifestsVerified'; Observed = '10/10'; Note = 'Hash mismatches: 0 (dry-run)' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$manifests = @(Get-ChildItem -Path $OutputRoot -Filter 'manifest.sha256.json' -Recurse -ErrorAction SilentlyContinue | Where-Object { $_.Directory.Name -ne $slug })
$verified = 0
$mismatches = 0
foreach ($mf in $manifests) {
    try {
        $obj = Get-Content $mf.FullName -Raw | ConvertFrom-Json
        $sanPath = Join-Path $mf.Directory.FullName 'sanitized-output.json'
        $sumPath = Join-Path $mf.Directory.FullName 'summary.csv'
        $h1 = (Get-FileHash $sanPath -Algorithm SHA256).Hash
        $h2 = (Get-FileHash $sumPath -Algorithm SHA256).Hash
        if ($h1 -eq $obj.sha256.'sanitized-output.json' -and $h2 -eq $obj.sha256.'summary.csv') { $verified++ } else { $mismatches++ }
    } catch { $mismatches++ }
}

$raw = @{ manifests_scanned = $manifests.Count; manifests_verified = $verified; hash_mismatches = $mismatches }
$summary = @(
    [pscustomobject]@{ Check = 'EvidenceManifestsVerified'; Observed = "$verified/$($manifests.Count)"; Note = "SHA-256 hash mismatches: $mismatches" }
)
Write-TrailwrightEvidence -Slug $slug -Scenario 'live-ga-tenant-cross-solution-evidence-integrity-check' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules
