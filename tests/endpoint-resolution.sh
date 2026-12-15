#!/bin/bash
# Offline regression tests. Redirect host-file writes into a disposable fixture.
set -eo pipefail
cd "$(dirname "$0")/.."
fixture=$(mktemp -d)
trap 'rm -rf "$fixture"' EXIT
export fixture
source <(sed -e "s|/etc/hosts|$fixture/hosts|g" -e "s|/tmp/endpoints|$fixture/endpoints|g" run/local/tools.sh)
source <(sed '/^source tools.sh$/,$d' run/root/openvpn.sh | sed "s|/tmp/endpoints|$fixture/endpoints|g")

drill() {
    case "${*: -1}" in
        vpn-a.example) printf 'vpn-a.example. 60 IN A 192.0.2.10\nvpn-a.example. 60 IN A 192.0.2.11\n' ;;
        vpn-b.example) printf 'vpn-b.example. 60 IN A 192.0.2.20\n' ;;
        www.privateinternetaccess.com) printf 'www.privateinternetaccess.com. 60 IN A 198.51.100.1\n' ;;
        piaproxy.net) printf 'piaproxy.net. 60 IN A 198.51.100.2\n' ;;
        serverlist.piaservers.net) printf 'serverlist.piaservers.net. 60 IN A 198.51.100.3\n' ;;
        *) return 1 ;;
    esac
}
assert_equal() {
    if [[ "$1" != "$2" ]]; then
        printf 'FAIL: %s\nExpected: %s\nActual: %s\n' "$3" "$2" "$1" >&2
        exit 1
    fi
}

check_case() (
    VPN_PROV=$1 VPN_REMOTE_SERVER=$2 DEBUG=false
    : > "$fixture/hosts"
    resolve_vpn_endpoints >/dev/null
    assert_equal "$VPN_REMOTE_IP_LIST" "$3" 'Firewall allowlist retains required addresses'
    source "$fixture/endpoints"
    assert_equal "${vpn_remote_array[vpn-a.example]}" '192.0.2.10 192.0.2.11' 'First endpoint owns only its addresses'
    if [[ "$VPN_REMOTE_SERVER" == *,* ]]; then
        assert_equal "${vpn_remote_array[vpn-b.example]}" '192.0.2.20' 'Second endpoint owns only its addresses'
    fi
    VPN_REMOTE_SERVER=vpn-a.example VPN_REMOTE_IP=192.0.2.10
    IFS=' ' read -ra vpn_remote_ip_array <<< "$VPN_REMOTE_IP_LIST"
    VPN_REMOTE_PORT=1198 VPN_REMOTE_PROTOCOL=udp openvpn_cli=openvpn
    add_remote_server_ip
    assert_equal "$openvpn_cli" 'openvpn --remote 192.0.2.10 1198 udp --remote 192.0.2.11 1198 udp --remote-random' 'OpenVPN excludes service and other endpoint addresses'
    if [[ -n "${vpn_remote_array[vpn-b.example]-}" ]]; then
        VPN_REMOTE_SERVER=vpn-b.example VPN_REMOTE_PORT=443 VPN_REMOTE_PROTOCOL=tcp openvpn_cli=openvpn
        add_remote_server_ip
        assert_equal "$openvpn_cli" 'openvpn --remote 192.0.2.20 443 tcp --remote-random' 'Second endpoint keeps its own TCP port and addresses'
    fi
    if [[ "$VPN_PROV" == pia ]]; then
        grep -q serverlist.piaservers.net "$fixture/hosts"
        assert_equal "${vpn_remote_array[piaproxy.net]-}" '' 'PIA proxy is not a tunnel endpoint'
    fi
)

check_case pia vpn-a.example '192.0.2.10 192.0.2.11 198.51.100.1 198.51.100.2 198.51.100.3'
check_case pia vpn-a.example,vpn-b.example '192.0.2.10 192.0.2.11 192.0.2.20 198.51.100.1 198.51.100.2 198.51.100.3'
check_case custom vpn-a.example '192.0.2.10 192.0.2.11'
(
    VPN_PROV=custom VPN_REMOTE_SERVER=203.0.113.9 DEBUG=false
    : > "$fixture/hosts"
    resolve_vpn_endpoints
    source "$fixture/endpoints"
    assert_equal "${vpn_remote_array[203.0.113.9]-}" 203.0.113.9 'Literal endpoint replaces stale rotation data'
    assert_equal "${vpn_remote_array[vpn-a.example]-}" '' 'Previous endpoint is cleared'
    VPN_REMOTE_IP=203.0.113.9 VPN_REMOTE_PORT=443 VPN_REMOTE_PROTOCOL=tcp openvpn_cli=openvpn
    add_remote_server_ip
    assert_equal "$openvpn_cli" 'openvpn --remote 203.0.113.9 443 tcp --remote-random' 'Literal endpoint is supported'
)
echo 'PASS: endpoint resolution and OpenVPN remote selection'

(
    VPN_PROV=pia VPN_REMOTE_PROTOCOL=udp VPN_CONFIG=/dev/null
    create_openvpn_cli
    [[ $openvpn_cli == *"--rcvbuf 4194304"* ]]
    [[ $openvpn_cli == *"--server-poll-timeout 10"* && $openvpn_cli != *"--remap-usr1"* ]]
    VPN_PROV=custom
    create_openvpn_cli
    [[ $openvpn_cli == *"--remap-usr1 SIGHUP"* ]]
)
echo 'PASS: PIA uses bounded remote rotation without changing other providers'
