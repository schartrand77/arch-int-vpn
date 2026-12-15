#!/bin/bash
if [[ "$VPN_PROV" == pia ]]; then
	# Clear old state before making the new tunnel visible to the watchdog.
	rm -f /tmp/getvpnip /tmp/getvpnport /tmp/getvpnextip /tmp/dnsfailure /tmp/portfailure
	if [[ -f /run/pia-dns ]]; then
		# Loopback only. Never inherit Docker DNS or send upstream traffic via eth0.
		dnsmasq --conf-file=/dev/null --no-resolv --no-hosts --bind-interfaces \
			--listen-address=127.0.0.1 --pid-file=/run/pia-dns.pid \
			--server="1.1.1.1@$dev" --server="1.0.0.1@$dev" \
			--all-servers --fast-dns-retry=100,8000 --cache-size=512 || exit 1
	fi
fi
rm -f /tmp/tunneldown
# Keep port assignment and its children in a session we can stop together.
if [[ "$VPN_PROV" == pia ]]; then
	setsid /root/prerunget.sh &
	echo "$!" > /run/pia-session.pid
else
	/root/prerunget.sh &
fi
