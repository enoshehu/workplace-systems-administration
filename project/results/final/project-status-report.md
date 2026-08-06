# Project status report

## Summary

I have documented the UTM baseline and accepted evidence for the Windows VM, Ubuntu VM, and Host Only network. Static addressing, services, Windows security controls, and end-to-end testing are not yet verified.

Live coverage is maintained in [STATUS.md](../../../STATUS.md) and the [evidence index](../../../student-guide/evidence-index.md).

## Architecture

![EneasLab architecture](../../../student-guide/assets/diagrams/lab-architecture.png)

The target uses separate Shared and Host Only adapters. Ubuntu provides DNS and Samba on the isolated network; Windows is the client and administration workstation.

## Accepted evidence

![UTM Host Only network without DHCP](../../../student-guide/assets/screenshots/02-utm-network/C02-S02-HOST-host-network-no-dhcp.png)

**Figure R01:** UTM confirms that the Host Only network does not provide DHCP.

![Windows UEFI and TPM configuration](../../../student-guide/assets/screenshots/03-windows-vm/C03-S04-HOST-win11-uefi-tpm.jpg)

**Figure R02:** The Windows VM has UEFI boot and a TPM 2.0 device enabled.

![Ubuntu network adapters](../../../student-guide/assets/screenshots/04-ubuntu-vm/C04-S04-HOST-linux-network-adapters.jpg)

**Figure R03:** The Ubuntu VM has Shared Network and Host Only connectivity.

## What remains

- I need to align the guest hostnames with the network plan.
- The Ubuntu release differs from the planned LTS baseline and needs a final decision.
- Both static lab addresses still need configuration and verification.
- DNS, Samba, Windows controls, and test results remain open.

My next milestone is Stage 05: configure both Host Only addresses and prove two-way reachability.

See [STATUS.md](../../../STATUS.md) for the checklist and the [evidence index](../../../student-guide/evidence-index.md) for item-level tracking.
