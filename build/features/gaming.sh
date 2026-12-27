#!/usr/bin/bash
set -euo pipefail

dnf5 copr enable -y atim/heroic-games-launcher
dnf5 install -y --exclude=wine,wine-core,wine-dxvk,wine-mono \
    steam steam-devices heroic-games-launcher-bin mesa-dri-drivers.i686 mesa-vulkan-drivers.i686

cat /ctx/files/desktop/usr/share/scorpio/battleye-hosts >> /etc/hosts
