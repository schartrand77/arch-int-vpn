#!/bin/bash
set -euo pipefail
image=${1:-maintenance/arch-int-vpn:dev}
docker run --rm --network none --entrypoint bash "$image" -euc '
    for command in openvpn wg boringtun-cli privoxy microsocks dumb-init \
        supervisord iptables-nft iptables-legacy jq dnsmasq drill curl dos2unix.sh; do
        command -v "$command" >/dev/null
    done
    bash -n /usr/bin/init.sh
    bash -n /root/start.sh
    bash -n /root/openvpn.sh
    dumb-init --version
    openvpn --version | head -1
    test -s /usr/share/maintenance/packages.txt
    test -s /usr/share/maintenance/vendor/PROVENANCE.md
    ! command -v refresh.sh
    ! command -v github.sh
    grep -q "^SigLevel.*Required" /etc/pacman.conf
'
echo 'PASS: independent VPN image commands, signatures and provenance'
