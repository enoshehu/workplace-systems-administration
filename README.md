# Workplace Systems Administration Lab

**A small, isolated office network built from scratch: a Windows 11 workstation and an Ubuntu file
server, configured with security controls first and checked with automated tests.**

The lab is called *EneasLab*. It runs as two virtual machines in UTM on an Apple Silicon Mac. The
goal is to show the everyday work of a systems administrator: networking, name resolution, file
sharing, user accounts, firewall rules and file permissions. Every step is documented with
evidence, and every setting can be checked again by a script.

[![Checks](https://github.com/enoshehu/workplace-systems-administration/actions/workflows/checks.yml/badge.svg)](https://github.com/enoshehu/workplace-systems-administration/actions/workflows/checks.yml)

![EneasLab architecture: Windows 11 client and Ubuntu file server on an isolated host-only network](guide/assets/diagrams/lab-architecture.png)

## What the lab builds

| Machine | Role | Address |
|---|---|---|
| Windows 11 Pro (ARM64) | Workstation for users and administration | `10.20.30.10` |
| Ubuntu Desktop (ARM64) | DNS server and file server | `10.20.30.20` |

The two machines talk over an **isolated host-only network** (`10.20.30.0/24`) with fixed addresses
and no DHCP. A second, separate adapter gives internet access only for updates. This keeps lab
traffic off the home network.

## Security controls

These controls are written as configuration and scripts in this repository. Each will be checked by
a test once the lab is complete.

| Area | Control | Where |
|---|---|---|
| **File sharing** | Samba accepts only SMB 3 with **mandatory signing and encryption**. Guest access, NetBIOS and SMB 1/2 are off. The share is bound to the lab network only. | [`team-share.conf`](project/linux/samba/team-share.conf) |
| **Firewall (Windows)** | All profiles on. The only inbound rules (TCP 8080 and ping) are limited to the lab subnet and the Private profile. | [`Configure-Firewall.ps1`](project/windows/scripts/Configure-Firewall.ps1) |
| **Firewall (Linux)** | If UFW is active, SMB port 445 is allowed only from `10.20.30.0/24`. | [`setup-samba.sh`](project/linux/scripts/setup-samba.sh) |
| **Least privilege** | Separate admin and standard accounts. The script removes the test user from Administrators if it was ever added. | [`Create-LabUsers.ps1`](project/windows/scripts/Create-LabUsers.ps1) |
| **File permissions** | A read-only area and a read/write area. Tests prove that the standard user is *denied* writes where it should be. | [`Configure-Ntfs.ps1`](project/windows/scripts/Configure-Ntfs.ps1) |
| **DNS** | dnsmasq answers only on the lab interface and does not forward private or incomplete names. | [`eneaslab.conf`](project/linux/dns/eneaslab.conf) |
| **Secrets** | Passwords are typed at a prompt (as `SecureString` on Windows) and never stored in files or Git. | all scripts |
| **Evidence hygiene** | Screenshots are checked for passwords, serial numbers, personal paths and clocks before they are published. | [evidence rules](guide/README.md#evidence-labels) |

## How it is verified

- **Automated tests (Pester):** [`Lab.Tests.ps1`](project/tests/Lab.Tests.ps1) checks the whole
  lab from the Windows side: static address, DNS answers (including NXDOMAIN for unknown names),
  SMB login, an encrypted SMB 3 connection, the firewall rules, and allowed *and* denied NTFS
  access as the standard user.
- **Linux checks:** [`verify-services.sh`](project/linux/scripts/verify-services.sh) checks
  dnsmasq, Samba and the listening ports.
- **On every push (GitHub Actions):** shellcheck for the Linux scripts, `testparm` validation of
  the Samba configuration (including SMB 3 and encryption), and a check that every documentation
  link and evidence screenshot exists.

## Project status: in progress

| Stage | Topic | Status |
|---:|---|---|
| 00–01 | Scope, planning and security rules | ✅ done |
| 02–04 | Host network and both virtual machines | 🟡 mostly done |
| 05 | Static network addresses | ⛔ next |
| 06–09 | DNS, Samba, users and firewall, NTFS permissions | ⬜ scripts written, not yet applied |
| 10–12 | Manual tests, automated tests, evaluation | ⬜ planned |

Evidence accepted so far: **18 of 105 items**. The scripts and tests are written, but they have
not yet been run against the finished lab. Results will be added under
[`project/results/`](project/results/) as each stage passes. Live progress: [STATUS.md](STATUS.md).

## Repository map

| Path | Contents |
|---|---|
| [`guide/`](guide/README.md) | Step-by-step guide for each stage, with screenshots and the [evidence index](guide/evidence-index.md) |
| [`project/config/`](project/config/) | Lab settings and the [network plan](project/config/network-plan.md) (no secrets) |
| [`project/linux/`](project/linux/) | dnsmasq and Samba configuration and setup scripts |
| [`project/windows/`](project/windows/) | PowerShell scripts for users, firewall and NTFS |
| [`project/tests/`](project/tests/) | Pester test suite and runner |
| [`project/results/`](project/results/) | Test output and [status report](project/results/final/project-status-report.md) |
| [`tools/`](tools/) | Documentation checker used by CI |

Not stored here, on purpose: virtual-machine disks, installation media, passwords, licence keys and
unsanitized screenshots. See [project boundaries](PROJECT-BOUNDARIES.md).

## Tools

UTM (QEMU, ARM64) · Windows 11 Pro · Ubuntu Desktop · PowerShell · Pester · dnsmasq · Samba ·
Bash · GitHub Actions

## Author

Enea Shehu. Licensed under the [MIT License](LICENSE).
