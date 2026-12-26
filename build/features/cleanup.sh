#!/usr/bin/bash
set -euo pipefail

rm -rf /tmp/* /var/tmp/*
find /run -xdev -mindepth 1 -depth ! -name '.containerenv' -exec rm -df {} + 2>/dev/null || true
rm -rf /var/cache/libdnf5 /var/cache/dnf /var/log/dnf* /var/lib/dnf/repos
