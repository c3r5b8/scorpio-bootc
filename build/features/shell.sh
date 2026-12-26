#!/usr/bin/bash
set -euo pipefail

dnf5 install -y --setopt=install_weak_deps=False dnf5-plugins
dnf5 copr enable -y atim/starship
dnf5 copr enable -y lihaohong/yazi

dnf5 install -y --setopt=install_weak_deps=False \
    fish starship yazi bat btop fastfetch fd-find fzf jq ripgrep tokei onefetch \
    nmap iperf3 bind-utils mtr lm_sensors pciutils usbutils nvtop \
    p7zip unzip rclone restic syncthing android-tools xdg-user-dirs btrfs-progs

sed -i 's|^SHELL=.*|SHELL=/usr/bin/fish|' /etc/default/useradd
