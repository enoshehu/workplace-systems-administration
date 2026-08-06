# Stage 0 - EneasLab project overview

**Project:** Workplace Systems Administration
**Author:** Enea Shehu
**Platform:** UTM 4.7.5 with QEMU ARM64 guests

## Objective

Define the final scope, identity, architecture, requirements, evidence rules, and success criteria for a reproducible Windows/Linux administration lab before changing either guest operating system.

By the end of this stage:

- the real UTM environment is recorded;
- the lab has a consistent `EneasLab` identity;
- verified facts are separated from planned configuration;
- the target architecture and address plan are fixed;
- every major requirement is traceable to configuration, manual testing, automation, and evidence.

## Why this matters

Systems-administration documentation must describe the system that actually exists. The original concept used VirtualBox terminology, but the available environment is an Apple Silicon Mac running UTM with ARM64 QEMU guests. Freezing that baseline now prevents later screenshots, procedures, and tests from contradicting the implementation.

The project also treats evidence as part of the work. A configuration is not accepted merely because a setting looks correct; it must be manually exercised, captured, and then checked by an appropriate script or Pester test.

## Prerequisites

- Apple Silicon Mac with UTM installed.
- Existing Windows and Ubuntu ARM64 VM definitions may be reused only after inspection.
- Sufficient host capacity to run both desktop VMs when final integration testing begins.
- ARM64 installation media from official sources when installation or repair is required.
- An ordinary project folder containing no VM disks, installation media, credentials, or licence material. No Git repository is used.

## Environment

### Sanitized host inventory


| Item              | Verified value                |
| ----------------- | ----------------------------- |
| Host class        | MacBook Pro                   |
| Processor         | Apple M2 Pro, 10 cores        |
| Host memory       | 16 GB                         |
| Host architecture | ARM64                         |
| UTM version       | 4.7.5                         |
| UTM backend       | QEMU 10.0 ARM virtual machine |

Serial numbers, hardware UUIDs, account names, and personal filesystem paths are deliberately omitted.

### Existing VM inventory and optimization


| Property                 | Windows          | Ubuntu         |
| ------------------------ | ---------------- | -------------- |
| UTM display name         | `ENEASLAB-WIN11` | `Linux`        |
| State during audit       | Stopped          | Started        |
| Architecture             | ARM64            | ARM64          |
| CPU allocation           | 4 cores          | 2 cores        |
| Memory                   | 6 GB             | 4 GB           |
| Adapter 1                | Shared Network   | Shared Network |
| Adapter 2                | Host Only        | Host Only      |
| Shared host network      | `Network 0`      | `Network 0`    |
| UTM DHCP on host network | None             | None           |

Ubuntu originally had 2 GB of memory. It was raised to 4 GB to provide a practical baseline for a graphical Ubuntu Desktop environment. No guest security, network, disk, firmware, TPM, or operating-system settings were changed during this audit.

The working UTM entry named `Linux` is the in-scope Ubuntu guest for the live pass. The older `ENEASLAB-FILES` entry is a legacy definition and is not used as the live server.

![UTM baseline with the working Linux Ubuntu VM selected](assets/screenshots/00-project-overview/C00-S01-HOST-utm-baseline.jpg)
**Figure C00-S01:** UTM shows the working Ubuntu VM selected as `Linux`; the legacy `ENEASLAB-FILES` definition is not the active server.

## Concepts

### Lab identity


| Purpose                  | Canonical value                                  |
| ------------------------ | ------------------------------------------------ |
| Project title            | Workplace Systems Administration                 |
| Lab display name         | EneasLab                                         |
| Terminal-safe slug       | `eneaslab`                                       |
| UTM Windows VM           | `ENEASLAB-WIN11`                                 |
| Planned Windows hostname | `ENEASLAB-WIN11`                                 |
| UTM Ubuntu VM            | `Linux` (target guest hostname `eneaslab-files`) |
| Planned Ubuntu hostname  | `eneaslab-files`                                 |
| DNS namespace            | `eneaslab.test`                                  |
| DNS service name         | `files.eneaslab.test`                            |
| Samba share              | `\\files.eneaslab.test\team`                     |

The operating-system hostnames make the identity visible in terminal evidence. A future Ubuntu prompt can read `labadmin@eneaslab-files`, while `hostname` on Windows returns `ENEASLAB-WIN11`. The UTM display name and the guest hostname are separate settings and must be evidenced separately.

