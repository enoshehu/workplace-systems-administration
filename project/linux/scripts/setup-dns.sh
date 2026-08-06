#!/usr/bin/env bash
set -euo pipefail

readonly LAB_IP='10.20.30.20'
readonly LAB_SUBNET='10.20.30.0/24'
readonly CONFIG_TARGET='/etc/dnsmasq.d/eneaslab.conf'

SCRIPT_DIR="$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_DIR
readonly CONFIG_TEMPLATE="${SCRIPT_DIR}/../dns/eneaslab.conf"

usage() {
    printf 'Usage: %s [--interface NAME]\n' "$(basename -- "$0")"
}

LAB_INTERFACE=''
while (($#)); do
    case "$1" in
        --interface)
            [[ $# -ge 2 ]] || { usage >&2; exit 2; }
            LAB_INTERFACE="$2"
            shift 2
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

printf '[1/5] Installing dnsmasq and DNS tools...\n'
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y dnsmasq dnsutils

temporary_config="$(mktemp)"
trap 'rm -f -- "$temporary_config"' EXIT
sed "s/__LAB_INTERFACE__/${LAB_INTERFACE}/g" "$CONFIG_TEMPLATE" >"$temporary_config"

printf '[2/5] Installing %s...\n' "$CONFIG_TARGET"
install -o root -g root -m 0644 "$temporary_config" "$CONFIG_TARGET"

printf '[3/5] Validating dnsmasq configuration...\n'
dnsmasq --test

printf '[4/5] Enabling and restarting dnsmasq...\n'
systemctl enable dnsmasq
systemctl restart dnsmasq
systemctl is-active --quiet dnsmasq

if command -v ufw >/dev/null && ufw status | grep -Fq 'Status: active'; then
    printf '[5/5] Restricting DNS firewall access to EneasLab...\n'
    ufw allow in on "$LAB_INTERFACE" from "$LAB_SUBNET" to "$LAB_IP" port 53 proto udp comment 'EneasLab DNS UDP'
    ufw allow in on "$LAB_INTERFACE" from "$LAB_SUBNET" to "$LAB_IP" port 53 proto tcp comment 'EneasLab DNS TCP'
else
    printf '[5/5] UFW is inactive; dnsmasq remains bound only to %s (%s).\n' "$LAB_INTERFACE" "$LAB_IP"
fi

dig_result="$(dig @"$LAB_IP" files.eneaslab.test A +short)"
[[ "$dig_result" == "$LAB_IP" ]] || {
    printf 'DNS verification failed: expected %s, received %s\n' "$LAB_IP" "${dig_result:-no answer}" >&2
    exit 1
}

printf 'EneasLab DNS is active on %s (%s); files.eneaslab.test resolves correctly.\n' "$LAB_INTERFACE" "$LAB_IP"
