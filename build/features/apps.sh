#!/usr/bin/bash
set -euo pipefail

dnf5 copr enable -y wojnilowicz/ungoogled-chromium
dnf5 copr enable -y g3tchoo/prismlauncher

dnf5 install -y --exclude=libreoffice-emailmerge \
    gparted inkscape krita gimp qbittorrent sdrpp telegram-desktop thunderbird wireshark \
    moonlight-qt remmina remmina-plugins-rdp remmina-plugins-vnc krdc ungoogled-chromium prismlauncher \
    libreoffice-writer libreoffice-calc libreoffice-impress libreoffice-draw libreoffice-kf6 hunspell-uk

install -Dm644 /ctx/files/desktop/usr/lib/sysusers.d/20-scorpio-desktop.conf /usr/lib/sysusers.d/20-scorpio-desktop.conf

if [[ -f /usr/share/applications/sdrpp.desktop ]]; then
    if grep -q '^Categories=' /usr/share/applications/sdrpp.desktop; then
        sed -i 's|^Categories=.*|Categories=AudioVideo;Audio;HamRadio;|' /usr/share/applications/sdrpp.desktop
    else
        printf 'Categories=AudioVideo;Audio;HamRadio;\n' >> /usr/share/applications/sdrpp.desktop
    fi
fi
