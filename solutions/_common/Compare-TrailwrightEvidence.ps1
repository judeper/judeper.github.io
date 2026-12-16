#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only local drift-diff comparator for Project Trailwright sanitized evidence snapshots.
.DESCRIPTION
  Compares two local sanitized-output.json files (BaselinePath vs CurrentPath) with ZERO tenant
  API calls and ZERO mutations. Classifies every observed scalar or keyed entity into:
    - Added
    - Removed
    - Changed
    - Unchanged
    - Unknown (when either snapshot has incomplete/partial/unknown coverage or incomparable types)
  Requires human governance review before interpreting risk or compliance impact.
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$BaselinePath,
    [Parameter(Mandatory)][string]$CurrentPath,
    [string]$OutputDir
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $BaselinePath)) { throw "Baseline file not found: $BaselinePath" }
if (-not (Test-Path -LiteralPath $CurrentPath))  { throw "Current file not found: $CurrentPath" }

$baseHash = (Get-FileHash -LiteralPath $BaselinePath -Algorithm SHA256).Hash.ToLowerInvariant()
$currHash = (Get-FileHash -LiteralPath $CurrentPath -Algorithm SHA256).Hash.ToLowerInvariant()

$baseObj = Get-Content -LiteralPath $BaselinePath -Raw | ConvertFrom-Json -AsHashtable
$currObj = Get-Content -LiteralPath $CurrentPath -Raw | ConvertFrom-Json -AsHashtable

function Get-CoverageStatus($obj) {
    if ($obj.ContainsKey('coverage') -and $obj['coverage'] -is [System.Collections.IDictionary] -and $obj['coverage'].ContainsKey('coverage_status')) {
        return [string]$obj['coverage']['coverage_status']
    }
    return 'unknown'
}

function Get-EntityStableId($item, [int]$index) {
    if ($item -is [System.Collections.IDictionary]) {
        foreach ($k in @('environment_name', 'id', 'slug', 'display_name', 'name', 'Check')) {
            if ($item.ContainsKey($k) -and -not [string]::IsNullOrWhiteSpace([string]$item[$k])) {
                return "$k=$($item[$k])"
            }
        }
    }
    return "index=$index"
}

$baseCov = Get-CoverageStatus $baseObj
$currCov = Get-CoverageStatus $currObj
$incompleteEvidence = ($baseCov -ne 'complete') -or ($currCov -ne 'complete')

$baseData = if ($baseObj.ContainsKey('data') -and $baseObj['data'] -is [System.Collections.IDictionary]) { $baseObj['data'] } else { @{} }
$currData = if ($currObj.ContainsKey('data') -and $currObj['data'] -is [System.Collections.IDictionary]) { $currObj['data'] } else { @{} }

$allKeys = @($baseData.Keys + $currData.Keys) | Sort-Object -Unique
$findings = [System.Collections.Generic.List[object]]::new()

foreach ($key in $allKeys) {
    $inBase = $baseData.ContainsKey($key)
    $inCurr = $currData.ContainsKey($key)

    if (-not $inBase -and $inCurr) {
        $findings.Add([ordered]@{ path = $key; classification = 'Added'; baseline = $null; current = $currData[$key]; note = 'Key present only in current snapshot.' })
        continue
    }
    if ($inBase -and -not $inCurr) {
        $cls = if ($incompleteEvidence) { 'Unknown' } else { 'Removed' }
        $note = if ($incompleteEvidence) { "Key absent in current snapshot, but coverage is incomplete (baseline=$baseCov, current=$currCov)." } else { 'Key removed in current snapshot.' }
        $findings.Add([ordered]@{ path = $key; classification = $cls; baseline = $baseData[$key]; current = $null; note = $note })
        continue
    }

    $bv = $baseData[$key]
    $cv = $currData[$key]

    $bIsList = ($bv -is [System.Collections.IList])
    $cIsList = ($cv -is [System.Collections.IList])

    if ($bIsList -and $cIsList) {
        $bMap = @{}
        for ($i = 0; $i -lt $bv.Count; $i++) { $bMap[(Get-EntityStableId $bv[$i] $i)] = $bv[$i] }
        $cMap = @{}
        for ($i = 0; $i -lt $cv.Count; $i++) { $cMap[(Get-EntityStableId $cv[$i] $i)] = $cv[$i] }

        $ids = @($bMap.Keys + $cMap.Keys) | Sort-Object -Unique
        foreach ($id in $ids) {
            $ePath = "$key[$id]"
            if (-not $bMap.ContainsKey($id)) {
                $findings.Add([ordered]@{ path = $ePath; classification = 'Added'; baseline = $null; current = $cMap[$id]; note = 'Entity added.' })
            } elseif (-not $cMap.ContainsKey($id)) {
                $cls = if ($incompleteEvidence) { 'Unknown' } else { 'Removed' }
                $note = if ($incompleteEvidence) { "Entity absent in current snapshot; incomplete coverage (baseline=$baseCov, current=$currCov) prevents confirming removal." } else { 'Entity removed.' }
                $findings.Add([ordered]@{ path = $ePath; classification = $cls; baseline = $bMap[$id]; current = $null; note = $note })
            } else {
                $bJson = ($bMap[$id] | ConvertTo-Json -Depth 8 -Compress)
                $cJson = ($cMap[$id] | ConvertTo-Json -Depth 8 -Compress)
                if ($bJson -eq $cJson) {
                    $findings.Add([ordered]@{ path = $ePath; classification = 'Unchanged'; baseline = $null; current = $null; note = 'Identical entity state.' })
                } else {
                    $findings.Add([ordered]@{ path = $ePath; classification = 'Changed'; baseline = $bMap[$id]; current = $cMap[$id]; note = 'Entity attributes changed.' })
                }
            }
        }
    } else {
        $bJson = ($bv | ConvertTo-Json -Depth 8 -Compress)
        $cJson = ($cv | ConvertTo-Json -Depth 8 -Compress)
        if ($bJson -eq $cJson) {
            $findings.Add([ordered]@{ path = $key; classification = 'Unchanged'; baseline = $bv; current = $cv; note = 'No change.' })
        } else {
            $findings.Add([ordered]@{ path = $key; classification = 'Changed'; baseline = $bv; current = $cv; note = 'Value changed.' })
        }
    }
}