### GUI-first administration

The project uses the GUI to locate, understand, and inspect important settings. Terminal or PowerShell procedures are used for repeatability, configuration files, service administration, detailed diagnostics, and automated verification. GUI and command-line evidence complement each other; neither substitutes for an effective behavior test.

### Ubuntu GUI and Ubuntu Terminal are separate

Linux administration is documented through two distinct interfaces:


| Interface       | Evidence tag  | Typical work                                                                                | What the evidence proves                                           |
| --------------- | ------------- | ------------------------------------------------------------------------------------------- | ------------------------------------------------------------------ |
| Ubuntu GUI      | `UBUNTU-GUI`  | Settings, Network panel, Files, graphical editor, desktop state                             | The completed graphical setting or visible file state              |
| Ubuntu Terminal | `UBUNTU-TERM` | `ip`, `ping`, package commands, configuration validation, `systemctl`, DNS and Samba checks | Exact command behavior, service state, or configuration validation |

For example, the static-address GUI capture is named `C05-S04-UBUNTU-GUI-static-ip` with its native extension, while the corresponding terminal output is a separate `C05-S05-UBUNTU-TERM-ip-address` capture. A GUI screenshot must not be captioned as terminal proof, and a terminal screenshot must not be used to claim that a graphical setting was inspected.

### Two-adapter separation

Each VM uses:

1. **UTM Shared Network** for internet access, package installation, and updates.
2. **UTM Host Only on shared Host Network `Network 0`** for isolated Windows/Linux communication.

UTM provides no DHCP on the chosen Host Network. Static addressing is therefore intentional. No default gateway will be assigned to the lab adapters, preventing them from replacing the Shared Network route.

### Authentication and authorization layers

Samba access has three distinct layers:

1. Samba authentication.
2. Samba share permissions.
3. Ubuntu filesystem permissions.

The Windows `labuser` and the Samba `labuser` are separate identities even when their usernames match. Windows NTFS tests must run as the actual standard Windows user; an administrator reading an ACL does not prove effective denial.

## Target architecture

![EneasLab architecture](assets/diagrams/lab-architecture.png)
**Figure C00-S02:** EneasLab separates update traffic on UTM Shared Network from static lab traffic on the common UTM Host Network. Ubuntu provides DNS and Samba; Windows provides GUI administration, PowerShell automation, Pester tests, firewall configuration, and NTFS test targets.

The diagram represents the frozen target. VM resources and UTM adapter attachment are verified. Guest editions, versions, hostnames, IP addresses, UEFI/TPM state, services, firewall rules, and permissions remain planned until their corresponding stages are completed.

## Address and service plan


| Device or service                | Planned value                                             |
| -------------------------------- | --------------------------------------------------------- |
| Network                          | `10.20.30.0/24`                                           |
| `.1` address                     | Reserved and unassigned until host reachability is proven |
| Windows host-only address        | `10.20.30.10/24`                                          |
| Ubuntu host-only address         | `10.20.30.20/24`                                          |
| Gateway on host-only adapters    | None                                                      |
| Windows DNS on host-only adapter | `10.20.30.20`                                             |
| DNS record                       | `files.eneaslab.test` → `10.20.30.20`                    |
| Samba directory                  | `/srv/samba/team`                                         |
| Windows share path               | `\\files.eneaslab.test\team`                              |

The specification does not claim that the Mac owns `10.20.30.1`. That address is reserved until Stage 02 demonstrates the actual host-network behavior.

## Technology baseline


| Area               | Technology                                                                 |
| ------------------ | -------------------------------------------------------------------------- |
| Virtualization     | UTM 4.7.5, QEMU backend                                                    |
| Guest architecture | ARM64                                                                      |
| Windows            | Windows 11 Pro ARM64, exact edition/build to verify                        |
| Linux              | Ubuntu Desktop LTS ARM64, exact release to verify                          |
| DNS                | dnsmasq                                                                    |
| File sharing       | Samba                                                                      |
| Windows automation | PowerShell                                                                 |
| Test framework     | Pester                                                                     |
| Documentation      | Markdown                                                                   |
| Source control     | None; ordinary iCloud project folder                                       |
| Evidence           | Sanitized screenshots in their native capture format plus text/XML results |

