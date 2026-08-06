# Stage 12 — Results and evaluation

## Goal

Present the final EneasLab state, compare it with the acceptance criteria, and evaluate the design without claiming work that has not been demonstrated.

## Required inputs

- Completed manual matrix M01–M09
- A Pester run with zero failures
- Final DNS, Samba, firewall, and NTFS evidence
- Final UTM stage copies or exports
- A completed evidence index

## Final result matrix

Complete this table from observed evidence:

| Requirement | Manual evidence | Automated evidence | Result |
|---|---|---|---|
| Windows 11 and Ubuntu Desktop operate | Final desktop captures | Windows platform tests | Pending |
| Both guests use Shared and Host Only networking | Stages 03–05 | Address and reachability tests | Pending |
| `files.eneaslab.test` resolves to `10.20.30.20` | M02 | DNS positive test | Pending |
| Unknown EneasLab name returns NXDOMAIN | M03 | DNS negative test | Pending |
| Samba authentication and file lifecycle work | M04–M05 | SMB mapping and lifecycle tests | Pending |
| Firewall profiles and scoped rules are correct | M09 | Firewall tests | Pending |
| ReaderArea is readable but not writable | M06–M07 | NTFS read and denial tests | Pending |
| WriterArea supports create/modify/delete | M08 | NTFS lifecycle test | Pending |
| Machine-readable results are saved | Stage 11 | NUnit XML | Pending |

Replace `Pending` only after the referenced evidence exists.

## Evaluation

Discuss these points briefly and factually:

- What worked as designed
- Problems encountered and how each was diagnosed
- Differences between configured state and effective behavior
- Benefits and limitations of GUI-first administration
- Why credentials were kept interactive
- Limits of a two-VM workgroup lab
- Changes required for production

Production differences should include centralized identity, managed firewall policy, audited backups, monitored DNS/SMB services, formal patching, protected secrets, and recovery testing.

## Final checks

From the repository root:

```powershell
Get-Content .\project\results\console\EneasLab-Test-Summary.txt
Test-Path .\project\results\test-results\EneasLab-Pester-Results.xml
```

Also confirm that the evidence index contains no `Complete` entry whose file is missing or uncited.

## Evidence

- `C12-S01-HOST-both-vms-running`
- `C12-S02-WIN11-GUI-final-desktop`
- `C12-S03-UBUNTU-GUI-final-desktop`
- `C12-S04-WIN11-GUI-final-samba-share`
- `C12-S05-WIN11-PS-final-pester-result`
- `C12-S06-HOST-final-stage-copies`
- `C12-S07-HOST-final-project-structure`

Use native image formats. Crop clocks, dates, timestamps, serial numbers, personal paths, and unrelated information. Never show credentials or licence keys.

## Completion rule

The project is complete only when every acceptance criterion is supported by manual or automated evidence, every required screenshot is captioned and indexed, result files are saved, and the lab can be recreated from the documented procedures.
