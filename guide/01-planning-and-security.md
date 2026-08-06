# Stage 01 — Planning and security

This stage records the lab boundary, account model, recovery plan, and evidence rules before service configuration begins.

## Baseline

| Item | Verified value |
|---|---|
| Host architecture | Apple Silicon ARM64 |
| Virtualization | UTM 4.7.5 with QEMU |
| Windows VM | 4 CPU cores, 6 GB memory |
| Ubuntu VM | 6 CPU cores, 10 GB memory |
| Update adapter | Shared Network |
| Lab adapter | Host Only, `Network 0` |
| Host Network DHCP | Disabled |

I kept the larger Ubuntu allocation already present in UTM because the VM runs a full desktop as well as DNS and Samba. The values above describe the lab, not a production sizing recommendation.

## Security plan

### Network boundary

- Shared Network is used only for updates and package installation.
- DNS and SMB use the Host Only adapter.
- Lab adapters use static addresses and no default gateway.
- Service and firewall rules are limited to `10.20.30.0/24` where possible.

### Accounts

| Account | System | Use |
|---|---|---|
| `labadmin` | Windows | Administrative configuration |
| `labuser` | Windows | Standard-user permission tests |
| `labadmin` | Ubuntu | Administrative configuration |
| `labuser` | Samba | Authenticated share access |

Windows and Samba accounts with the same name remain separate identities. Restricted tests must run as the Windows standard user, not as an administrator.

### Credentials

- Enter credentials interactively.
- Do not place passwords in scripts, Markdown, screenshots, or saved output.
- Use lab-only credentials that are not reused elsewhere.
- Disconnect temporary SMB mappings after tests.

### Recovery points

UTM stage copies are stored outside the documentation folder.

| Name | Point in the build |
|---|---|
| `01-clean-install` | Desktop installation complete |
| `02-network-configured` | Static addresses verified |
| `03-dns-configured` | DNS tests pass |
| `04-samba-configured` | Share lifecycle passes |
| `05-windows-security-configured` | Users, firewall, and NTFS complete |
| `06-automation-complete` | Automated tests pass |

## Procedure

1. Confirm the host architecture and UTM version.
2. Inspect CPU, memory, and adapters for both VMs.
3. Confirm that both Host Only adapters use `Network 0`.
4. Confirm that UTM reports no DHCP for the Host Network.
5. Record the account and credential rules above.
6. Prepare the stage-copy names without storing VM images in the documentation tree.
7. Create the implementation and evidence directories.

## Completion criteria

- UTM version and compatible host resources are recorded.
- The project structure and in-scope VM definitions are identified.
- Network, account, credential, and recovery boundaries are documented.

## Evidence

![UTM version](assets/screenshots/01-planning/C01-S01-HOST-utm-version.jpg)

**Figure C01-S01:** UTM version used for the lab.

![Host resources](assets/screenshots/01-planning/C01-S02-HOST-apple-silicon-resources.jpg)

**Figure C01-S02:** Sanitized host processor and memory summary.

![Project structure](assets/screenshots/01-planning/C01-S03-HOST-project-folder-created.png)

**Figure C01-S03:** Project folders created without displaying a local path or personal attribution.

![UTM manager](assets/screenshots/01-planning/C01-S04-HOST-utm-manager-initial.jpg)

**Figure C01-S04:** UTM manager with the in-scope Ubuntu VM selected.

## Problems noted

- UTM and guest hostnames are separate settings; both must be verified later.
- Host-only connectivity is not proved by adapter selection alone. Stage 05 tests it in both directions.
- A configured ACL is not enough evidence. Stage 09 tests permissions as `labuser`.

## Evidence rules

Published screenshots show only the setting or result being proved. Credentials, host identifiers, account names, local paths, and visible time information are excluded. Lab IP and MAC addresses may remain when required for network verification.

Live completion is tracked in [`STATUS.md`](../STATUS.md) and the [evidence index](evidence-index.md).
