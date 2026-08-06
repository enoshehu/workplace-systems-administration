# Stage 04 — Ubuntu Desktop VM

This stage records the Ubuntu VM hardware, graphical desktop, terminal access, and system baseline.

## Target configuration

| Item | Value |
|---|---|
| UTM VM name | `Linux` |
| Target guest hostname | `eneaslab-files` |
| Architecture | ARM64 |
| CPU | 6 cores |
| Memory | 10 GB |
| Adapter 1 | Shared Network |
| Adapter 2 | Host Only, `Network 0` |

The UTM display name and Ubuntu hostname are separate settings. The generic UTM name can remain, but the guest hostname must be set to `eneaslab-files` before service evidence is completed.

## UTM procedure

1. Shut down Ubuntu before editing VM hardware.
2. Open the VM settings in UTM.
3. Confirm the ARM64 architecture, CPU, memory, and system disk.
4. Keep Adapter 1 on **Shared Network**.
5. Set Adapter 2 to **Host Only** on `Network 0`.
6. Save the configuration and start Ubuntu.

## Ubuntu GUI checks

1. Sign in and confirm that the graphical desktop loads.
2. Open **Settings → System → About**.
3. Record the Ubuntu release, memory, and virtualization model.
4. Open **Files** and confirm that the desktop file manager works.

GUI captures use the `UBUNTU-GUI` label. They are not used as proof of terminal commands.

## Ubuntu Terminal checks

Open Terminal and run a minimal system inventory:

```bash
printf 'Hostname: '; hostnamectl --static
printf 'Architecture: '; uname -m
. /etc/os-release
printf 'Operating system: %s\n' "$PRETTY_NAME"
```

If the hostname does not match the target, set and verify it:

```bash
sudo hostnamectl set-hostname eneaslab-files
hostnamectl --static
```

Terminal captures use the `UBUNTU-TERM` label. Capture only the command and required output; exclude the shell prompt if it contains an account name.

## Verified state

| Item | Observed result |
|---|---|
| Desktop | Working |
| Architecture in UTM | ARM64 |
| CPU and memory | 6 cores, 10 GB |
| Host Only adapter | `Network 0`, no UTM DHCP |
| Ubuntu release | 25.10 observed; sanitized evidence pending |
| Guest hostname | Does not yet match `eneaslab-files` |

Ubuntu 25.10 differs from the planned LTS baseline. I recorded the difference rather than describing the VM as LTS.

## Evidence

![Ubuntu VM identity](assets/screenshots/04-ubuntu-vm/C04-S01-HOST-linux-identity.jpg)

**Figure C04-S01:** In-scope Ubuntu VM identity in UTM.

![Ubuntu VM resources](assets/screenshots/04-ubuntu-vm/C04-S02-HOST-linux-resources.jpg)

**Figure C04-S02:** ARM64 platform, six CPU cores, and 10 GB memory.

![Ubuntu Host Only adapter](assets/screenshots/04-ubuntu-vm/C04-S04-HOST-linux-network-adapters.jpg)

**Figure C04-S04:** Host Only adapter on `Network 0`; UTM reports no DHCP.

![Ubuntu desktop](assets/screenshots/04-ubuntu-vm/C04-S05-UBUNTU-GUI-desktop-after-install.jpg)

**Figure C04-S05:** Ubuntu graphical desktop running in UTM.

## Additional required evidence

| ID | Requirement |
|---|---|
| C04-S03 | Sanitized disk configuration |
| C04-S06 | About page without a local device or account name |
| C04-S07 | Terminal inventory without a local username or previous hostname |
| C04-S08 | `01-clean-install` UTM stage copy |

## Completion criteria

- The Ubuntu graphical desktop and Files application open.
- Release, architecture, resources, and both adapters are recorded.
- The guest hostname is `eneaslab-files`.
- GUI and Terminal inventory captures remain separate and sanitized.
- Disk and clean-install stage-copy evidence are recorded.

Live completion is tracked in [`STATUS.md`](../STATUS.md) and the [evidence index](evidence-index.md).
