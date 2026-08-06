# Stage 10 — Manual testing

## Goal

Complete one manual matrix before running Pester. I record failures honestly and mark a test `Blocked` when its prerequisite is missing.

## Test record

Store the completed protocol at `project/results/console/EneasLab-Manual-Test-Log.md`.

Each record must contain: test ID, date in the text log, system, effective account, preconditions, steps, expected result, actual result, Pass/Fail/Blocked, and screenshot ID. Dates and timestamps do not appear in screenshots.

## Canonical matrix

| ID | System/account | Test | Expected result | Evidence |
|---|---|---|---|---|
| M01 | Windows / PowerShell | Ping Ubuntu | Replies from `10.20.30.20` | C10-S01 |
| M02 | Windows / PowerShell | Resolve `files.eneaslab.test` | `10.20.30.20` | C10-S02 |
| M03 | Windows / PowerShell | Resolve missing name | NXDOMAIN | C10-S03 |
| M04 | Windows / `labuser` | Open Samba share | Authenticated share opens | C10-S04 |
| M05 | Windows / `labuser` | Samba lifecycle | Create, read, modify, delete | C10-S05 plus C07 lifecycle evidence |
| M06 | Windows / `labuser` | Read ReaderArea | Seed file opens | C10-S06 |
| M07 | Windows / `labuser` | Write ReaderArea | Access denied | C10-S07 |
| M08 | Windows / `labuser` | WriterArea lifecycle | Create, modify, delete | C10-S08 plus C09 lifecycle evidence |
| M09 | Windows / PowerShell | Inspect firewall rule | Exact TCP 8080 policy | C10-S09 |

## Network and DNS commands

```powershell
Test-Connection -Count 4 10.20.30.20
Resolve-DnsName files.eneaslab.test -Type A -DnsOnly -NoHostsFile
Resolve-DnsName files.eneaslab.test -Server 10.20.30.20 -Type A -DnsOnly -NoHostsFile
```

Accept only NXDOMAIN for M03:

```powershell
try {
    Resolve-DnsName missing.eneaslab.test -Server 10.20.30.20 `
        -Type A -DnsOnly -NoHostsFile -ErrorAction Stop
    throw 'Unexpected DNS answer'
}
catch {
    if ($_.Exception.NativeErrorCode -eq 9003 -or
        $_.FullyQualifiedErrorId -match 'DNS_ERROR_RCODE_NAME_ERROR') {
        'PASS: expected NXDOMAIN'
    }
    else { throw }
}
```

## Samba procedure

Remove only an existing EneasLab mapping, then map with the intended identity:

```powershell
if (Get-SmbMapping -LocalPath 'T:' -ErrorAction SilentlyContinue) {
    Remove-SmbMapping -LocalPath 'T:' -Force
}
net use T: \\files.eneaslab.test\team /user:labuser * /persistent:no
Get-SmbConnection | Where-Object ShareName -eq 'team' |
    Select-Object ServerName, ShareName, UserName
```

Create, read, modify, and delete a unique test file. Record every operation in the manual log and cross-reference the separate lifecycle captures from Stage 07. Disconnect with `net use T: /delete /y`.

## NTFS procedure

Switch to the full local `labuser` desktop. Repeat the ReaderArea and WriterArea behavior from Stage 09 and cross-reference its separate lifecycle captures.

## Firewall procedure

```powershell
$rule = Get-NetFirewallRule -DisplayName 'EneasLab-Allow-TCP-8080'
$port = $rule | Get-NetFirewallPortFilter
$scope = $rule | Get-NetFirewallAddressFilter
[pscustomobject]@{
    Name=$rule.DisplayName; Enabled=$rule.Enabled; Profile=$rule.Profile
    Direction=$rule.Direction; Action=$rule.Action; Protocol=$port.Protocol
    LocalPort=$port.LocalPort; RemoteAddress=$scope.RemoteAddress
}
```

M09 passes only for enabled, inbound Allow, TCP 8080, Private, remote `10.20.30.0/24`.

## Evidence

- `C10-S01` ping
- `C10-S02` positive DNS
- `C10-S03` NXDOMAIN
- `C10-S04` authenticated share open
- `C10-S05` completed Samba lifecycle result
- `C10-S06` ReaderArea read
- `C10-S07` ReaderArea write denied
- `C10-S08` completed WriterArea lifecycle result
- `C10-S09` firewall rule result

Use native capture formats. Hide credentials, serial numbers, recovery keys, clocks, dates, timestamps, and unrelated personal information.

## Completion rule

Run Stage 11 only after M01–M09 are complete. Investigate a manual failure instead of weakening its expected result.
