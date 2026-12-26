#!/usr/bin/bash
set -euo pipefail

bash /ctx/build/features/locale.sh
bash /ctx/build/features/debloat.sh
bash /ctx/build/features/security.sh
bash /ctx/build/features/shell.sh
bash /ctx/build/features/dev.sh
bash /ctx/build/features/tuning.sh
bash /ctx/build/features/firewall.sh
bash /ctx/build/features/tailscale.sh
bash /ctx/build/features/timers.sh
bash /ctx/build/features/chezmoi.sh
bash /ctx/build/features/drift.sh
bash /ctx/build/features/cleanup.sh
