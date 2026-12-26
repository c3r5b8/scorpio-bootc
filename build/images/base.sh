#!/usr/bin/bash
set -euo pipefail

bash /ctx/build/features/locale.sh
bash /ctx/build/features/debloat.sh
bash /ctx/build/features/cleanup.sh
