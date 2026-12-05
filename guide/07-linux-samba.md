# Stage 07 — Linux Samba

## Goal

Provide an authenticated share at `\\files.eneaslab.test\team` backed by `/srv/samba/team`.

Samba authentication, share permissions, and Linux filesystem permissions are separate controls. All three must allow the operation.

## Configure in Ubuntu Terminal

From the repository root, run the reusable setup script:

```bash
cd project/linux/scripts
chmod +x setup-samba.sh verify-services.sh
./setup-samba.sh
```

Enter a new lab-only Samba password when prompted. The password is not displayed or saved in the project.

If the interface cannot be detected:

```bash
./setup-samba.sh --interface <lab-interface>
```

The script:

- installs `samba` and `smbclient`;
- creates a non-login Linux `labuser` if needed;
- creates `/srv/samba/team` with mode `2770`;
- backs up and installs a complete standalone `smb.conf`;
- binds Samba to loopback and the Host Only interface;
- disables guest access and NetBIOS;
- validates and restarts `smbd`.

## Verify in Ubuntu Terminal

```bash
sudo testparm -s
systemctl is-active smbd
stat -c '%U %G %a %n' /srv/samba/team
sudo ss -lnt | grep '10.20.30.20:445'
./verify-services.sh --samba-auth
```

`testparm -s` must display `[team]`. TCP 445 must listen on `10.20.30.20`, not the Shared Network address.

## Ubuntu GUI

1. Open **Files → Other Locations**.
2. Connect to `smb://files.eneaslab.test/team`.
3. Choose **Registered User** and authenticate as the Samba `labuser`.
4. Show the test file created from Windows without displaying the credential dialog.

This uses the same authenticated share path as Windows and avoids granting the Ubuntu desktop account direct filesystem access. Label the capture `UBUNTU-GUI`; it is not proof that `smb.conf` parsed.

## Windows GUI

1. Sign in with the Windows account used for manual testing.
2. Remove only an existing EneasLab mapping if one is present.
3. Open File Explorer and enter `\\files.eneaslab.test\team`.
4. Enter the separate Samba `labuser` credential. Capture the prompt before typing the password.
5. Create a file, add text, read it, modify it, and delete it.
6. Confirm the same file appears and changes in Ubuntu Files.

For an explicit attended mapping:

```powershell
net use T: \\files.eneaslab.test\team /user:labuser * /persistent:no
Get-SmbConnection | Where-Object ShareName -eq 'team' |
    Select-Object ServerName, ShareName, UserName
```

Disconnect after testing:

```powershell
net use T: /delete /y
```

## Pass criteria

- Samba accepts the intended credential and rejects guest access.
- File Explorer opens the share by DNS name.
- Windows can create, read, modify, and delete a file.
- Ubuntu Files shows the same lifecycle.
- No EneasLab mapping remains after cleanup.

## Evidence

- `C07-S01` package installation
- `C07-S02` Samba account creation
- `C07-S03` team directory (`UBUNTU-GUI`)
- `C07-S04` Linux ownership and permissions
- `C07-S05` effective Samba configuration
- `C07-S06` successful `testparm`
- `C07-S07` active `smbd` state (`UBUNTU-TERM`)
- `C07-S08` authentication prompt without password
- `C07-S09` share open
- `C07-S10` file created
- `C07-S11` file visible in Ubuntu Files
- `C07-S12` file modified
- `C07-S13` file deleted
- `C07-S14` TCP 445 listening scope

Use native image formats. Crop clocks, dates, timestamps, credentials, serial numbers, and unrelated personal information.

## Security notes

The configuration requires SMB 3 or later with signing and encryption (Windows 11 supports both), disables guests and NetBIOS, and binds to the lab interface. Older SMB versions are refused because SMB 1 is a common attack path and SMB 2 cannot encrypt traffic. If UFW is active, the setup script allows TCP 445 only from `10.20.30.0/24`.
