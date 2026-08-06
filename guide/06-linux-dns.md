# Stage 06 — Linux DNS

## Goal

Serve `files.eneaslab.test → 10.20.30.20` from Ubuntu and return NXDOMAIN for unknown EneasLab names.

## GUI checks

In Ubuntu **Settings → Network**, confirm that the Host Only connection still shows `10.20.30.20/24` with no gateway. This is `UBUNTU-GUI` evidence; service configuration and status belong to `UBUNTU-TERM`.

After dnsmasq is active, confirm in Windows that `ENEA-WSA-LAB` uses `10.20.30.20` as DNS.

## Configure in Ubuntu Terminal

From the repository root, the reusable script detects the interface holding `10.20.30.20/24`, installs dnsmasq, installs the configuration, restarts the service, and verifies the required record:

```bash
cd project/linux/scripts
chmod +x setup-dns.sh verify-services.sh
./setup-dns.sh
```

If detection is ambiguous:

```bash
./setup-dns.sh --interface <lab-interface>
```

The installed configuration must contain:

```ini
interface=<lab-interface>
bind-interfaces
listen-address=10.20.30.20
domain-needed
bogus-priv
local=/eneaslab.test/
address=/files.eneaslab.test/10.20.30.20
```

`local=/eneaslab.test/` prevents unknown lab names from being forwarded upstream.

## Verify in Ubuntu Terminal

```bash
sudo dnsmasq --test
systemctl is-active dnsmasq
dig @10.20.30.20 files.eneaslab.test A +short
dig @10.20.30.20 missing.eneaslab.test A +noall +comments
sudo ss -lntup | grep ':53'
```

Expected results:

- Configuration syntax is valid.
- Service state is `active`.
- The known record returns `10.20.30.20`.
- The missing record reports `status: NXDOMAIN`.
- Port 53 is bound to the lab address, not the Shared Network address.

For focused logs without visible timestamps:

```bash
sudo journalctl -u dnsmasq -n 20 --no-pager -o cat
```

## Verify in Windows PowerShell

```powershell
Get-DnsClientServerAddress -InterfaceAlias 'ENEA-WSA-LAB' -AddressFamily IPv4
Resolve-DnsName files.eneaslab.test -Server 10.20.30.20 -Type A -DnsOnly -NoHostsFile
Resolve-DnsName files.eneaslab.test -Type A -DnsOnly -NoHostsFile
```

For the negative test, accept only DNS name error 9003:

```powershell
try {
    Resolve-DnsName missing.eneaslab.test -Server 10.20.30.20 `
        -Type A -DnsOnly -NoHostsFile -ErrorAction Stop
    throw 'Unexpected DNS answer'
}
catch {
    if ($_.Exception.NativeErrorCode -eq 9003 -or
        $_.FullyQualifiedErrorId -match 'DNS_ERROR_RCODE_NAME_ERROR') {
        'PASS: expected NXDOMAIN'
    }
    else { throw }
}
```

## Evidence

- `C06-S01` dnsmasq installation
- `C06-S02` Ubuntu lab adapter (`UBUNTU-GUI`)
- `C06-S03` installed dnsmasq configuration (`UBUNTU-TERM`)
- `C06-S04` configuration validation
- `C06-S05` active service state (`UBUNTU-TERM`)
- `C06-S06` local positive and NXDOMAIN results
- `C06-S07` Windows DNS adapter setting
- `C06-S08` Windows successful resolution
- `C06-S09` Windows expected NXDOMAIN

Save native captures and remove visible clocks, dates, timestamps, credentials, serial numbers, and unrelated data.

## Security notes

dnsmasq listens only on the Host Only interface. If UFW is active, the setup script allows TCP and UDP 53 only from `10.20.30.0/24`.
