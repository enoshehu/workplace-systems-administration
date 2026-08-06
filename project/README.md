# Implementation

Reproducible configuration, scripts, tests, and sanitized results for EneasLab.

## Contents

| Path | Purpose |
|---|---|
| [`config/`](config/) | Shared lab values and network plan |
| [`linux/`](linux/) | dnsmasq and Samba configuration |
| [`windows/`](windows/) | Windows administration scripts |
| [`tests/`](tests/) | Pester validation and test runner |
| [`results/`](results/) | Sanitized outputs and reports |
| [`diagrams/`](diagrams/) | Architecture source reference |

## Linux

- `setup-dns.sh` installs and validates dnsmasq.
- `setup-samba.sh` configures the authenticated `team` share.
- `verify-services.sh` checks DNS and Samba state without changing it.
- `eneaslab.conf` and `team-share.conf` contain the service templates.

The scripts select the interface assigned `10.20.30.20/24`. Use `--interface NAME` only when automatic detection is unsuitable.

## Windows

- `Create-LabUsers.ps1` creates or validates the lab accounts.
- `Configure-Firewall.ps1` applies the TCP 8080 and ICMPv4 rules.
- `Configure-Ntfs.ps1` creates and secures the NTFS test areas.
- `Verify-WindowsSetup.ps1` performs read-only state checks.

Run configuration scripts from an elevated PowerShell session. Enter passwords interactively; credentials are never stored in project files.

## Tracking

- [Project status](../STATUS.md)
- [Results](results/README.md)
- [Evidence index](../student-guide/evidence-index.md)
