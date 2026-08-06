# Stage 08 — Windows users and firewall

## Goal

Create a configuration administrator, preserve a standard test identity, and enforce two narrowly scoped inbound firewall rules.

| Item | Required state |
|---|---|
| `labadmin` | Enabled local administrator |
| `labuser` | Enabled local standard user; not an administrator |
| TCP rule | `EneasLab-Allow-TCP-8080`, inbound Allow, Private, `10.20.30.0/24` |
| ICMP rule | `EneasLab-Allow-ICMPv4-Lab`, echo request, Private, `10.20.30.0/24` |

## GUI procedure

1. Open **Computer Management → Local Users and Groups → Users**.
2. Inspect `labadmin` and `labuser`; create missing accounts with lab-only passwords.
3. Open the **Administrators** group. Confirm `labadmin` is present and `labuser` is absent.
4. Open **Windows Defender Firewall with Advanced Security**.
5. Confirm Domain, Private, and Public firewall profiles are enabled.
6. Inspect the TCP 8080 rule: enabled, inbound, Allow, Private only, remote address `10.20.30.0/24`.
7. Inspect the ICMPv4 echo rule created in Stage 05 with the same profile and scope.

Never capture a password-entry screen after typing begins.

## Configure with PowerShell

From the repository root, run the reusable scripts from elevated PowerShell as `labadmin`:

```powershell
Set-Location .\project\windows\scripts
.\Create-LabUsers.ps1
.\Configure-Firewall.ps1
```

Passwords are requested only when an account must be created. The user script also removes `labuser` from Administrators if necessary. The firewall script recreates the named rules so an old, broad rule cannot survive.

## Verify

```powershell
Get-LocalUser labadmin, labuser | Select-Object Name, Enabled, Description
Get-LocalGroupMember -Group (Get-LocalGroup -SID 'S-1-5-32-544').Name
Get-NetFirewallProfile | Select-Object Name, Enabled, DefaultInboundAction
.\Verify-WindowsSetup.ps1 -SkipNetworkChecks
```

For a focused rule view:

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

Do not test TCP 8080 with `Test-NetConnection` unless a service is deliberately listening. This stage validates firewall policy, not an application server.

## Pass criteria

- `labadmin` is an administrator.
- `labuser` is enabled and absent from Administrators.
- All firewall profiles are enabled.
- Both named rules are enabled, inbound Allow, Private only, and limited to `10.20.30.0/24`.

## Evidence

- `C08-S01` Local Users and Groups
- `C08-S02` `labadmin` account
- `C08-S03` `labuser` standard membership
- `C08-S04` all firewall profiles enabled
- `C08-S05` inbound-rule workflow
- `C08-S06` TCP 8080 rule
- `C08-S07` Private profile and lab scope
- `C08-S08` TCP rule PowerShell query
- `C08-S09` ICMP rule PowerShell query

Save native captures. Crop clocks, dates, timestamps, passwords, recovery keys, serial numbers, and unrelated accounts.

## Security notes

I use `labuser` for restricted tests so administrator rights cannot hide a permission error. In production, account and firewall policy would normally be centrally managed and audited.
