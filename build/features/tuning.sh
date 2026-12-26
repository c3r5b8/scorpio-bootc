#!/usr/bin/bash
set -euo pipefail

dnf5 install -y --setopt=install_weak_deps=False zram-generator
install -Dm644 /ctx/files/base/usr/lib/systemd/zram-generator.conf /usr/lib/systemd/zram-generator.conf
install -Dm644 /ctx/files/base/usr/lib/sysctl.d/11-scorpio-default.conf /usr/lib/sysctl.d/11-scorpio-default.conf
install -Dm644 /ctx/files/base/usr/lib/sysctl.d/55-hardening.conf /usr/lib/sysctl.d/55-hardening.conf
