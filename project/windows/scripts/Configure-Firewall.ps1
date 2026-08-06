#Requires -Version 5.1
#Requires -RunAsAdministrator
[CmdletBinding()]
param(
    [string]$ConfigPath = (Join-Path $PSScriptRoot '..\..\config\lab-config.psd1')
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$config = Import-PowerShellDataFile -Path (Resolve-Path $ConfigPath)
$labSubnet = '10.20.30.0/24'

Set-NetFirewallProfile -Profile Domain, Private, Public -Enabled True

foreach ($displayName in @($config.FirewallRuleName, $config.IcmpRuleName)) {
    Get-NetFirewallRule -DisplayName $displayName -ErrorAction SilentlyContinue |
        Remove-NetFirewallRule
}

New-NetFirewallRule -DisplayName $config.FirewallRuleName `
    -Description 'EneasLab controlled TCP 8080 verification rule' `
    -Direction Inbound -Protocol TCP -LocalPort 8080 -Action Allow `
    -Profile Private -RemoteAddress $labSubnet | Out-Null

New-NetFirewallRule -DisplayName $config.IcmpRuleName `
    -Description 'EneasLab lab-scoped inbound echo prerequisite' `
    -Direction Inbound -Protocol ICMPv4 -IcmpType 8 -Action Allow `
    -Profile Private -RemoteAddress $labSubnet | Out-Null

function Get-EneasLabFirewallRule {
    param([Parameter(Mandatory)] [string]$DisplayName)

    $rule = Get-NetFirewallRule -DisplayName $DisplayName
    $port = $rule | Get-NetFirewallPortFilter
    $address = $rule | Get-NetFirewallAddressFilter
    [pscustomobject]@{
        DisplayName   = $rule.DisplayName
        Enabled       = $rule.Enabled
        Profile       = $rule.Profile
        Direction     = $rule.Direction
        Action        = $rule.Action
        Protocol      = $port.Protocol
        LocalPort     = $port.LocalPort
        IcmpType      = $port.IcmpType
        RemoteAddress = $address.RemoteAddress -join ','
    }
}

Get-NetFirewallProfile |
    Select-Object Name, Enabled, DefaultInboundAction

Get-EneasLabFirewallRule -DisplayName $config.FirewallRuleName
Get-EneasLabFirewallRule -DisplayName $config.IcmpRuleName

Write-Host '[DONE] EneasLab firewall profiles and scoped rules are configured.'
