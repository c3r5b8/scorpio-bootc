#!/usr/bin/bash
set -euo pipefail

dnf5 install -y --setopt=install_weak_deps=False firewalld
install -Dm644 /ctx/files/base/etc/firewalld/zones/public.xml /etc/firewalld/zones/public.xml
install -Dm644 /ctx/files/base/etc/firewalld/zones/trusted.xml /etc/firewalld/zones/trusted.xml
systemctl enable firewalld.service
