#!/bin/bash
touch /tmp/tunneldown && chmod +r /tmp/tunneldown

if [[ "$VPN_PROV" == pia ]]; then
	if [[ -s /run/pia-session.pid ]]; then
		kill -TERM -- "-$(cat /run/pia-session.pid)" 2>/dev/null || true
	fi
	if [[ -s /run/pia-dns.pid ]]; then
		kill -TERM "$(cat /run/pia-dns.pid)" 2>/dev/null || true
	fi
	rm -f /run/pia-session.pid /run/pia-dns.pid /tmp/getvpnport.pid \
		/tmp/getvpnip /tmp/getvpnextip /tmp/getvpnport
elif [[ "$VPN_PROV" == protonvpn && -f /tmp/getvpnport.pid ]]; then
	kill -TERM "$(cat /tmp/getvpnport.pid)" 2>/dev/null || true
	rm -f /tmp/getvpnport.pid
fi