Windows 11 Pro is the reproducible target. Education may be substituted only if the available university licence requires it and the deviation is recorded before configuration.

## Scope

### Included

- Two complete graphical guest desktops.
- Isolated static IPv4 communication between the guests.
- Ubuntu DNS and SMB services bound or scoped to the lab network.
- Windows local users, firewall rules, and NTFS access control.
- Manual positive and negative testing.
- Attended Pester automation with interactive credential entry.
- Saved logs, machine-readable results, and screenshot evidence.

### Excluded

- Active Directory and Group Policy.
- Internet-facing DNS or SMB services.
- Production-grade high availability, central identity, backup, or monitoring.
- Storing VM disks, installation images, stage copies, passwords, licence material, or personal data in the project folder.
- Claiming unattended SMB automation when a credential must be entered interactively.

## Requirement traceability


| Requirement                             | Configuration stage | Manual test                       | Automated test                                   | Primary evidence                      |
| --------------------------------------- | ------------------: | --------------------------------- | ------------------------------------------------ | ------------------------------------- |
| Windows and Ubuntu desktop VMs          |              03–04 | Visual boot/login check           | OS and hostname checks                           | C03/C04 desktop evidence              |
| Shared and isolated adapters            |              02–05 | Bidirectional ping                | Reachability test                                | C02/C05 network evidence              |
| Static lab addresses                    |                  05 | `ipconfig` / `ip addr` / ping     | Expected address and reachability                | C05 evidence                          |
| `files.eneaslab.test` resolves to `.20` |                  06 | Explicit DNS query to`.20`        | Exact A-record assertion                         | C06 evidence + Pester result          |
| Unknown lab name returns NXDOMAIN       |                  06 | Query`missing.eneaslab.test`      | NXDOMAIN-specific assertion                      | C06 evidence + Pester result          |
| Authenticated Samba share works         |                  07 | Map and create/read/modify/delete | Credentialed share lifecycle in`try/finally`     | C07 evidence + Pester result          |
| Firewall profiles are enabled           |                  08 | GUI and PowerShell inspection     | Profile-state assertions                         | C08 evidence + Pester result          |
| TCP 8080 rule exists                    |                  08 | Inspect effective rule            | Name, direction, protocol, port, action, profile | C08 evidence + Pester result          |
| Ubuntu can ping Windows                 |                  08 | Ping from Ubuntu                  | Reachability test                                | Scoped ICMP rule + C05/C08 evidence   |
| `labuser` reads ReaderArea              |                  09 | Read seeded file as`labuser`      | Effective read operation                         | C09 evidence + Pester result          |
| `labuser` cannot write ReaderArea       |                  09 | Real create attempt is denied     | Negative write assertion                         | C09 denial evidence + Pester result   |
| `labuser` modifies WriterArea           |                  09 | Create/modify/delete as`labuser`  | Effective lifecycle assertion                    | C09 evidence + Pester result          |
| All tests pass and results are saved    |                  11 | Review detailed run               | Pester summary and NUnit/XML output              | C11 evidence + result files           |
| Lab is reproducible                     |              00–12 | Rebuild against guide             | Scripts and evidence audit                       | Final project folder and C12 evidence |

## GUI procedure

1. Open UTM and identify the two existing project VMs.
2. Confirm that `ENEASLAB-WIN11` is stopped before settings inspection. The working Ubuntu entry `Linux` may remain started for live GUI/terminal evidence; stop it only for a settings operation that explicitly requires a stopped VM.
3. Review each VM’s architecture, CPU, memory, disks, and network devices.
4. Keep the working UTM display names `ENEASLAB-WIN11` and `Linux`; normalize the Ubuntu guest hostname separately to `eneaslab-files`.
5. Add short UTM notes describing each VM’s role.
6. Increase Ubuntu memory from 2 GB to 4 GB.
7. Confirm that Adapter 1 is Shared Network on both VMs.
8. Confirm that Adapter 2 is Host Only and points to the same Host Network, `Network 0`, on both VMs.
9. Do not start or reconfigure the guest operating systems in this stage.

## Terminal or PowerShell procedure

No guest commands are run in Stage 0. The host terminal is used only to create and inspect the project-folder structure. Guest configuration begins after planning and UTM network documentation are complete.

## Command explanation

The project-folder tree is a documentation control: it demonstrates separation of implementation, results, narrative guidance, diagrams, and evidence. It does not prove that a guest service is configured.

