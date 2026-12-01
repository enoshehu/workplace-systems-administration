# EneasLab

Windows and Linux systems-administration lab built with Windows 11, Ubuntu Desktop, UTM, PowerShell, and Pester.

The lab uses an isolated network for DNS, Samba, firewall, and permission testing while keeping internet access on a separate virtual adapter. Configuration is documented with sanitized screenshot evidence.

> **Status: in progress.** Planning, VM builds and the host-only network are done; static addressing, DNS, Samba and the Pester test run are next. Progress is tracked in [STATUS.md](STATUS.md).

## Architecture

![EneasLab architecture](guide/assets/diagrams/lab-architecture.png)

| Component | Role | Lab address |
|---|---|---|
| Windows 11 | Client and administration workstation | `10.20.30.10/24` |
| Ubuntu Desktop | dnsmasq DNS and Samba file server | `10.20.30.20/24` |
| UTM Shared Network | Updates and package installation | Managed by UTM |
| UTM Host Only network | Isolated lab communication | `10.20.30.0/24` |

Target services:

- DNS: `files.eneaslab.test` → `10.20.30.20`
- SMB: `\\files.eneaslab.test\team`
- Windows Firewall: Private-profile TCP 8080 rule
- NTFS: separate read-only and read/write test areas

## Project structure

| Path | Contents |
|---|---|
| [`guide/`](guide/) | Step-by-step build guide and evidence index |
| [`project/config/`](project/config/) | Non-secret configuration and network plan |
| [`project/linux/`](project/linux/) | dnsmasq and Samba configuration |
| [`project/windows/`](project/windows/) | PowerShell administration scripts |
| [`project/tests/`](project/tests/) | Pester tests and test runner |
| [`project/results/`](project/results/) | Sanitized logs and reports |

## Current status

Stages 00–01 are complete. VM and network evidence is partially complete; static addressing and service validation remain open. See the concise [status tracker](STATUS.md) and [evidence index](guide/evidence-index.md).

## Documentation

- [Build guide](guide/README.md)
- [Network plan](project/config/network-plan.md)
- [Project status report](project/results/final/project-status-report.md)
- [Project boundaries](PROJECT-BOUNDARIES.md)

## Evidence policy

- Screenshots exclude credentials, serial numbers, personal paths, dates, and clocks.
- Lab IP and MAC addresses may remain visible when relevant.
- Linux GUI and Linux terminal evidence use separate source labels.
- Evidence is complete only when its file, caption, guide reference, and index entry agree.
- VM disks, installation media, credentials, and local working files are excluded.

## Author

Enea Shehu

## License

Licensed under the [MIT License](LICENSE).
