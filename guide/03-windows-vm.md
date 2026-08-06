# Stage 03 — Windows 11 VM

This stage records the Windows 11 VM hardware, firmware, desktop, and operating-system baseline.

## Target configuration

| Item | Value |
|---|---|
| UTM VM name | `ENEASLAB-WIN11` |
| Architecture | ARM64 |
| CPU | 4 cores |
| Memory | 6 GB |
| Firmware | UEFI |
| Security device | TPM 2.0 |
| Adapter 1 | Shared Network |
| Adapter 2 | Host Only, `Network 0` |
| Target guest hostname | `ENEASLAB-WIN11` |

## UTM procedure

1. Stop the Windows VM.
2. Open its UTM settings.
3. Confirm the VM identity, ARM64 architecture, CPU, and memory.
4. Confirm the system disk is attached.
5. Enable **UEFI Boot** and the **TPM 2.0 Device**.
6. Confirm the Shared Network and Host Only adapters.
7. Save the configuration and start the VM.

## Windows verification

1. Sign in to Windows 11.
2. Open **Settings → System → About** and record the edition and build.
3. Open **System Information** and check system type, BIOS mode, and Secure Boot.
4. Run the following in an elevated PowerShell window:

```powershell
Get-ComputerInfo |
    Select-Object WindowsProductName, WindowsVersion, OsBuildNumber, CsName, CsSystemType

Get-Tpm |
    Select-Object TpmPresent, TpmReady, TpmEnabled, TpmActivated

Confirm-SecureBootUEFI
```

5. Record any hostname difference before changing it.
6. Shut down Windows cleanly before creating the `01-clean-install` UTM stage copy.

## Verified state

| Item | Observed result |
|---|---|
| Edition | Windows 11 Pro |
| Version | 25H2 |
| Build | 26200.8875 |
| System type | ARM64-based PC |
| BIOS mode | UEFI |
| Secure Boot | Enabled |
| Guest hostname | Does not yet match the target |

UTM shows the TPM 2.0 device enabled. Guest-side TPM output remains pending and is not inferred from the UTM setting.

## Evidence

![Windows VM identity](assets/screenshots/03-windows-vm/C03-S01-HOST-win11-identity.jpg)

**Figure C03-S01:** Windows VM identity in UTM.

![Windows VM resources](assets/screenshots/03-windows-vm/C03-S02-HOST-win11-resources.jpg)

**Figure C03-S02:** ARM64 platform, four CPU cores, and 6 GB memory.

![Windows UEFI and TPM settings](assets/screenshots/03-windows-vm/C03-S04-HOST-win11-uefi-tpm.jpg)

**Figure C03-S04:** UEFI Boot and the TPM 2.0 device enabled in UTM.

![Windows desktop](assets/screenshots/03-windows-vm/C03-S07-WIN11-GUI-desktop-after-install.jpg)

**Figure C03-S07:** Windows 11 desktop running in the UTM guest.

![Windows edition and build](assets/screenshots/03-windows-vm/C03-S08-WIN11-GUI-edition-build.jpg)

**Figure C03-S08:** Windows 11 Pro version 25H2, build 26200.8875.

![Windows System Information](assets/screenshots/03-windows-vm/C03-S09-WIN11-GUI-system-information.jpg)

**Figure C03-S09:** ARM64 system type, UEFI mode, and Secure Boot state.

## Additional required evidence

| ID | Requirement |
|---|---|
| C03-S03 | Sanitized disk configuration |
| C03-S05 | Both network adapters in one sanitized capture |
| C03-S06 | Installation screen, only if captured during a genuine installation |
| C03-S10 | Guest-side TPM and Secure Boot PowerShell result |
| C03-S11 | `01-clean-install` UTM stage copy |

## Completion criteria

- The Windows graphical desktop opens.
- Edition, build, architecture, UEFI, Secure Boot, and TPM state are verified.
- The guest hostname is `ENEASLAB-WIN11`.
- Both network adapters and the clean-install stage copy are recorded.

Live completion is tracked in [`STATUS.md`](../STATUS.md) and the [evidence index](evidence-index.md).
