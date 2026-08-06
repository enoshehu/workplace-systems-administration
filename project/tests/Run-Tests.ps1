[CmdletBinding()]
param()

# Author: Enea Shehu
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# Exit codes:
#   0 = every Pester test passed
#   1 = one or more tests failed
#   2 = runner, configuration, Pester, or result-writing error
#   3 = wrong Windows identity for effective NTFS testing
#   4 = Samba credential prompt was cancelled

$testFile = Join-Path $PSScriptRoot 'Lab.Tests.ps1'
$projectRoot = Split-Path $PSScriptRoot -Parent
$configPath = Join-Path $projectRoot 'config\lab-config.psd1'
$consoleDirectory = Join-Path $projectRoot 'results\console'
$testResultDirectory = Join-Path $projectRoot 'results\test-results'
$finalDirectory = Join-Path $projectRoot 'results\final'
$summaryPath = Join-Path $consoleDirectory 'EneasLab-Test-Summary.txt'
$xmlPath = Join-Path $testResultDirectory 'EneasLab-Pester-Results.xml'
$finalSummaryPath = Join-Path $finalDirectory 'EneasLab-Final-Test-Summary.txt'

function Write-EneasLabSummary {
    param(
        [Parameter(Mandatory = $true)]$Result,
        [Parameter(Mandatory = $true)][string]$Path
    )

    $lines = @(
        'EneasLab Pester test summary'
        "Result: $($Result.Result)"
        "Total: $($Result.TotalCount)"
        "Passed: $($Result.PassedCount)"
        "Failed: $($Result.FailedCount)"
        "Skipped: $($Result.SkippedCount)"
        "Not run: $($Result.NotRunCount)"
        "Machine: $env:COMPUTERNAME"
        "Identity: $([System.Security.Principal.WindowsIdentity]::GetCurrent().Name)"
        "Machine-readable result: $xmlPath"
    )

    Set-Content -LiteralPath $Path -Value $lines -Encoding UTF8
}

$platform = [System.Environment]::OSVersion.Platform
if ($platform -ne [System.PlatformID]::Win32NT) {
    Write-Host 'ERROR: Run-Tests.ps1 must be executed inside the EneasLab Windows 11 VM.' -ForegroundColor Red
    exit 2
}

if (-not (Test-Path -LiteralPath $configPath -PathType Leaf)) {
    Write-Host "ERROR: Lab configuration was not found at: $configPath" -ForegroundColor Red
    exit 2
}

if (-not (Test-Path -LiteralPath $testFile -PathType Leaf)) {
    Write-Host "ERROR: Pester test file was not found at: $testFile" -ForegroundColor Red
    exit 2
}

try {
    $config = Import-PowerShellDataFile -LiteralPath $configPath
}
catch {
    Write-Host "ERROR: The lab configuration could not be loaded: $($_.Exception.Message)" -ForegroundColor Red
    exit 2
}

$currentIdentity = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
$expectedIdentity = "$env:COMPUTERNAME\$($config.TestUsername)"
if (-not $currentIdentity.Equals($expectedIdentity, [System.StringComparison]::OrdinalIgnoreCase)) {
    Write-Host "ERROR: Effective NTFS tests must run as $expectedIdentity. Current identity: $currentIdentity" -ForegroundColor Red
    exit 3
}

$pesterModule = Get-Module -ListAvailable -Name Pester |
    Where-Object { $_.Version -ge [version]'5.2.0' } |
    Sort-Object Version -Descending |
    Select-Object -First 1

if ($null -eq $pesterModule) {
    Write-Host 'ERROR: Pester 5.2.0 or later is required. Install it for all users before running this script.' -ForegroundColor Red
    exit 2
}

try {
    Import-Module $pesterModule.Path -Force -ErrorAction Stop
    foreach ($directory in @($consoleDirectory, $testResultDirectory, $finalDirectory)) {
        New-Item -ItemType Directory -Path $directory -Force | Out-Null
    }
}
catch {
    Write-Host "ERROR: The runner could not prepare Pester or the result folders: $($_.Exception.Message)" -ForegroundColor Red
    exit 2
}

Write-Host 'EneasLab attended validation'
Write-Host "Windows identity: $currentIdentity"
Write-Host 'Enter the separate Ubuntu Samba credential when prompted.'

$smbCredential = Get-Credential -UserName $config.TestUsername `
    -Message "Enter the Samba credential for \\$($config.DnsServiceName)\$($config.ShareName). Nothing is saved."

if ($null -eq $smbCredential) {
    Write-Host 'ERROR: The Samba credential prompt was cancelled. No tests were run.' -ForegroundColor Red
    exit 4
}

$exitCode = 2
try {
    $container = New-PesterContainer -Path $testFile -Data @{
        LabConfig    = $config
        SmbCredential = $smbCredential
    }

    $pesterConfiguration = New-PesterConfiguration
    $pesterConfiguration.Run.Container = $container
    $pesterConfiguration.Run.PassThru = $true
    $pesterConfiguration.Run.Exit = $false
    $pesterConfiguration.Output.Verbosity = 'Detailed'
    $pesterConfiguration.TestResult.Enabled = $true
    $pesterConfiguration.TestResult.OutputFormat = 'NUnitXml'
    $pesterConfiguration.TestResult.OutputPath = $xmlPath
    $pesterConfiguration.TestResult.TestSuiteName = 'EneasLab'

    $result = Invoke-Pester -Configuration $pesterConfiguration
    Write-EneasLabSummary -Result $result -Path $summaryPath

    if (($result.Result -eq 'Passed') -and ($result.FailedCount -eq 0)) {
        Copy-Item -LiteralPath $summaryPath -Destination $finalSummaryPath -Force
        $exitCode = 0
        Write-Host "All tests passed. Results: $xmlPath"
        Write-Host "Summary: $summaryPath"
    }
    else {
        if (Test-Path -LiteralPath $finalSummaryPath) {
            Remove-Item -LiteralPath $finalSummaryPath -Force
        }
        $exitCode = 1
        Write-Host "ERROR: $($result.FailedCount) test(s) failed. Results: $xmlPath" -ForegroundColor Red
    }
}
catch {
    Write-Host "ERROR: The Pester run could not be completed: $($_.Exception.Message)" -ForegroundColor Red
    $exitCode = 2
}
finally {
    $smbCredential = $null
    Remove-Variable -Name smbCredential -ErrorAction SilentlyContinue
}

exit $exitCode
