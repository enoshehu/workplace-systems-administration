# Guide

This guide documents the build and verification of **EneasLab**, a Windows 11 and Ubuntu Desktop administration lab running in UTM on Apple Silicon.

Progress is tracked in [STATUS.md](../STATUS.md). Screenshot evidence is listed in the [evidence index](evidence-index.md).

## Stages


| Stage | Topic                                                              |
| ----: | ------------------------------------------------------------------ |
|    00 | [Project overview](00-project-overview.md)                         |
|    01 | [Planning and security](01-planning-and-security.md)               |
|    02 | [UTM host network](02-utm-network.md)                              |
|    03 | [Windows 11 VM](03-windows-vm.md)                                  |
|    04 | [Ubuntu Desktop VM](04-ubuntu-vm.md)                               |
|    05 | [Static network configuration](05-static-network-configuration.md) |
|    06 | [Linux DNS](06-linux-dns.md)                                       |
|    07 | [Linux Samba](07-linux-samba.md)                                   |
|    08 | [Windows users and firewall](08-windows-users-and-firewall.md)     |
|    09 | [NTFS permissions](09-windows-ntfs.md)                             |
|    10 | [Manual testing](10-manual-testing.md)                             |
|    11 | [Automated testing](11-automated-testing.md)                       |
|    12 | [Results and evaluation](12-results-and-evaluation.md)             |

## Evidence labels


| Label         | Source                                |
| ------------- | ------------------------------------- |
| `HOST`        | UTM or sanitized host view            |
| `WIN11-GUI`   | Windows graphical interface           |
| `WIN11-PS`    | PowerShell, command output, or Pester |
| `UBUNTU-GUI`  | Ubuntu graphical interface            |
| `UBUNTU-TERM` | Ubuntu Terminal                       |

Ubuntu GUI and Terminal evidence are captured separately. Published screenshots exclude credentials, serial numbers, account names, local paths, and visible time information. Lab IP and MAC addresses may remain when they are relevant to the result.

## Supporting material

- [Troubleshooting](troubleshooting.md)
- [Glossary](glossary.md)
- [References](references.md)
- [Project results](../project/results/README.md)
