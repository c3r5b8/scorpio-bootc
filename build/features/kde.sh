#!/usr/bin/bash
set -euo pipefail

dnf5 copr enable -y birkch/Koi
dnf5 copr enable -y peterwu/rendezvous

dnf5 install -y \
    --exclude=akonadi-server,akonadi-server-mysql,akregator,kaddressbook,kleopatra,kmail,kontact,korganizer \
    --exclude=digikam,dragon,k3b,kamera,kamoso,kmouth,kpat,krusader,ktorrent,neochat,qrca \
    --exclude=abrt-desktop,PackageKit-command-not-found,PackageKit-gstreamer-plugin,fedora-workstation-repositories,kio-gdrive \
    --exclude=plasma-discover,plasma-discover-libs,plasma-discover-notifier,plasma-discover-packagekit,plasma-discover-offline-updates,plasma-discover-flatpak,plasma-discover-kns,plasma-discover-rpm-ostree,plasma-discover-snap,plasma-welcome \
    --exclude=hyperv-daemons,open-vm-tools-desktop,virtualbox-guest-additions,mcelog,zram-generator-defaults \
    --exclude=sssd-client,sssd-common,sssd-kcm,sssd-krb5-common,sssd-nfs-idmap,sssd-proxy \
    --exclude=nfs-utils,nfs-client-utils,nfs-common-utils,nfsv3-client-utils,nfsv4-client-utils \
    --exclude=wine,wine-core,wine-dxvk,wine-mono,glibc-all-langpacks \
    @kde-desktop-environment \
    kate elisa-player gwenview kcalc okular skanpage \
    Koi bibata-cursor-themes papirus-icon-theme tuned-ppd NetworkManager-openconnect qt6-qttools

repo=https://github.com/VorpalBlade/chezmoi_modify_manager
ver=$(curl -fsSLI -o /dev/null -w '%{url_effective}' "$repo/releases/latest")
ver=${ver##*/}
curl -fsSL "$repo/releases/download/$ver/chezmoi_modify_manager-$ver-x86_64-unknown-linux-gnu.tar.gz" \
    | tar -xz -C /tmp chezmoi_modify_manager
install -Dm755 /tmp/chezmoi_modify_manager /usr/bin/chezmoi_modify_manager
mkdir -p /usr/share/scorpio
printf 'chezmoi_modify_manager %s\n' "$ver" >> /usr/share/scorpio/versions

krohnkite_json=$(curl -fsSL https://codeberg.org/api/v1/repos/anametologin/Krohnkite/releases/latest)
krohnkite_ver=$(jq -r '.tag_name' <<<"$krohnkite_json")
krohnkite_url=$(jq -r '.assets[] | select(.name == "krohnkite.kwinscript") | .browser_download_url' <<<"$krohnkite_json" | head -n1)
[[ -n "$krohnkite_ver" && -n "$krohnkite_url" ]]
curl -fsSL -o /tmp/krohnkite.kwinscript "$krohnkite_url"
mkdir -p /usr/share/kwin/scripts/krohnkite
unzip -q /tmp/krohnkite.kwinscript -d /usr/share/kwin/scripts/krohnkite
rm -f /tmp/krohnkite.kwinscript
printf 'krohnkite %s\n' "$krohnkite_ver" >> /usr/share/scorpio/versions

curl -fsSL -o /tmp/papirus-folders https://raw.githubusercontent.com/PapirusDevelopmentTeam/papirus-folders/master/papirus-folders
chmod 0755 /tmp/papirus-folders
/tmp/papirus-folders -C green --theme Papirus
rm -rf /tmp/papirus-folders /var/lib/papirus-folders

touch /etc/plasma-setup-done
install -Dm644 /ctx/files/desktop/etc/plasmalogin.conf.d/autologin.conf /etc/plasmalogin.conf.d/autologin.conf
install -Dm644 /ctx/files/desktop/etc/xdg/kscreenlockerrc /etc/xdg/kscreenlockerrc
install -Dm644 /ctx/files/desktop/etc/xdg/plasma-welcomerc /etc/xdg/plasma-welcomerc
install -Dm644 /ctx/files/desktop/usr/lib/bootc/kargs.d/10-plymouth.toml /usr/lib/bootc/kargs.d/10-plymouth.toml
install -Dm644 /ctx/files/desktop/usr/lib/tmpfiles.d/scorpio-tuned.conf /usr/lib/tmpfiles.d/scorpio-tuned.conf

install -Dm644 /ctx/files/desktop/usr/share/scorpio/kglobalshortcutsrc /usr/share/scorpio/kglobalshortcutsrc
install -Dm755 /ctx/files/desktop/usr/libexec/scorpio/kglobalshortcuts-apply /usr/libexec/scorpio/kglobalshortcuts-apply

install -Dm644 /ctx/files/desktop/usr/lib/systemd/user/scorpio-kglobalshortcuts.service /usr/lib/systemd/user/scorpio-kglobalshortcuts.service

systemctl set-default graphical.target
systemctl enable plasmalogin.service tuned.service tuned-ppd.service
systemctl --global enable scorpio-kglobalshortcuts.service
