# Stage 11 — Automated testing

## Goal

Run the attended Pester suite from Windows and save repeatable results for Windows, networking, DNS, SMB, firewall, and NTFS behavior.

## Prerequisites

- Stages 05–10 have passed manual verification.
- The tests are available in `project/tests/`.
- Pester 5.2 or later is installed for all users.
- Windows is signed in as the standard local `labuser`.
- The Samba password is available for interactive entry.

The runner refuses to certify NTFS behavior under an administrator account. This protects the validity of the ReaderArea denial test.

## Prepare Pester

As `labadmin`, open an elevated PowerShell window and install Pester if required:

```powershell
Install-Module Pester -MinimumVersion 5.2.0 -Scope AllUsers -Force -SkipPublisherCheck
Get-Module Pester -ListAvailable | Sort-Object Version -Descending | Select-Object -First 1
```

No password belongs in a script, command argument, result file, or screenshot.

## Run the suite

Sign in as `labuser`, open PowerShell at the repository root, and run:

```powershell
Set-Location .\project\tests
.\Run-Tests.ps1
$LASTEXITCODE
```

Enter the separate Samba `labuser` credential when prompted. The runner performs these groups:

| Group | Checks |
|---|---|
| Windows | Windows 11, ARM64, hostname, static address |
| Network | Ubuntu reachability and TCP 445 |
| DNS | Correct A record, normal client lookup, NXDOMAIN for an unknown name |
| SMB | Authenticated mapping and create/read/modify/delete lifecycle |
| Firewall | Profiles enabled; scoped TCP 8080 and ICMPv4 rules |
| NTFS | ReaderArea read, ReaderArea write denial, WriterArea lifecycle |

Temporary files and the temporary SMB mapping are removed even when a test fails.

## Exit codes and result files

| Exit code | Meaning |
|---:|---|
| `0` | All tests passed |
| `1` | One or more tests failed |
| `2` | Runner, configuration, Pester, or result-writing error |
| `3` | Wrong Windows identity for NTFS validation |
| `4` | Samba credential prompt cancelled |

Results are written to:

- `project/results/test-results/EneasLab-Pester-Results.xml`
- `project/results/console/EneasLab-Test-Summary.txt`
- `project/results/final/EneasLab-Final-Test-Summary.txt` after a fully passing run

## Verification

Confirm that:

1. Pester reports zero failed tests.
2. `$LASTEXITCODE` is `0`.
3. The XML and summary files exist.
4. The final summary identifies `ENEASLAB-WIN11` and the local `labuser` identity.
5. No temporary test file, share mapping, or credential remains after the run.

Do not reinterpret a failure as a pass. Correct the environment, rerun the relevant manual test, and then rerun the complete suite.

## Evidence

- `C11-S01-WIN11-PS-pester-version`
- `C11-S02-WIN11-PS-test-file`
- `C11-S03-WIN11-PS-test-run-start`
- `C11-S04-WIN11-PS-detailed-results`
- `C11-S05-WIN11-PS-zero-failures`
- `C11-S06-WIN11-GUI-result-files`

Save each screenshot in its native format. Crop clocks, dates, and timestamps; hide passwords, serial numbers, recovery keys, and unrelated personal data.

## Security notes

- Use the standard account for effective-permission tests.
- Keep credentials interactive and ephemeral.
- Review XML before sharing because failure messages can contain local paths.
- A production test design should use protected secret storage and controlled test identities.
