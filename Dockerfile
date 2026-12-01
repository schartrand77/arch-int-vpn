# syntax=docker/dockerfile:1
ARG ARCH_IMAGE=archlinux:base@sha256:2c5ac1ad1892a11f26b77c0de62d15556ab4b11e97c166db9706f13e35ab77a7
FROM ${ARCH_IMAGE}
LABEL org.opencontainers.image.authors="schartrand77; original work by binhex"       org.opencontainers.image.source="https://github.com/schartrand77/arch-int-vpn"       org.opencontainers.image.licenses="GPL-3.0"
ARG TARGETARCH
ARG RELEASETAG=dev
ENV HOME=/home/nobody TERM=xterm LANG=en_GB.UTF-8
ENV PATH="/usr/local/bin/system/scripts/docker:${PATH}"
COPY base/helpers/ /usr/local/bin/system/scripts/docker/
COPY base/init.sh /usr/bin/init.sh
COPY base/supervisord.conf /etc/supervisord.conf
COPY base/example-startup-script.sh /home/nobody/scripts/
COPY vendor/ /usr/share/maintenance/vendor/
COPY base/install.sh /root/install-base.sh
RUN /bin/bash /root/install-base.sh "${RELEASETAG}" "${TARGETARCH}"
COPY build/root/*.sh /root/
COPY run/root/*.sh /root/
COPY run/nobody/*.sh /home/nobody/
COPY run/local/*.sh /usr/local/bin/
RUN chmod +x /root/*.sh /home/nobody/*.sh /usr/local/bin/*.sh &&     /bin/bash /root/install.sh arch-int-vpn "${RELEASETAG}" "${TARGETARCH}"
ENTRYPOINT ["/usr/bin/dumb-init", "--"]
