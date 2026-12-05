param(
    [Parameter(Mandatory = $true)]
    [hashtable]$LabConfig,

    [Parameter(Mandatory = $true)]
    [System.Management.Automation.PSCredential]$SmbCredential
)

# Author: Enea Shehu
# EneasLab validation suite.
# Run through Run-Tests.ps1 so configuration, credentials, result paths, and
# the required standard-user identity are supplied consistently.

BeforeAll {
    $config = $LabConfig
    $smbCredentialForRun = $SmbCredential

    function Test-EneasLabAccessDenied {
        param(
            [Parameter(Mandatory = $true)]
            [System.Management.Automation.ErrorRecord]$ErrorRecord
        )

        $exception = $ErrorRecord.Exception
        while ($null -ne $exception) {
            if ($exception -is [System.UnauthorizedAccessException]) {
                return $true
            }
            $exception = $exception.InnerException
        }

        return $ErrorRecord.FullyQualifiedErrorId -match 'UnauthorizedAccess|PermissionDenied'
    }
}

Describe 'Windows 11 client' -Tag 'Windows' {
    BeforeAll {
        $operatingSystem = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop
        $computerSystem = Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction Stop
    }

    It 'runs Windows 11' {
        $operatingSystem.Caption | Should -Match '(?i)Windows 11'
    }

    It 'uses a Windows 11 build number' {
        [int]$operatingSystem.BuildNumber | Should -BeGreaterOrEqual 22000
    }

    It 'uses the expected computer name' {
        $computerSystem.Name | Should -Be $config.WindowsHostname
    }

    It 'runs as an ARM64 virtual PC' {
        $computerSystem.SystemType | Should -Match '(?i)ARM64|ARM-based'
    }

    It 'owns the expected static lab address' {
        $addresses = @(Get-NetIPAddress -AddressFamily IPv4 -IPAddress $config.WindowsIp -ErrorAction SilentlyContinue)
        $addresses.Count | Should -BeGreaterThan 0
    }
}