$counts = [ordered]@{
    Added     = @($findings | Where-Object { $_.classification -eq 'Added' }).Count
    Removed   = @($findings | Where-Object { $_.classification -eq 'Removed' }).Count
    Changed   = @($findings | Where-Object { $_.classification -eq 'Changed' }).Count
    Unchanged = @($findings | Where-Object { $_.classification -eq 'Unchanged' }).Count
    Unknown   = @($findings | Where-Object { $_.classification -eq 'Unknown' }).Count
}

$report = [ordered]@{
    schema_version              = '1.0'
    compared_utc                = (Get-Date).ToUniversalTime().ToString('o')
    readonly_local_diff         = $true
    no_compliance_determination = $true
    human_review_required       = $true
    baseline                    = [ordered]@{
        path            = (Resolve-Path -LiteralPath $BaselinePath).Path
        sha256          = $baseHash
        slug            = $baseObj['slug']
        executed_utc    = $baseObj['executed_utc']
        coverage_status = $baseCov
    }
    current                     = [ordered]@{
        path            = (Resolve-Path -LiteralPath $CurrentPath).Path
        sha256          = $currHash
        slug            = $currObj['slug']
        executed_utc    = $currObj['executed_utc']
        coverage_status = $currCov
    }
    incomplete_evidence_warning = $incompleteEvidence
    counts                      = $counts
    findings                    = @($findings)
}

if (-not [string]::IsNullOrWhiteSpace($OutputDir)) {
    New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null
    $jsonOut = Join-Path $OutputDir 'drift-diff.json'
    $mdOut = Join-Path $OutputDir 'drift-diff.md'
    [System.IO.File]::WriteAllText($jsonOut, ($report | ConvertTo-Json -Depth 10), [System.Text.UTF8Encoding]::new($false))

    $nonUnchanged = @($findings | Where-Object { $_.classification -ne 'Unchanged' })
    $rows = if ($nonUnchanged.Count -gt 0) {
        ($nonUnchanged | ForEach-Object { "| ``$($_.path)`` | **$($_.classification)** | $($_.note) |" }) -join "`n"
    } else {
        "| *(no differences detected)* | Unchanged | Baseline and current snapshots match. |"
    }

    $md = @"
# Trailwright Local Drift-Diff Report

- **Compared (UTC):** ``$($report.compared_utc)``
- **Baseline:** ``$($report.baseline.slug)`` (``$($report.baseline.executed_utc)``, coverage: ``$baseCov``, SHA-256: ``$baseHash``)
- **Current:** ``$($report.current.slug)`` (``$($report.current.executed_utc)``, coverage: ``$currCov``, SHA-256: ``$currHash``)
- **Summary:** Added: **$($counts.Added)** | Removed: **$($counts.Removed)** | Changed: **$($counts.Changed)** | Unchanged: **$($counts.Unchanged)** | Unknown (incomplete evidence): **$($counts.Unknown)**

> **Human review required:** This local diff makes no tenant changes and no compliance determination.

| Path | Classification | Note |
|---|---|---|
$rows
"@
    [System.IO.File]::WriteAllText($mdOut, $md, [System.Text.UTF8Encoding]::new($false))
}

return [pscustomobject]$report
