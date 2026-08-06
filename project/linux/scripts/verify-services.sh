#!/usr/bin/env bash
set -uo pipefail

readonly LAB_IP='10.20.30.20'
readonly DNS_NAME='files.eneaslab.test'
readonly MISSING_NAME='missing.eneaslab.test'
readonly SHARE_NAME='team'

RUN_SAMBA_AUTH=0
if [[ ${1:-} == '--samba-auth' ]]; then
    RUN_SAMBA_AUTH=1
elif [[ $# -gt 0 ]]; then
    printf 'Usage: %s [--samba-auth]\n' "$(basename -- "$0")" >&2
    exit 2
fi

failures=0
pass() { printf '[PASS] %s\n' "$1"; }
fail() { printf '[FAIL] %s\n' "$1" >&2; failures=$((failures + 1)); }

if [[ "$(hostnamectl --static 2>/dev/null)" == 'eneaslab-files' ]]; then
    pass 'Ubuntu hostname is eneaslab-files'
else
    fail 'Ubuntu hostname is not eneaslab-files'
fi

if ip -o -4 addr show | awk '{print $4}' | grep -Fxq "${LAB_IP}/24"; then
    pass "Ubuntu owns ${LAB_IP}/24"
else
    fail "Ubuntu does not own ${LAB_IP}/24"
fi

if dnsmasq --test >/dev/null 2>&1; then
    pass 'dnsmasq configuration syntax is valid'
else
    fail 'dnsmasq configuration syntax is invalid'
fi

if systemctl is-active --quiet dnsmasq; then
    pass 'dnsmasq is active'
else
    fail 'dnsmasq is not active'
fi

dns_answer="$(dig @"$LAB_IP" "$DNS_NAME" A +short 2>/dev/null)"
if [[ "$dns_answer" == "$LAB_IP" ]]; then
    pass "${DNS_NAME} resolves to ${LAB_IP}"
else
    fail "${DNS_NAME} did not resolve to ${LAB_IP}"
fi

dns_status="$(dig @"$LAB_IP" "$MISSING_NAME" A +noall +comments 2>/dev/null)"
if grep -Fq 'status: NXDOMAIN' <<<"$dns_status"; then
    pass "${MISSING_NAME} returns NXDOMAIN"
else
    fail "${MISSING_NAME} did not return NXDOMAIN"
fi

if testparm -s >/dev/null 2>&1; then
    pass 'Samba configuration syntax is valid'
else
    fail 'Samba configuration syntax is invalid'
fi

if testparm -s 2>/dev/null | grep -Fq '[team]'; then
    pass "Samba share [${SHARE_NAME}] is loaded"
else
    fail "Samba share [${SHARE_NAME}] is not loaded"
fi

if systemctl is-active --quiet smbd; then
    pass 'smbd is active'
else
    fail 'smbd is not active'
fi

if ss -lnt 2>/dev/null | awk '{print $4}' | grep -Eq "(^|\[::ffff:)${LAB_IP}:445$"; then
    pass "SMB is listening on ${LAB_IP}:445"
else
    fail "SMB is not listening on ${LAB_IP}:445"
fi

if ((RUN_SAMBA_AUTH)); then
    printf 'Enter the lab-only Samba password when prompted. Input is not displayed.\n'
    if smbclient "//${LAB_IP}/${SHARE_NAME}" -U labuser -c 'ls'; then
        pass 'Samba authentication and share listing succeeded'
    else
        fail 'Samba authentication or share listing failed'
    fi
else
    printf '[INFO] Samba authentication was not tested; rerun with --samba-auth for an interactive check.\n'
fi

if ((failures)); then
    printf 'Verification completed with %d failure(s).\n' "$failures" >&2
    exit 1
fi

printf 'All requested EneasLab Linux service checks passed.\n'
