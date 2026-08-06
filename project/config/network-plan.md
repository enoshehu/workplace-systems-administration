# Network plan

## Adapters

| Adapter | UTM mode | Purpose | Addressing |
|---|---|---|---|
| 1 | Shared Network | Internet access | Managed by UTM |
| 2 | Host Only, `Network 0` | Isolated lab traffic | Static; no UTM DHCP |

## Addressing

| Assignment | Address |
|---|---|
| Lab subnet | `10.20.30.0/24` |
| Reserved | `10.20.30.1` |
| Windows 11 | `10.20.30.10/24` |
| Ubuntu Desktop | `10.20.30.20/24` |

The Host Only adapters have no default gateway. Windows uses `10.20.30.20` as its DNS server. Both VMs retain Shared Network connectivity for updates.

## Names and services

| Item | Value |
|---|---|
| Windows hostname | `ENEASLAB-WIN11` |
| Ubuntu hostname | `eneaslab-files` |
| DNS namespace | `eneaslab.test` |
| DNS record | `files.eneaslab.test` → `10.20.30.20` |
| SMB path | `\\files.eneaslab.test\team` |

## Network controls

- Windows TCP 8080 inbound: Private profile, lab subnet only
- Windows ICMPv4 echo inbound: lab subnet only
- Ubuntu DNS and SMB: bound or scoped to the Host Only interface

`eneaslab.test` is used only inside this lab.
