#Requires -Version 7.0
<#
.SYNOPSIS
  Shared read-only evidence writer, PII/tenant sanitizer, and SHA-256 manifest helper
  for Project Trailwright Phase 3 PowerShell solutions.
#>

Set-StrictMode -Version Latest

function ConvertTo-SanitizedText {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Text,
        [string[]]$ExtraRedactValues = @()
    )

    $out = $Text

    # Redact explicit caller-supplied tenant domains / display names / IDs first
    $idx = 1
    foreach ($val in ($ExtraRedactValues | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | Sort-Object Length -Descending -Unique)) {
        $escaped = [regex]::Escape($val)
        $out = [regex]::Replace($out, $escaped, "<REDACTED_$idx>", [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
        $idx++
    }

    # Redact email / UPN addresses first so local-parts are never left exposed
    $out = [regex]::Replace($out, '\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b', '<REDACTED_UPN>')

    # Redact remaining *.onmicrosoft.com domains
    $out = [regex]::Replace($out, '\b[a-zA-Z0-9-]+\.onmicrosoft\.com\b', '<TENANT_DOMAIN>.onmicrosoft.com', 'IgnoreCase')

    # Redact GUIDs deterministically by first-seen order
    $guidState = @{ counter = 0; map = @{} }
    $out = [regex]::Replace($out, '\b[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\b', {
        param($m)
        $key = $m.Value.ToLowerInvariant()
        if (-not $guidState.map.ContainsKey($key)) {
            $guidState.counter++
            $guidState.map[$key] = ('<GUID_{0:D2}>' -f $guidState.counter)
        }
        return $guidState.map[$key]
    })

    return $out
}

function Write-TrailwrightEvidence {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Slug,
        [Parameter(Mandatory)][string]$Scenario,
        [Parameter(Mandatory)][string]$OutputRoot,
        [Parameter(Mandatory)][hashtable]$RawData,
        [Parameter(Mandatory)][object[]]$SummaryRows,
        [string[]]$ModuleNames = @(),
        [string[]]$ExtraRedactValues = @(),
        [string]$CollectorVersion = '2.0.0',
        [string]$ApiVersion = 'mixed-v1.0',
        [string]$QueryScope = 'bounded-readonly-snapshot',
        [Nullable[datetime]]$StartedUtc = $null,
        [Nullable[int]]$ItemsSeen = $null,
        [Nullable[int]]$ItemsEmitted = $null,
        [int]$PagesRead = 1,
        [int]$RetryCount = 0,
        [int]$ItemsSkipped = 0,
        [string[]]$Errors = @(),
        [switch]$PaginationUnresolved,
        [switch]$PermissionDenied,
        [switch]$DryRun
    )

    $slugDir = Join-Path $OutputRoot $Slug
    New-Item -ItemType Directory -Force -Path $slugDir | Out-Null

    $completedDt = (Get-Date).ToUniversalTime()
    $startedDt = if ($StartedUtc) { $StartedUtc.Value.ToUniversalTime() } else { $completedDt }
    $executedUtc = $completedDt.ToString('o')
    $startedUtcStr = $startedDt.ToString('o')
    $executedDate = $completedDt.ToString('yyyy-MM-dd')
    $runId = [guid]::NewGuid().ToString()

    $sourceCommit = 'unknown'
    try {
        $gitSha = (& git -C $PSScriptRoot rev-parse --short HEAD 2>$null)
        if ($LASTEXITCODE -eq 0 -and -not [string]::IsNullOrWhiteSpace($gitSha)) {
            $sourceCommit = $gitSha.Trim()
        }
    } catch { }

    $emittedCount = if ($null -ne $ItemsEmitted) { [int]$ItemsEmitted } else { @($SummaryRows).Count }
    $seenCount = if ($null -ne $ItemsSeen) { [int]$ItemsSeen } else { $emittedCount + $ItemsSkipped }
    $errorList = @($Errors | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })

    # Enforce evidence completeness invariant:
    # Never report 'complete' when DryRun is set, pagination is unresolved, a permission failed,
    # items were skipped, errors occurred, or explicit completeness counters were not supplied.
    $explicitCoverage = ($null -ne $ItemsSeen)
    if ($DryRun) {
        $coverageStatus = 'unknown'
        $coverageNote = 'Dry-run fixture execution; no live tenant API calls were made.'
    } elseif ($errorList.Count -gt 0 -and $emittedCount -eq 0) {
        $coverageStatus = 'failed'
        $coverageNote = 'Collection failed with errors and emitted zero summary rows.'
    } elseif ($PaginationUnresolved -or $PermissionDenied -or $ItemsSkipped -gt 0 -or $errorList.Count -gt 0) {
        $coverageStatus = 'partial'
        $coverageNote = 'Partial visibility: unresolved pagination, permission restriction, skipped items, or non-fatal errors occurred.'
    } elseif (-not $explicitCoverage) {
        $coverageStatus = 'partial'
        $coverageNote = 'Bounded snapshot collector: explicit full-tenant pagination counters were not asserted.'
    } else {
        $coverageStatus = 'complete'
        $coverageNote = 'Explicitly bounded query scope completed with zero unresolved pages, skipped items, or errors.'
    }

    $modVersions = @{}
    foreach ($m in $ModuleNames) {
        $loaded = Get-Module -Name $m | Select-Object -First 1
        if (-not $loaded) {
            $loaded = Get-Module -ListAvailable -Name $m | Sort-Object Version -Descending | Select-Object -First 1
        }
        $modVersions[$m] = if ($loaded) { $loaded.Version.ToString() } else { 'not-installed' }
    }

    $envelope = [ordered]@{
        schema_version              = '2.0'
        run_id                      = $runId
        slug                        = $Slug
        started_utc                 = $startedUtcStr
        completed_utc               = $executedUtc
        executed_utc                = $executedUtc
        executed_date               = $executedDate
        collector_version           = $CollectorVersion
        source_commit               = $sourceCommit
        api_version                 = $ApiVersion
        query_scope                 = $QueryScope
        scenario                    = $Scenario
        dry_run                     = [bool]$DryRun
        readonly_mode               = $true
        no_compliance_determination = $true
        redaction_policy_version    = '1.0-allowlist-pii-regex'
        coverage                    = [ordered]@{
            coverage_status       = $coverageStatus
            coverage_note         = $coverageNote
            items_seen            = $seenCount
            items_emitted         = $emittedCount
            pages_read            = $PagesRead
            retry_count           = $RetryCount
            items_skipped         = $ItemsSkipped
            pagination_unresolved = [bool]$PaginationUnresolved
            permission_denied     = [bool]$PermissionDenied
            errors                = $errorList
        }
        pwsh_version                = $PSVersionTable.PSVersion.ToString()
        module_versions             = $modVersions
        data                        = $RawData
    }

    $rawJsonPath = Join-Path $slugDir 'raw-output.json'
    $sanitizedJsonPath = Join-Path $slugDir 'sanitized-output.json'
    $csvPath = Join-Path $slugDir 'summary.csv'
    $manifestPath = Join-Path $slugDir 'manifest.sha256.json'

    $rawJson = $envelope | ConvertTo-Json -Depth 10
    [System.IO.File]::WriteAllText($rawJsonPath, $rawJson, [System.Text.UTF8Encoding]::new($false))

    $sanitizedJson = ConvertTo-SanitizedText -Text $rawJson -ExtraRedactValues $ExtraRedactValues
    [System.IO.File]::WriteAllText($sanitizedJsonPath, $sanitizedJson, [System.Text.UTF8Encoding]::new($false))

    $SummaryRows | Export-Csv -Path $csvPath -NoTypeInformation -Encoding utf8NoBOM

    $files = @('raw-output.json', 'sanitized-output.json', 'summary.csv')
    $hashes = [ordered]@{}
    foreach ($f in $files) {
        $full = Join-Path $slugDir $f
        $hashes[$f] = (Get-FileHash -Path $full -Algorithm SHA256).Hash.ToLowerInvariant()
    }

    $manifest = [ordered]@{
        schema_version              = '2.0'
        run_id                      = $runId
        slug                        = $Slug
        started_utc                 = $startedUtcStr
        completed_utc               = $executedUtc
        executed_utc                = $executedUtc
        executed_date               = $executedDate
        collector_version           = $CollectorVersion
        source_commit               = $sourceCommit
        api_version                 = $ApiVersion
        query_scope                 = $QueryScope
        scenario                    = $Scenario
        dry_run                     = [bool]$DryRun
        readonly_mode               = $true
        no_compliance_determination = $true
        redaction_policy_version    = '1.0-allowlist-pii-regex'
        coverage_status             = $coverageStatus
        coverage_note               = $coverageNote
        items_seen                  = $seenCount
        items_emitted               = $emittedCount
        pages_read                  = $PagesRead
        retry_count                 = $RetryCount
        items_skipped               = $ItemsSkipped
        errors                      = $errorList
        badge_text                  = if ($DryRun) {
            "Dry-run self-test only (executed $executedDate; synthetic fixture; not lab-validated)"
        } else {
            "Lab-tested (executed $executedDate; observed $Scenario; no compliance determination)"
        }
        sha256                      = $hashes
    }
    [System.IO.File]::WriteAllText($manifestPath, ($manifest | ConvertTo-Json -Depth 6), [System.Text.UTF8Encoding]::new($false))

    return [pscustomobject]@{
        Slug           = $Slug
        RunId          = $runId
        CoverageStatus = $coverageStatus
        OutputDir      = $slugDir
        ExecutedDate   = $executedDate
        DryRun         = [bool]$DryRun
        BadgeText      = $manifest.badge_text
        RawJson        = $rawJsonPath
        SanitizedJson  = $sanitizedJsonPath
        SummaryCsv     = $csvPath
        ManifestJson   = $manifestPath
    }
}

