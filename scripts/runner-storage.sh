#!/usr/bin/env bash
set -euo pipefail

df -h / /mnt 2>/dev/null || df -h /

sudo docker image prune -af >/dev/null 2>&1 || true
sudo systemctl stop docker docker.socket containerd >/dev/null 2>&1 || true

sudo rm -rf \
    /usr/share/dotnet /usr/local/lib/android /opt/ghc /usr/local/.ghcup \
    /opt/hostedtoolcache /usr/local/share/boost /usr/local/share/powershell \
    /usr/local/share/chromium /usr/local/lib/node_modules /usr/share/swift \
    /usr/local/julia* /usr/share/miniconda /opt/az /opt/microsoft \
    /opt/google /usr/lib/jvm /var/lib/docker /var/lib/containerd \
    /usr/local/aws-cli /usr/share/az_* /etc/skel/.cargo \
    /home/runner/.rustup /home/runner/.cargo

sudo apt-get -y purge \
    'dotnet-*' 'temurin-*' 'mysql*' 'postgresql*' \
    'google-chrome-*' 'microsoft-edge-*' firefox 'azure-cli' \
    'llvm-*' 'php*' 'mono-*' snapd >/dev/null 2>&1 || true
sudo apt-get -y autoremove >/dev/null 2>&1 || true
sudo apt-get clean >/dev/null 2>&1 || true

sudo swapoff -a >/dev/null 2>&1 || true
sudo rm -f /mnt/swapfile

if mountpoint -q /mnt; then
    mnt_avail_gb="$(df -BG --output=avail /mnt | tail -n 1 | tr -dc '0-9')"
    if [[ -n "$mnt_avail_gb" && "$mnt_avail_gb" -ge 25 ]]; then
        sudo install -d -m 1777 /mnt/tmp
        sudo mount --bind /mnt/tmp /var/tmp
    fi
fi

df -h / /mnt 2>/dev/null || df -h /
