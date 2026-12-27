#!/usr/bin/bash
set -euo pipefail

bash /ctx/build/features/repos.sh
bash /ctx/build/features/codecs.sh
bash /ctx/build/features/kde.sh
bash /ctx/build/features/fonts.sh
bash /ctx/build/features/apps.sh
bash /ctx/build/features/firefox.sh
bash /ctx/build/features/gaming.sh
bash /ctx/build/features/flatpak.sh
bash /ctx/build/features/initramfs.sh
bash /ctx/build/features/cleanup.sh
