#!/usr/bin/bash
set -euo pipefail

printf 'LANG="en_US.UTF-8"\nLC_TIME="en_IE.UTF-8"\n' > /etc/locale.conf
printf 'KEYMAP=us\n' > /etc/vconsole.conf
ln -sf ../usr/share/zoneinfo/Europe/Kyiv /etc/localtime

dnf5 install -y --setopt=install_weak_deps=False glibc-langpack-en
