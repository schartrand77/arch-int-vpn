#!/bin/bash
set -euo pipefail
release=$1
arch=$2
[[ "$arch" == amd64 ]] || { echo 'Only linux/amd64 is validated for this experimental fork' >&2; exit 1; }
# Preserve signature verification; update the entire Arch system together.
pacman -Syu --noconfirm --needed archlinux-keyring bash which gawk sed grep gzip     supervisor nano vi ldns dnsmasq moreutils bind net-tools dos2unix unzip unrar htop jq     ca-certificates curl openbsd-netcat rsync procps-ng iproute2 inetutils iputils     shadow util-linux psmisc gcc make rust kmod openvpn privoxy ipcalc     wireguard-tools libnatpmp iptables microsocks
gcc -std=gnu99 -O2 -Wall -o /usr/bin/dumb-init /usr/share/maintenance/vendor/dumb-init/dumb-init.c
CARGO_HOME=/tmp/maintenance-cargo cargo install --locked --version 0.7.1 --root /usr/local boringtun-cli
pacman -Rns --noconfirm rust gcc make
echo 'en_GB.UTF-8 UTF-8' > /etc/locale.gen
locale-gen
groupadd -f users
usermod -g users -d /home/nobody -s /bin/bash --expiredate= nobody
mkdir -p /config /data /etc/supervisor/conf.d /usr/local/bin/run/{scripts,configs,utils}
chown -R nobody:users /home/nobody /usr/local/bin/run
chmod -R 775 /home/nobody /usr/local/bin/run
chmod +x /usr/bin/init.sh /usr/local/bin/system/scripts/docker/*.sh
printf 'export BASE_RELEASE_TAG=%q\nexport TARGETARCH=%q\n' "$release" "$arch" > /etc/image-build-info
pacman -Q > /usr/share/maintenance/packages.txt
rm -rf /tmp/maintenance-cargo /var/cache/pacman/pkg/*
