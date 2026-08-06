#!/usr/bin/env bash
set -euo pipefail

readonly LAB_IP='10.20.30.20'
readonly LAB_SUBNET='10.20.30.0/24'
readonly SAMBA_USER='labuser'
readonly SHARE_DIRECTORY='/srv/samba/team'
readonly CONFIG_TARGET='/etc/samba/smb.conf'
readonly CONFIG_BACKUP='/etc/samba/smb.conf.eneaslab-backup'

SCRIPT_DIR="$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_DIR
readonly CONFIG_TEMPLATE="${SCRIPT_DIR}/../samba/team-share.conf"

usage() {
    printf 'Usage: %s [--interface NAME] [--reset-password]\n' "$(basename -- "$0")"
}

LAB_INTERFACE=''
RESET_PASSWORD=0
while (($#)); do
    case "$1" in
        --interface)
            [[ $# -ge 2 ]] || { usage >&2; exit 2; }
            LAB_INTERFACE="$2"
            shift 2
            ;;
        --reset-password)
            RESET_PASSWORD=1
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            printf 'Unknown option: %s\n' "$1" >&2
            usage >&2
            exit 2
            ;;
    esac
done

if [[ ${EUID} -ne 0 ]]; then
    forwarded=("$0")
    [[ -n "$LAB_INTERFACE" ]] && forwarded+=(--interface "$LAB_INTERFACE")
    ((RESET_PASSWORD)) && forwarded+=(--reset-password)
    exec sudo -- "${forwarded[@]}"
fi

[[ -f "$CONFIG_TEMPLATE" ]] || {
    printf 'Configuration template not found: %s\n' "$CONFIG_TEMPLATE" >&2
    exit 1
}

if [[ -z "$LAB_INTERFACE" ]]; then
    mapfile -t detected_interfaces < <(
        ip -o -4 addr show | awk -v address="${LAB_IP}/24" '$4 == address {print $2}'
    )
    if [[ ${#detected_interfaces[@]} -ne 1 ]]; then
        printf 'Could not identify exactly one interface with %s/24. Use --interface NAME.\n' "$LAB_IP" >&2
        exit 1
    fi
    LAB_INTERFACE="${detected_interfaces[0]}"
fi

ip link show dev "$LAB_INTERFACE" >/dev/null
ip -o -4 addr show dev "$LAB_INTERFACE" | awk '{print $4}' | grep -Fxq "${LAB_IP}/24" || {
    printf 'Interface %s does not have %s/24. Complete Stage 05 first.\n' "$LAB_INTERFACE" "$LAB_IP" >&2
    exit 1
}

printf '[1/7] Installing Samba client and server packages...\n'
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y samba smbclient

printf '[2/7] Ensuring the local Samba identity exists...\n'
if ! id "$SAMBA_USER" >/dev/null 2>&1; then
    adduser --system --no-create-home --shell /usr/sbin/nologin --group "$SAMBA_USER"
fi

if ((RESET_PASSWORD)) || ! pdbedit -L -u "$SAMBA_USER" >/dev/null 2>&1; then
    printf 'Enter a new lab-only Samba password when prompted. Input is not displayed.\n'
    smbpasswd -a "$SAMBA_USER"
else
    printf 'The Samba credential for %s already exists; password was not changed.\n' "$SAMBA_USER"
fi

printf '[3/7] Creating the team directory...\n'
install -d -o "$SAMBA_USER" -g "$SAMBA_USER" -m 2770 "$SHARE_DIRECTORY"

temporary_config="$(mktemp)"
trap 'rm -f -- "$temporary_config"' EXIT
sed "s/__LAB_INTERFACE__/${LAB_INTERFACE}/g" "$CONFIG_TEMPLATE" >"$temporary_config"

printf '[4/7] Validating the proposed Samba configuration...\n'
testparm -s "$temporary_config" >/dev/null

printf '[5/7] Installing the Samba configuration...\n'
if [[ -f "$CONFIG_TARGET" && ! -e "$CONFIG_BACKUP" ]]; then
    cp -a -- "$CONFIG_TARGET" "$CONFIG_BACKUP"
fi
install -o root -g root -m 0644 "$temporary_config" "$CONFIG_TARGET"
testparm -s "$CONFIG_TARGET" >/dev/null

printf '[6/7] Enabling and restarting smbd...\n'
systemctl enable smbd
systemctl restart smbd
systemctl is-active --quiet smbd

if command -v ufw >/dev/null && ufw status | grep -Fq 'Status: active'; then
    printf '[7/7] Restricting SMB firewall access to EneasLab...\n'
    ufw allow in on "$LAB_INTERFACE" from "$LAB_SUBNET" to "$LAB_IP" port 445 proto tcp comment 'EneasLab SMB'
else
    printf '[7/7] UFW is inactive; Samba remains bound only to %s (%s).\n' "$LAB_INTERFACE" "$LAB_IP"
fi

printf 'EneasLab Samba is active. Authenticate as %s at \\\\files.eneaslab.test\\team.\n' "$SAMBA_USER"
