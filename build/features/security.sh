#!/usr/bin/bash
set -euo pipefail

install -Dm440 /ctx/files/base/etc/sudoers.d/00_c3r5b8 /etc/sudoers.d/00_c3r5b8
install -Dm644 /ctx/files/base/etc/subuid /etc/subuid
install -Dm644 /ctx/files/base/etc/subgid /etc/subgid
install -Dm644 /ctx/files/base/etc/fstab /etc/fstab
install -Dm644 /ctx/files/base/usr/lib/sysusers.d/10-scorpio-user.conf /usr/lib/sysusers.d/10-scorpio-user.conf
install -Dm644 /ctx/files/base/usr/share/scorpio/authorized_keys /usr/share/scorpio/authorized_keys

mkdir -p /usr/share/scorpio
printf '%s\n' "${SCORPIO_HOST:-base}" > /usr/share/scorpio/hostname

systemctl enable sshd.service