## Manual verification

Confirm in UTM that:

- `ENEASLAB-WIN11` is stopped for settings inspection, and the working `Linux` entry is identified correctly (it may remain started for live evidence);
- both are ARM64 QEMU VMs;
- Windows has 4 cores and 6 GB memory;
- Ubuntu has 2 cores and 4 GB memory;
- each VM has one Shared Network adapter;
- each VM has one Host Only adapter attached to `Network 0`;
- UTM reports no DHCP for that Host Network.

Then confirm that the project folder contains separate implementation and student-guide areas, a non-secret configuration file, the architecture diagram, this stage, and the evidence index.

## Expected result

The project begins from a truthful, internally consistent baseline. No VirtualBox-specific language remains in the operational design. The lab name is visible in UTM and reserved for the guest hostnames. Planned addresses and services are documented without being marked complete prematurely.

## Automated verification

Stage 00 has no guest-state automation. Project-folder link, image, author, naming, and evidence-index checks are performed as documentation QA. A dedicated evidence-audit script will be added with the automated-testing stage.

## Common problems

- **Mixing VirtualBox and UTM terminology:** screenshots and procedures become impossible to reproduce. Use UTM labels exactly.
- **Assuming two “Host Only” adapters share a network:** verify that both use the same Host Network value.
- **Assuming `.1` belongs to the host:** reserve it until host reachability is tested.
- **Using x64 guest media on Apple Silicon:** use ARM64 media for both guests.
- **Treating a VM display name as the guest hostname:** document and verify each separately.
- **Calling a planned value complete:** keep status explicit until manual behavior and evidence exist.
- **Capturing host identifiers:** crop or redact serial numbers, account names, and personal paths. Lab IP and MAC addresses may remain visible when they are relevant evidence.
- **Mixing Ubuntu interfaces:** label graphical evidence `UBUNTU-GUI` and shell evidence `UBUNTU-TERM`; use separate captures when both matter.
- **Visible time data:** hide or crop clocks and remove dates or timestamps from command output before accepting a screenshot.

## Security considerations

The Shared Network adapter is retained only for updates and installation. DNS and SMB must later be scoped to the isolated lab address/subnet so they are not unnecessarily exposed through the internet-facing adapter. Windows ICMP must be allowed only from the lab subnet. Credentials must be prompted, never embedded. Negative permission tests must execute as the standard user whose access is being assessed.

UTM stage copies and exports are stored outside the documented project tree. They are called restore points or stage copies, not VirtualBox snapshots. Their final naming plan is:

1. `01-clean-install`
2. `02-network-configured`
3. `03-dns-configured`
4. `04-samba-configured`
5. `05-windows-security-configured`
6. `06-automation-complete`

## Evidence produced

- `assets/screenshots/00-project-overview/C00-S01-HOST-utm-baseline.jpg`
- `assets/diagrams/lab-architecture.png`
- `assets/screenshots/00-project-overview/C00-S03-HOST-project-folder-structure.png`
- Requirement-traceability table in this stage
- `evidence-index.md`
- `project/config/lab-config.psd1`
- `project/config/network-plan.md`

## Reflection

The strongest improvement was replacing the theoretical VirtualBox baseline with the UTM environment that is actually available. The audit also showed why configuration labels are not sufficient evidence: “Host Only” had to be checked on both VMs to confirm that both pointed to the same `Network 0`. Separating verified state from planned state now prevents later stages from overstating progress.

The `EneasLab` identity is applied at the virtualization layer and reserved consistently for guest hostnames, DNS, paths, rules, and evidence. This gives the terminal output a recognizable lab identity without relying only on cosmetic prompt customization.

## References

- [UTM documentation — Network device](https://docs.getutm.app/settings-qemu/devices/network/network/)
- [UTM documentation — Windows 11](https://docs.getutm.app/guides/windows/)
- [UTM documentation — Windows guest tools](https://docs.getutm.app/guest-support/windows/)
- [Microsoft — Windows 11 minimum hardware requirements](https://download.microsoft.com/download/7/8/8/788bf5ab-0751-4928-a22c-dffdc23c27f2/Minimum%20Hardware%20Requirements%20for%20Windows%2011.pdf)
- [Ubuntu Desktop documentation](https://ubuntu.com/desktop/docs/en/latest/)
