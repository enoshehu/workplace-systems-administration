# Troubleshooting

Change one condition at a time. Record the symptom, diagnostic command, cause, correction, and verification result. 


| Symptom                                             | Check                                                                                 | Likely correction                                                                       |
| --------------------------------------------------- | ------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------- |
| Guests cannot reach each other                      | Confirm both UTM adapters use Host Only`Network 0`; inspect `10.20.30.0/24` addresses | Attach both guests to the same Host Network and reconnect the guest profiles            |
| Internet access is lost                             | Inspect default routes                                                                | Keep Shared Network automatic; remove the gateway from the Host Only adapter            |
| Ubuntu can ping Windows only after firewall changes | Check the Windows network category and ICMP rule                                      | Set the lab adapter to Private and scope ICMPv4 echo to`10.20.30.0/24`                  |
| dnsmasq will not start                              | `sudo dnsmasq --test`; `sudo ss -lntup                                                | grep ':53'`                                                                             |
| Known DNS record fails                              | `dig @10.20.30.20 files.eneaslab.test`                                                | Verify the record, bind address, interface name, and service state                      |
| Unknown name resolves                               | Query the Ubuntu server explicitly                                                    | Add`local=/eneaslab.test/` and restart dnsmasq                                          |
| `testparm` passes but the share is missing          | Confirm`[team]` appears in `testparm -s`                                              | Include the EneasLab share file from`smb.conf` or place the block in the main file      |
| Windows reports an SMB credential conflict          | `Get-SmbConnection`; inspect only EneasLab mappings                                   | Disconnect the existing EneasLab mapping and reconnect with the intended Samba identity |
| TCP 445 succeeds but the share does not open        | Test credentials and Linux directory permissions                                      | Remember that port reachability does not prove authentication or authorization          |
| ReaderArea write unexpectedly succeeds              | Run`whoami`; inspect inherited ACLs                                                   | Test as local`labuser`, disable inheritance, and remove unintended write access         |
| WriterArea operation fails                          | `icacls C:\EneasLab\NTFS\WriterArea`                                                  | Grant local`labuser` Modify and verify child inheritance                                |
| Private firewall rule does not apply                | `Get-NetConnectionProfile`                                                            | Set the lab interface to Private or correct the rule profile                            |
| Pester exits with code 3                            | `whoami`                                                                              | Sign in as local`labuser` and rerun                                                     |
| Pester SMB tests fail after manual use              | Inspect the EneasLab SMB connection                                                   | Remove the stale mapping, then enter the Samba credential again                         |

For service logs, avoid screenshotting timestamps. Use focused output such as:

```bash
sudo journalctl -u dnsmasq -n 20 --no-pager -o cat
sudo journalctl -u smbd -n 20 --no-pager -o cat
```

Mark a test `Blocked` when a prerequisite is unavailable; do not mark it as passed.