function Get-TrailwrightPowerPlatformBapData {
    [CmdletBinding()]
    param(
        [switch]$IncludeEnvironments,
        [switch]$IncludeDlpPolicies
    )

    $tok = Get-AzAccessToken -ResourceUrl 'https://api.bap.microsoft.com/' -AsSecureString -ErrorAction Stop
    $bearer = [System.Net.NetworkCredential]::new('', $tok.Token).Password
    $headers = @{ Authorization = "Bearer $bearer" }
    $out = [ordered]@{ environments = @(); dlp_policies = @() }

    if ($IncludeEnvironments) {
        $envResp = Invoke-RestMethod -Method GET -Uri 'https://api.bap.microsoft.com/providers/Microsoft.BusinessAppPlatform/scopes/admin/environments?api-version=2023-06-01' -Headers $headers -MaximumRetryCount 3 -RetryIntervalSec 3 -ErrorAction Stop
        $out.environments = @($envResp.value | ForEach-Object {
            $props = $_.properties
            $govLevel = if ($props -and $props.PSObject.Properties['governanceConfiguration'] -and $props.governanceConfiguration) {
                $props.governanceConfiguration.protectionLevel
            } else { $null }
            $secGroup = if ($props -and $props.PSObject.Properties['linkedEnvironmentMetadata'] -and $props.linkedEnvironmentMetadata -and $props.linkedEnvironmentMetadata.PSObject.Properties['securityGroupId']) {
                $props.linkedEnvironmentMetadata.securityGroupId
            } else { $null }
            [ordered]@{
                environment_name   = $_.name
                display_name       = if ($props) { $props.displayName } else { $null }
                environment_type   = if ($props) { $props.environmentSku } else { $null }
                location           = $_.location
                protection_level   = $govLevel
                is_managed         = ($govLevel -eq 'Standard')
                has_security_group = (-not [string]::IsNullOrWhiteSpace($secGroup))
            }
        })
    }

    if ($IncludeDlpPolicies) {
        $dlpResp = Invoke-RestMethod -Method GET -Uri 'https://api.bap.microsoft.com/providers/Microsoft.BusinessAppPlatform/scopes/admin/apiPolicies?api-version=2021-04-01' -Headers $headers -MaximumRetryCount 3 -RetryIntervalSec 3 -ErrorAction Stop
        $dlpItems = if ($dlpResp -and $dlpResp.PSObject.Properties['value']) { @($dlpResp.value) } else { @() }
        $out.dlp_policies = @($dlpItems | ForEach-Object {
            $props = if ($_.PSObject.Properties['properties'] -and $_.properties) { $_.properties } else { $_ }
            $groups = if ($props -and $props.PSObject.Properties['connectorGroups']) { @($props.connectorGroups) } else { @() }
            $blocked = ($groups | Where-Object { $_.PSObject.Properties['classification'] -and $_.classification -eq 'Blocked' } | ForEach-Object { if ($_.PSObject.Properties['connectors']) { @($_.connectors).Count } else { 0 } } | Measure-Object -Sum).Sum
            $business = ($groups | Where-Object { $_.PSObject.Properties['classification'] -and $_.classification -eq 'Confidential' } | ForEach-Object { if ($_.PSObject.Properties['connectors']) { @($_.connectors).Count } else { 0 } } | Measure-Object -Sum).Sum
            $dispName = if ($props -and $props.PSObject.Properties['displayName']) { $props.displayName } elseif ($_.PSObject.Properties['name']) { $_.name } else { $null }
            $envType = if ($props -and $props.PSObject.Properties['environmentType']) { $props.environmentType } elseif ($props -and $props.PSObject.Properties['defaultApiGroup']) { $props.defaultApiGroup } else { 'Unspecified' }
            [ordered]@{
                display_name        = $dispName
                environment_type    = $envType
                business_connectors = [int]($business ?? 0)
                blocked_connectors  = [int]($blocked ?? 0)
            }
        })
    }

    return [pscustomobject]$out
}

Export-ModuleMember -Function ConvertTo-SanitizedText, Write-TrailwrightEvidence, Get-TrailwrightPowerPlatformBapData
