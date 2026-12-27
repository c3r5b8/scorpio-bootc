#!/usr/bin/bash
set -euo pipefail

dnf5 install -y flatpak
install -Dm755 /ctx/files/desktop/usr/libexec/scorpio/scorpio-flatpak /usr/libexec/scorpio/scorpio-flatpak
install -Dm644 /ctx/files/desktop/usr/lib/systemd/system/scorpio-flatpak.service /usr/lib/systemd/system/scorpio-flatpak.service
install -Dm644 /ctx/files/desktop/usr/share/scorpio/flatpaks.list /usr/share/scorpio/flatpaks.list

systemctl enable scorpio-flatpak.service
