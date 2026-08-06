# Manual test log

Record the test date in the completed report, not in screenshots.

| ID | System / account | Test | Expected result | Actual result | Status | Evidence |
|---|---|---|---|---|---|---|
| M01 | Windows / PowerShell | Ping `10.20.30.20` | Replies received | — | Not run | C10-S01 |
| M02 | Windows / PowerShell | Resolve `files.eneaslab.test` | `10.20.30.20` | — | Not run | C10-S02 |
| M03 | Windows / PowerShell | Resolve `missing.eneaslab.test` | NXDOMAIN / error 9003 | — | Not run | C10-S03 |
| M04 | Windows / `labuser` | Open `\\files.eneaslab.test\team` | Share opens | — | Not run | C10-S04 |
| M05 | Windows / `labuser` | Create, read, modify, and delete a Samba file | Complete lifecycle | — | Not run | C10-S05 |
| M06 | Windows / `labuser` | Read `ReaderArea\readme.txt` | Success | — | Not run | C10-S06 |
| M07 | Windows / `labuser` | Create a file in `ReaderArea` | Access denied | — | Not run | C10-S07 |
| M08 | Windows / `labuser` | Create, modify, and delete a file in `WriterArea` | Complete lifecycle | — | Not run | C10-S08 |
| M09 | Windows / `labadmin` | Inspect the TCP 8080 firewall rule | Exact rule found | — | Not run | C10-S09 |

For each completed test, note any changed preconditions or steps below the table.
