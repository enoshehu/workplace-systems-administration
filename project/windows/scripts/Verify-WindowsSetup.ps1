#Requires -Version 5.1
[CmdletBinding()]
param(
    [string]$ConfigPath = (Join-Path $PSScriptRoot '..\..\config\lab-config.psd1'),
    [switch]$SkipNetworkChecks
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$config = Import-PowerShellDataFile -Path (Resolve-Path $ConfigPath)
$script:FailureCount = 0

function Test-State {
    param(
        [Parameter(Mandatory)] [bool]$Condition,
        [Parameter(Mandatory)] [string]$Message
    )

    if ($Condition) {
        Write-Host "[PASS] $Message"
    }
    else {
        Write-Host "[FAIL] $Message" -ForegroundColor Red
        $script:FailureCount++
    }
}

function Get-ExplicitUserRule {
    param(
        [Parameter(Mandatory)] [string]$Path,
        [Parameter(Mandatory)] [string]$Username
    )

    (Get-Acl -LiteralPath $Path).Access | Where-Object {
        -not $_.IsInherited -and
        $_.AccessControlType -eq [System.Security.AccessControl.AccessControlType]::Allow -and
        $_.IdentityReference.Value -match "\\$([regex]::Escape($Username))$"
    }
}

$operatingSystem = Get-CimInstance Win32_OperatingSystem
$processor = Get-CimInstance Win32_Processor | Select-Object -First 1
Test-State ($operatingSystem.Caption -like '*Windows 11*') 'Client operating system is Windows 11'
Test-State ([int]$operatingSystem.BuildNumber -ge 22000) 'Windows build is in the Windows 11 family'
Test-State ([int]$processor.Architecture -eq 12) 'Guest processor architecture is ARM64'
Test-State ($env:COMPUTERNAME -ieq $config.WindowsHostname) "Computer name is $($config.WindowsHostname)"

$labAddress = Get-NetIPAddress -AddressFamily IPv4 -IPAddress $config.WindowsIp -ErrorAction SilentlyContinue
Test-State ($null -ne $labAddress) "Windows owns $($config.WindowsIp)"
if ($labAddress) {
    Test-State ($labAddress.PrefixLength -eq 24) 'Windows lab prefix length is 24'
    $dns = Get-DnsClientServerAddress -InterfaceIndex $labAddress.InterfaceIndex -AddressFamily IPv4
    Test-State ($dns.ServerAddresses -contains $config.LinuxIp) "Lab adapter DNS includes $($config.LinuxIp)"

    $defaultRoute = Get-NetRoute -InterfaceIndex $labAddress.InterfaceIndex -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue
    Test-State ($null -eq $defaultRoute) 'Lab adapter has no default gateway'
}

$adminUser = Get-LocalUser -Name $config.AdminUsername -ErrorAction SilentlyContinue
$testUser = Get-LocalUser -Name $config.TestUsername -ErrorAction SilentlyContinue
Test-State ($null -ne $adminUser -and $adminUser.Enabled) "$($config.AdminUsername) exists and is enabled"
Test-State ($null -ne $testUser -and $testUser.Enabled) "$($config.TestUsername) exists and is enabled"

$administrators = Get-LocalGroup -SID 'S-1-5-32-544'
$adminMembers = Get-LocalGroupMember -Group $administrators.Name
Test-State ([bool]($adminMembers | Where-Object Name -Match "\\$([regex]::Escape($config.AdminUsername))$")) "$($config.AdminUsername) is an administrator"
Test-State (-not [bool]($adminMembers | Where-Object Name -Match "\\$([regex]::Escape($config.TestUsername))$")) "$($config.TestUsername) is not an administrator"

$profiles = Get-NetFirewallProfile
Test-State (-not [bool]($profiles | Where-Object Enabled -ne $true)) 'Domain, Private, and Public firewall profiles are enabled'

function Test-FirewallRule {
    param(
        [Parameter(Mandatory)] [string]$DisplayName,
        [Parameter(Mandatory)] [string]$Protocol,
        [string]$LocalPort,
        [string]$IcmpType
    )

    $rule = Get-NetFirewallRule -DisplayName $DisplayName -ErrorAction SilentlyContinue
    Test-State ($null -ne $rule) "Firewall rule exists: $DisplayName"
    if (-not $rule) { return }

    $port = $rule | Get-NetFirewallPortFilter
    $address = $rule | Get-NetFirewallAddressFilter
    Test-State ($rule.Enabled -eq 'True') "$DisplayName is enabled"
    Test-State ($rule.Direction -eq 'Inbound' -and $rule.Action -eq 'Allow') "$DisplayName is inbound Allow"
    Test-State ($rule.Profile -eq 'Private') "$DisplayName is Private-profile only"
    Test-State ([string]$port.Protocol -eq $Protocol) "$DisplayName uses $Protocol"
    if ($LocalPort) { Test-State ([string]$port.LocalPort -eq $LocalPort) "$DisplayName uses local port $LocalPort" }
    if ($IcmpType) { Test-State ([string]$port.IcmpType -eq $IcmpType) "$DisplayName uses ICMP type $IcmpType" }
    Test-State ($address.RemoteAddress -contains '10.20.30.0/255.255.255.0' -or $address.RemoteAddress -contains '10.20.30.0/24') "$DisplayName is scoped to 10.20.30.0/24"
}

Test-FirewallRule -DisplayName $config.FirewallRuleName -Protocol 'TCP' -LocalPort '8080'
Test-FirewallRule -DisplayName $config.IcmpRuleName -Protocol 'ICMPv4' -IcmpType '8'

Test-State (Test-Path -LiteralPath $config.ReaderDirectory -PathType Container) 'ReaderArea exists'
Test-State (Test-Path -LiteralPath $config.WriterDirectory -PathType Container) 'WriterArea exists'

if ((Test-Path -LiteralPath $config.ReaderDirectory) -and $testUser) {
    $readerRule = Get-ExplicitUserRule -Path $config.ReaderDirectory -Username $config.TestUsername
    Test-State ($null -ne $readerRule) 'ReaderArea has an explicit labuser allow rule'
    if ($readerRule) {
        $readerRights = [System.Security.AccessControl.FileSystemRights]$readerRule.FileSystemRights
        $readerForbidden = (
            [System.Security.AccessControl.FileSystemRights]::WriteData -bor
            [System.Security.AccessControl.FileSystemRights]::AppendData -bor
            [System.Security.AccessControl.FileSystemRights]::CreateDirectories -bor
            [System.Security.AccessControl.FileSystemRights]::Delete -bor
            [System.Security.AccessControl.FileSystemRights]::DeleteSubdirectoriesAndFiles
        )
        Test-State (($readerRights -band [System.Security.AccessControl.FileSystemRights]::ReadAndExecute) -eq [System.Security.AccessControl.FileSystemRights]::ReadAndExecute) 'ReaderArea grants labuser read/execute'
        Test-State (($readerRights -band $readerForbidden) -eq 0) 'ReaderArea does not grant labuser create/modify/delete rights'
    }
}

if ((Test-Path -LiteralPath $config.WriterDirectory) -and $testUser) {
    $writerRule = Get-ExplicitUserRule -Path $config.WriterDirectory -Username $config.TestUsername
    Test-State ($null -ne $writerRule) 'WriterArea has an explicit labuser allow rule'
    if ($writerRule) {
        $writerRights = [System.Security.AccessControl.FileSystemRights]$writerRule.FileSystemRights
        Test-State (($writerRights -band [System.Security.AccessControl.FileSystemRights]::Modify) -eq [System.Security.AccessControl.FileSystemRights]::Modify) 'WriterArea grants labuser Modify'
    }
}

if (-not $SkipNetworkChecks) {
    Test-State (Test-Connection -ComputerName $config.LinuxIp -Count 2 -Quiet) "Ubuntu responds at $($config.LinuxIp)"

    $dnsAnswer = Resolve-DnsName -Name $config.DnsServiceName -Server $config.LinuxIp -Type A -DnsOnly -NoHostsFile -ErrorAction SilentlyContinue |
        Where-Object IPAddress -eq $config.LinuxIp
    Test-State ($null -ne $dnsAnswer) "$($config.DnsServiceName) resolves to $($config.LinuxIp)"

    $missingResolved = $false
    try {
        Resolve-DnsName -Name "missing.$($config.DomainName)" -Server $config.LinuxIp -Type A -DnsOnly -NoHostsFile -ErrorAction Stop | Out-Null
        $missingResolved = $true
    }
    catch {
        $missingResolved = $false
    }
    Test-State (-not $missingResolved) "missing.$($config.DomainName) does not resolve"
    Test-State (Test-NetConnection -ComputerName $config.LinuxIp -Port 445 -InformationLevel Quiet) "SMB port 445 is reachable at $($config.LinuxIp)"
}

if ($script:FailureCount -gt 0) {
    Write-Host "Verification completed with $script:FailureCount failure(s)." -ForegroundColor Red
    exit 1
}

Write-Host 'All requested EneasLab Windows setup checks passed.'
exit 0
