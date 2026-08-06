#Requires -Version 5.1
#Requires -RunAsAdministrator
[CmdletBinding()]
param(
    [switch]$ResetPasswords,
    [string]$ConfigPath = (Join-Path $PSScriptRoot '..\..\config\lab-config.psd1')
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$config = Import-PowerShellDataFile -Path (Resolve-Path $ConfigPath)
$administrators = Get-LocalGroup -SID 'S-1-5-32-544'

function Ensure-LabUser {
    param(
        [Parameter(Mandatory)] [string]$Name,
        [Parameter(Mandatory)] [string]$Description
    )

    $existing = Get-LocalUser -Name $Name -ErrorAction SilentlyContinue
    if (-not $existing) {
        $password = Read-Host "Enter a lab-only password for $Name" -AsSecureString
        try {
            New-LocalUser -Name $Name -Password $password -Description $Description -AccountNeverExpires | Out-Null
            Write-Host "[CREATED] Local account $Name"
        }
        finally {
            $password = $null
        }
    }
    elseif ($ResetPasswords) {
        $password = Read-Host "Enter a new lab-only password for $Name" -AsSecureString
        try {
            Set-LocalUser -Name $Name -Password $password
            Write-Host "[UPDATED] Password reset interactively for $Name"
        }
        finally {
            $password = $null
        }
    }
    else {
        Write-Host "[EXISTS] Local account $Name"
    }

    Enable-LocalUser -Name $Name
}

Ensure-LabUser -Name $config.AdminUsername -Description 'EneasLab configuration administrator'
Ensure-LabUser -Name $config.TestUsername -Description 'EneasLab standard test identity'

$adminMembers = Get-LocalGroupMember -Group $administrators.Name
$adminPattern = "\\$([regex]::Escape($config.AdminUsername))$"
$userPattern = "\\$([regex]::Escape($config.TestUsername))$"

if (-not ($adminMembers | Where-Object Name -Match $adminPattern)) {
    Add-LocalGroupMember -Group $administrators.Name -Member $config.AdminUsername
    Write-Host "[UPDATED] $($config.AdminUsername) added to $($administrators.Name)"
}

$adminMembers = Get-LocalGroupMember -Group $administrators.Name
if ($adminMembers | Where-Object Name -Match $userPattern) {
    Remove-LocalGroupMember -Group $administrators.Name -Member $config.TestUsername
    Write-Host "[UPDATED] $($config.TestUsername) removed from $($administrators.Name)"
}

Get-LocalUser -Name $config.AdminUsername, $config.TestUsername |
    Select-Object Name, Enabled, Description, PrincipalSource

Get-LocalGroupMember -Group $administrators.Name |
    Where-Object Name -Match "\\($([regex]::Escape($config.AdminUsername))|$([regex]::Escape($config.TestUsername)))$" |
    Select-Object Name, ObjectClass, PrincipalSource

Write-Host '[DONE] EneasLab local-user configuration is complete.'
