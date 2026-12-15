#Requires -Version 7.0
<#
.SYNOPSIS
  Read-only Microsoft Entra application credential sprawl and expiry detector (Wave 3.3).
.DESCRIPTION
  Audits Microsoft Entra application registrations via Graph v1.0 /applications for client secrets
  (passwordCredentials) and certificates (keyCredentials), flagging expired credentials, long-lived
  secrets (>365 days), and apps holding multiple active secrets. Never reads or logs secret values.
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

$slug = 'credential-oversharing-detector'
$modules = @('Microsoft.Graph.Authentication')

if ($DryRun) {
    $raw = @{
        applications_audited     = 10
        apps_with_client_secrets = 4
        apps_with_multi_secrets  = 1
        expired_credentials      = 2
        long_lived_secrets       = 1
    }
    $summary = @(
        [pscustomobject]@{ Check = 'ApplicationsAudited'; Observed = '10'; Note = 'Synthetic dry-run fixture' }
        [pscustomobject]@{ Check = 'AppsWithClientSecrets'; Observed = '4'; Note = 'Multi-secret apps: 1; Long-lived (>365d): 1 (dry-run)' }
        [pscustomobject]@{ Check = 'ExpiredCredentials'; Observed = '2'; Note = 'Synthetic dry-run fixture' }
    )
    Write-TrailwrightEvidence -Slug $slug -Scenario 'dry-run-fixture' -OutputRoot $OutputRoot -RawData $raw -SummaryRows $summary -ModuleNames $modules -DryRun
    return
}

$ctx = Get-MgContext
if (-not $ctx) { throw "No active Microsoft Graph session. Run Connect-MgGraph first." }

$resp = Invoke-MgGraphRequest -Method GET -Uri 'https://graph.microsoft.com/v1.0/applications?$select=id,displayName,passwordCredentials,keyCredentials&$top=100' -ErrorAction Stop
$apps = @($resp.value)

$now = (Get-Date).ToUniversalTime()
$withSecrets = 0
$multiSecrets = 0
$expired = 0
$longLived = 0

foreach ($app in $apps) {
    $pws = @($app['passwordCredentials'])
    $keys = @($app['keyCredentials'])
    if ($pws.Count -gt 0) { $withSecrets++ }
    if ($pws.Count -gt 1) { $multiSecrets++ }
    foreach ($c in ($pws + $keys)) {
        if ($c -and $c['endDateTime']) {
            $end = [datetime]::Parse([string]$c['endDateTime']).ToUniversalTime()
            if ($end -lt $now) { $expired++ }
            if ($c['startDateTime']) {
                $start = [datetime]::Parse([string]$c['startDateTime']).ToUniversalTime()
                if (($end - $start).TotalDays -gt 365) { $longLived++ }
            }
        }
    }
}

$raw = @{
    applications_audited     = $apps.Count
    apps_with_client_secrets = $withSecrets
    apps_with_multi_secrets  = $multiSecrets
    expired_credentials      = $expired
    long_lived_credentials   = $longLived
}

$summary = @(
    [pscustomobject]@{ Check = 'ApplicationsAudited'; Observed = [string]$apps.Count; Note = 'Graph v1.0 /applications ($top=100)' }
    [pscustomobject]@{ Check = 'AppsWithClientSecrets'; Observed = [string]$withSecrets; Note = "Multi-secret apps: $multiSecrets; Long-lived (>365d): $longLived" }
    [pscustomobject]@{ Check = 'ExpiredCredentials'; Observed = [string]$expired; Note = 'Password + key credentials past endDateTime' }
)

Write-TrailwrightEvidence `
    -Slug $slug `
    -Scenario 'live-ga-tenant-credential-oversharing-and-expiry-audit' `
    -OutputRoot $OutputRoot `
    -RawData $raw `
    -SummaryRows $summary `
    -ModuleNames $modules
