# Stage 05 — Static network configuration

## Goal

Give both guests fixed EneasLab addresses while keeping UTM Shared Network for updates.

| System | Lab address | Gateway | DNS |
|---|---|---|---|
| Windows 11 | `10.20.30.10/24` | None | `10.20.30.20` |
| Ubuntu Desktop | `10.20.30.20/24` | None | Shared Network/default resolver |

I leave the Host Only gateway empty so the Shared Network adapter remains the only internet route.

## Windows GUI

1. Open **Settings → Network & internet → Ethernet**.
2. Identify the Host Only adapter by comparing its UTM role and MAC address.
3. Rename it `ENEA-WSA-LAB` if a stable name is not already assigned.
4. Open **IP assignment → Edit → Manual → IPv4**.
5. Enter `10.20.30.10`, prefix `24`, no gateway, and preferred DNS `10.20.30.20`.
6. Set the network profile to **Private**.
7. Leave Shared Network automatic.

dnsmasq is not active until Stage 06, so EneasLab name lookups may fail at this point.

## Ubuntu GUI

1. Open **Settings → Network**.
2. Select the Host Only wired connection, not Shared Network.
3. Open **IPv4**, choose **Manual**, and enter `10.20.30.20`, netmask `255.255.255.0`, and no gateway.
4. Save, disconnect, and reconnect the profile.
5. Leave Shared Network automatic.

Label these screenshots `UBUNTU-GUI`. Use `UBUNTU-TERM` only for commands and shell output.

## Verify in PowerShell

```powershell
Get-NetConnectionProfile -InterfaceAlias 'ENEA-WSA-LAB'
Get-NetIPConfiguration -InterfaceAlias 'ENEA-WSA-LAB' |
    Select-Object InterfaceAlias, IPv4Address, IPv4DefaultGateway, DNSServer
Test-Connection -Count 4 10.20.30.20
```

If required, set the category from elevated PowerShell:

```powershell
Set-NetConnectionProfile -InterfaceAlias 'ENEA-WSA-LAB' -NetworkCategory Private
```

Create the narrow ICMP prerequisite before testing Ubuntu-to-Windows ping:

```powershell
New-NetFirewallRule -DisplayName 'EneasLab-Allow-ICMPv4-Lab' `
    -Direction Inbound -Protocol ICMPv4 -IcmpType 8 -Action Allow `
    -Profile Private -RemoteAddress 10.20.30.0/24
```

If the named rule already exists, inspect it instead of creating a duplicate.

## Verify in Ubuntu Terminal

Replace `<lab-interface>` with the interface holding `10.20.30.20/24`.

```bash
ip -br -4 addr show <lab-interface>
ip route
ping -c 4 10.20.30.10
```

The default route must use Shared Network. The route for `10.20.30.0/24` must use the Host Only interface.

## Pass criteria

- Windows owns `10.20.30.10/24` and uses a Private profile.
- Ubuntu owns `10.20.30.20/24`.
- Neither lab adapter has a default gateway.
- Ping succeeds in both directions after the scoped ICMP rule is enabled.

## Evidence

- `C05-S01` Windows lab adapter identified
- `C05-S02` Windows static IPv4 settings
- `C05-S03` Filtered Windows effective configuration
- `C05-S04` Ubuntu lab adapter identified (`UBUNTU-GUI`)
- `C05-S05` Ubuntu static IPv4 settings (`UBUNTU-GUI`)
- `C05-S06` Ubuntu effective IPv4 state (`UBUNTU-TERM`)
- `C05-S07` Windows-to-Ubuntu ping
- `C05-S08` Ubuntu-to-Windows ping

Keep native image formats. Crop clocks, dates, timestamps, serial numbers, and unrelated personal information. Relevant lab IP and MAC values may remain visible.

## Security notes

Do not bridge the lab adapter. Scope ICMP to `10.20.30.0/24`; Stage 08 verifies the rule again.
