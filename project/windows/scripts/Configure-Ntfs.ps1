#Requires -Version 5.1
#Requires -RunAsAdministrator
[CmdletBinding()]
param(
    [string]$ConfigPath = (Join-Path $PSScriptRoot '..\..\config\lab-config.psd1')
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$config = Import-PowerShellDataFile -Path (Resolve-Path $ConfigPath)
$labUser = Get-LocalUser -Name $config.TestUsername -ErrorAction Stop
$labUserSid = "*$($labUser.SID.Value)"
$systemSid = '*S-1-5-18'
$administratorsSid = '*S-1-5-32-544'

$reader = $config.ReaderDirectory
$writer = $config.WriterDirectory

New-Item -ItemType Directory -Force -Path $reader, $writer | Out-Null
$seedFile = Join-Path $reader 'readme.txt'
if (-not (Test-Path -LiteralPath $seedFile)) {
    'EneasLab ReaderArea seed file' | Set-Content -LiteralPath $seedFile -Encoding UTF8
}

function Invoke-Icacls {
    param([Parameter(Mandatory)] [string[]]$Arguments)

    & icacls.exe @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "icacls failed with exit code $LASTEXITCODE: $($Arguments -join ' ')"
    }
}

Invoke-Icacls @($reader, '/inheritance:r')
Invoke-Icacls @(
    $reader, '/grant:r',
    "${systemSid}:(OI)(CI)(F)",
    "${administratorsSid}:(OI)(CI)(F)",
    "${labUserSid}:(OI)(CI)(RX)"
)

Invoke-Icacls @($writer, '/inheritance:r')
Invoke-Icacls @(
    $writer, '/grant:r',
    "${systemSid}:(OI)(CI)(F)",
    "${administratorsSid}:(OI)(CI)(F)",
    "${labUserSid}:(OI)(CI)(M)"
)

# Reset existing children so they inherit only the new, controlled parent ACLs.
if (Get-ChildItem -LiteralPath $reader -Force -ErrorAction SilentlyContinue) {
    Invoke-Icacls @((Join-Path $reader '*'), '/reset', '/T', '/C')
}
if (Get-ChildItem -LiteralPath $writer -Force -ErrorAction SilentlyContinue) {
    Invoke-Icacls @((Join-Path $writer '*'), '/reset', '/T', '/C')
}

Invoke-Icacls @($reader)
Invoke-Icacls @($writer)
Invoke-Icacls @($seedFile)

Write-Host '[DONE] NTFS ACLs are configured.'
Write-Host "Sign in as $($config.TestUsername) to prove ReaderArea denial and WriterArea create/modify/delete behavior."
