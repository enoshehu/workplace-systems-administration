# Stage 09 — Windows NTFS permissions

## Goal

Give local `labuser` read-only access to ReaderArea and Modify access to WriterArea, then prove the effective behavior from a real `labuser` session.

| Directory | Required `labuser` behavior |
|---|---|
| `C:\EneasLab\NTFS\ReaderArea` | List and read; cannot create, modify, or delete |
| `C:\EneasLab\NTFS\WriterArea` | List, read, create, modify, and delete |

`SYSTEM` and the built-in Administrators group retain Full control.

## GUI procedure

1. Sign in as `labadmin` and create both folders.
2. Add `ReaderArea\readme.txt` with a short test sentence.
3. Open each folder’s **Properties → Security → Advanced**.
4. Disable inheritance and remove unintended ordinary-user entries.
5. Grant local `labuser` **Read & execute** on ReaderArea.
6. Grant local `labuser` **Modify** on WriterArea.
7. Switch user and sign in to the full desktop as `labuser`; do not use an administrator session for the proof.
8. Show the effective identity with `whoami` or the account menu.
9. Read the seed file, attempt a ReaderArea write, and complete the WriterArea lifecycle.

## Configure with PowerShell

From the repository root as elevated `labadmin`:

```powershell
Set-Location .\project\windows\scripts
.\Configure-Ntfs.ps1
```

The script uses SIDs rather than localized group names, protects the two ACLs from inheritance, resets child inheritance, and displays the final `icacls` output.

## Test as `labuser`

```powershell
whoami
Get-Content 'C:\EneasLab\NTFS\ReaderArea\readme.txt'
New-Item 'C:\EneasLab\NTFS\ReaderArea\should-fail.txt' -ItemType File
```

The final command must return access denied. Any other error is not a valid permission result.

Test WriterArea and clean up:

```powershell
$path = 'C:\EneasLab\NTFS\WriterArea\writer-test.txt'
try {
    'created' | Set-Content $path
    Get-Content $path
    'modified' | Set-Content $path
    Get-Content $path
    Remove-Item $path
    Test-Path $path
}
finally {
    Remove-Item $path -Force -ErrorAction SilentlyContinue
}
```

The two reads must show the expected content and the final `Test-Path` result must be `False`.

## Pass criteria

- `labuser` reads ReaderArea’s seed file.
- Creating a ReaderArea file fails specifically with access denied.
- `labuser` creates, reads, modifies, and deletes a WriterArea file.
- The final ACL contains controlled entries for `SYSTEM`, Administrators, and `labuser`.

## Evidence

- `C09-S01` both NTFS folders
- `C09-S02` ReaderArea Security tab
- `C09-S03` ReaderArea advanced permissions
- `C09-S04` WriterArea Security tab
- `C09-S05` WriterArea advanced permissions
- `C09-S06` proved `labuser` session
- `C09-S07` ReaderArea read
- `C09-S08` ReaderArea access denied
- `C09-S09` WriterArea create
- `C09-S10` WriterArea modify/read
- `C09-S11` WriterArea delete
- `C09-S12` final `icacls` output

Keep create, modify, and delete evidence separate. Use native image formats and remove visible clocks, dates, timestamps, credentials, serial numbers, and unrelated personal paths.

## Security notes

No deny ACE is needed. Clear allow entries make this lab easier to audit. Production ACLs should follow data classification, group-based access, and central review.
