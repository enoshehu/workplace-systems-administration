# Stage 02 — UTM host network

This stage attaches both VMs to the same isolated UTM Host Network while keeping Shared Network available for updates.

## Target

| VM adapter | Mode | Purpose |
|---|---|---|
| Adapter 1 | Shared Network | Updates and package installation |
| Adapter 2 | Host Only, `Network 0` | Windows-to-Ubuntu lab traffic |

| Lab setting | Value |
|---|---|
| Guest subnet | `10.20.30.0/24` |
| DHCP | Disabled |
| Windows address | `10.20.30.10/24` |
| Ubuntu address | `10.20.30.20/24` |
| Default gateway on lab adapters | None |

The subnet above is the guest address plan. It does not claim that UTM assigns an address to the host.

## UTM procedure

1. Stop a VM before editing its hardware.
2. Open **UTM → Settings → Network → Host Networks**.
3. Confirm that `Network 0` exists and that UTM reports no DHCP.
4. Open the Windows VM settings.
5. Keep the first network device on **Shared Network**.
6. Set the second network device to **Host Only** and select `Network 0`.
7. Repeat the same adapter configuration for Ubuntu.
8. Save both VM definitions.

## Verification

In UTM, confirm for each VM:

- Adapter 1 is **Shared Network**.
- Adapter 2 is **Host Only**.
- Adapter 2 uses `Network 0`.
- UTM reports that no DHCP is provided.

Guest addressing and bidirectional ping are verified in [Stage 05](05-static-network-configuration.md).

## Evidence

![UTM Host Network without DHCP](assets/screenshots/02-utm-network/C02-S02-HOST-host-network-no-dhcp.png)

**Figure C02-S02:** The selected UTM Host Network is `Network 0`, and UTM reports that no DHCP is provided.

Additional required captures:

- `C02-S01` — sanitized Host Networks overview
- `C02-S03` — Windows VM identity and Host Only adapter
- `C02-S04` — Ubuntu VM identity and Host Only adapter

## Troubleshooting

| Symptom | Check |
|---|---|
| VMs cannot communicate | Both Host Only adapters must use the same `Network 0` |
| Guest has no lab address | Static guest addressing is completed in Stage 05 |
| Updates stop working | Keep Shared Network as Adapter 1 |
| Wrong route is selected | Leave the lab-adapter gateway empty |

## Completion criteria

- Both VMs use the same Host Only network.
- UTM reports that DHCP is disabled.
- The guest address plan is fixed.
- Sanitized adapter evidence is recorded for both VMs.

Live completion is tracked in [`STATUS.md`](../STATUS.md) and the [evidence index](evidence-index.md).
