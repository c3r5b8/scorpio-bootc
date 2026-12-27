#!/usr/bin/bash
set -euo pipefail

dnf5 copr enable -y alternateved/keyd
dnf5 install -y --setopt=install_weak_deps=False intel-media-driver iio-sensor-proxy keyd

install -Dm644 /ctx/files/shaula/etc/keyd/default.conf /etc/keyd/default.conf
install -Dm644 /ctx/files/shaula/etc/bluetooth/main.conf /etc/bluetooth/main.conf
install -Dm644 /ctx/files/shaula/etc/NetworkManager/conf.d/98_wifi_powersave.conf /etc/NetworkManager/conf.d/98_wifi_powersave.conf
install -Dm644 /ctx/files/shaula/etc/NetworkManager/conf.d/99_rand_mac.conf /etc/NetworkManager/conf.d/99_rand_mac.conf
install -Dm644 /ctx/files/shaula/usr/lib/firmware/intel/ish/ish_lnlm.bin /usr/lib/firmware/intel/ish/ish_lnlm.bin
install -Dm644 /ctx/files/shaula/usr/lib/dracut/dracut.conf.d/90-scorpio-ish.conf /usr/lib/dracut/dracut.conf.d/90-scorpio-ish.conf

systemctl enable bluetooth.service keyd.service iio-sensor-proxy.service
printf 'shaula\n' > /usr/share/scorpio/hostname
bash /ctx/build/features/initramfs.sh
bash /ctx/build/features/cleanup.sh