Describe 'EneasLab network' -Tag 'Network' {
    It 'reaches the Ubuntu lab address' {
        Test-Connection -ComputerName $config.LinuxIp -Count 2 -Quiet -ErrorAction SilentlyContinue |
            Should -BeTrue
    }

    It 'reaches the Samba service on TCP 445' {
        Test-NetConnection -ComputerName $config.LinuxIp -Port 445 `
            -InformationLevel Quiet -WarningAction SilentlyContinue |
            Should -BeTrue
    }
}

Describe 'EneasLab DNS' -Tag 'DNS' {
    It 'resolves the required service name from the Ubuntu DNS server' {
        $answers = @(
            Resolve-DnsName -Name $config.DnsServiceName -Server $config.LinuxIp `
                -Type A -DnsOnly -ErrorAction Stop |
                Where-Object { $_.Type -eq 'A' }
        )

        $answers.IPAddress | Should -Contain $config.LinuxIp
    }

    It 'resolves the service name through the Windows client configuration' {
        $answers = @(
            Resolve-DnsName -Name $config.DnsServiceName -Type A -DnsOnly -ErrorAction Stop |
                Where-Object { $_.Type -eq 'A' }
        )

        $answers.IPAddress | Should -Contain $config.LinuxIp
    }

    It 'returns NXDOMAIN for an unknown EneasLab name' {
        $unknownName = "missing.$($config.DomainName)"
        $resolvedUnexpectedly = $false
        $wasNameError = $false

        try {
            Resolve-DnsName -Name $unknownName -Server $config.LinuxIp `
                -Type A -DnsOnly -ErrorAction Stop | Out-Null
            $resolvedUnexpectedly = $true
        }
        catch {
            $nativeCode = $_.Exception.NativeErrorCode
            $wasNameError = ($nativeCode -eq 9003) -or
                ($_.FullyQualifiedErrorId -match 'DNS_ERROR_RCODE_NAME_ERROR')
        }

        $resolvedUnexpectedly | Should -BeFalse
        $wasNameError | Should -BeTrue
    }
}

Describe 'EneasLab Samba share' -Tag 'SMB' {
    BeforeAll {
        $smbRoot = "\\$($config.DnsServiceName)\$($config.ShareName)"
        $smbDriveName = "WSA$PID"
        $smbDriveCreated = $false
        $smbSetupError = $null

        try {
            New-PSDrive -Name $smbDriveName -PSProvider FileSystem -Root $smbRoot `
                -Credential $smbCredentialForRun -Scope Script -ErrorAction Stop | Out-Null
            $smbDriveCreated = $true
        }
        catch {
            $smbSetupError = $_
        }
    }

    AfterAll {
        if ($smbDriveCreated) {
            Remove-PSDrive -Name $smbDriveName -Scope Script -Force -ErrorAction SilentlyContinue
        }
    }

    It 'authenticates and maps the team share' {
        if ($null -ne $smbSetupError) {
            throw "The Samba share could not be mapped with the supplied credential: $($smbSetupError.Exception.Message)"
        }

        Get-PSDrive -Name $smbDriveName -ErrorAction SilentlyContinue |
            Should -Not -BeNullOrEmpty
    }

    It 'uses an encrypted and signed SMB 3 connection' {
        if (-not $smbDriveCreated) {
            throw 'The SMB security test cannot run because the share was not mapped.'
        }

        $connection = Get-SmbConnection -ServerName $config.DnsServiceName `
            -ShareName $config.ShareName -ErrorAction Stop | Select-Object -First 1
        [version]$connection.Dialect | Should -BeGreaterOrEqual ([version]'3.0')
        $connection.Encrypted | Should -BeTrue
        $connection.Signed | Should -BeTrue
    }

    It 'creates, reads, modifies, and deletes a unique test file' {
        if (-not $smbDriveCreated) {
            throw 'The Samba lifecycle test cannot run because the share was not mapped.'
        }

        $testPath = "$($smbDriveName):\EneasLab-Pester-$([guid]::NewGuid().ToString('N')).txt"
        $initialContent = 'EneasLab SMB create and read test'
        $modifiedContent = 'EneasLab SMB modify test'

        try {
            Set-Content -LiteralPath $testPath -Value $initialContent -Encoding UTF8 -ErrorAction Stop
            Test-Path -LiteralPath $testPath | Should -BeTrue
            (Get-Content -LiteralPath $testPath -Raw -ErrorAction Stop).Trim() |
                Should -Be $initialContent

            Set-Content -LiteralPath $testPath -Value $modifiedContent -Encoding UTF8 -ErrorAction Stop
            (Get-Content -LiteralPath $testPath -Raw -ErrorAction Stop).Trim() |
                Should -Be $modifiedContent

            Remove-Item -LiteralPath $testPath -Force -ErrorAction Stop
            Test-Path -LiteralPath $testPath | Should -BeFalse
        }
        finally {
            if (Test-Path -LiteralPath $testPath -ErrorAction SilentlyContinue) {
                Remove-Item -LiteralPath $testPath -Force -ErrorAction SilentlyContinue
            }
        }
    }
}

Describe 'Windows Firewall' -Tag 'Firewall' {
    It 'has every firewall profile enabled' {
        $profiles = @(Get-NetFirewallProfile -ErrorAction Stop)
        $profiles.Count | Should -BeGreaterThan 0
        @($profiles | Where-Object { -not $_.Enabled }).Count | Should -Be 0
    }

    It 'has one enabled Private inbound allow rule for TCP 8080 from the lab subnet' {
        $rules = @(Get-NetFirewallRule -DisplayName $config.FirewallRuleName -ErrorAction SilentlyContinue)
        $rules.Count | Should -Be 1

        $rule = $rules[0]
        $rule.Enabled.ToString() | Should -Be 'True'
        $rule.Direction | Should -Be 'Inbound'
        $rule.Action | Should -Be 'Allow'
        $rule.Profile.ToString() | Should -Match 'Private'

        $portFilter = $rule | Get-NetFirewallPortFilter -ErrorAction Stop
        $portFilter.Protocol.ToString() | Should -Match '^(TCP|6)$'
        $portFilter.LocalPort.ToString() | Should -Be '8080'

        $addressFilter = $rule | Get-NetFirewallAddressFilter -ErrorAction Stop
        $addressFilter.RemoteAddress -join ',' |
            Should -Match '10\.20\.30\.0/(24|255\.255\.255\.0)'
    }

    It 'has the scoped ICMPv4 echo rule required by the lab' {
        $rules = @(Get-NetFirewallRule -DisplayName $config.IcmpRuleName -ErrorAction SilentlyContinue)
        $rules.Count | Should -Be 1

        $rule = $rules[0]
        $rule.Enabled.ToString() | Should -Be 'True'
        $rule.Direction | Should -Be 'Inbound'
        $rule.Action | Should -Be 'Allow'
        $rule.Profile.ToString() | Should -Match 'Private'

        $icmpFilter = $rule | Get-NetFirewallPortFilter -ErrorAction Stop
        $icmpFilter.Protocol.ToString() | Should -Match 'ICMPv4|1'

        $addressFilter = $rule | Get-NetFirewallAddressFilter -ErrorAction Stop
        $addressFilter.RemoteAddress -join ',' |
            Should -Match '10\.20\.30\.0/(24|255\.255\.255\.0)'
    }
}

Describe 'NTFS effective permissions as labuser' -Tag 'NTFS' {
    It 'is running under the required standard local identity' {
        [System.Security.Principal.WindowsIdentity]::GetCurrent().Name |
            Should -Be "$env:COMPUTERNAME\$($config.TestUsername)"
    }

    It 'can read a seeded file in ReaderArea' {
        $seedFile = Get-ChildItem -LiteralPath $config.ReaderDirectory -File -ErrorAction Stop |
            Select-Object -First 1
        $seedFile | Should -Not -BeNullOrEmpty
        Get-Content -LiteralPath $seedFile.FullName -ErrorAction Stop |
            Should -Not -BeNullOrEmpty
    }

    It 'cannot create a file in ReaderArea' {
        $testPath = Join-Path $config.ReaderDirectory "EneasLab-denied-$([guid]::NewGuid().ToString('N')).txt"
        $createdUnexpectedly = $false
        $accessWasDenied = $false

        try {
            Set-Content -LiteralPath $testPath -Value 'This write must be denied.' `
                -Encoding UTF8 -ErrorAction Stop
            $createdUnexpectedly = $true
        }
        catch {
            $accessWasDenied = Test-EneasLabAccessDenied -ErrorRecord $_
        }
        finally {
            if (Test-Path -LiteralPath $testPath -ErrorAction SilentlyContinue) {
                Remove-Item -LiteralPath $testPath -Force -ErrorAction SilentlyContinue
            }
        }

        $createdUnexpectedly | Should -BeFalse
        $accessWasDenied | Should -BeTrue
    }

    It 'can create, read, modify, and delete a file in WriterArea' {
        $testPath = Join-Path $config.WriterDirectory "EneasLab-writer-$([guid]::NewGuid().ToString('N')).txt"
        $initialContent = 'EneasLab NTFS create and read test'
        $modifiedContent = 'EneasLab NTFS modify test'

        try {
            Set-Content -LiteralPath $testPath -Value $initialContent -Encoding UTF8 -ErrorAction Stop
            Test-Path -LiteralPath $testPath | Should -BeTrue
            (Get-Content -LiteralPath $testPath -Raw -ErrorAction Stop).Trim() |
                Should -Be $initialContent

            Set-Content -LiteralPath $testPath -Value $modifiedContent -Encoding UTF8 -ErrorAction Stop
            (Get-Content -LiteralPath $testPath -Raw -ErrorAction Stop).Trim() |
                Should -Be $modifiedContent

            Remove-Item -LiteralPath $testPath -Force -ErrorAction Stop
            Test-Path -LiteralPath $testPath | Should -BeFalse
        }
        finally {
            if (Test-Path -LiteralPath $testPath -ErrorAction SilentlyContinue) {
                Remove-Item -LiteralPath $testPath -Force -ErrorAction SilentlyContinue
            }
        }
    }
}
