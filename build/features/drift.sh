#!/usr/bin/bash
set -euo pipefail

install -Dm755 /ctx/files/base/usr/bin/scorpio-drift /usr/bin/scorpio-drift
install -Dm644 /ctx/files/base/usr/lib/scorpio/drift-etc.ignore /usr/lib/scorpio/drift-etc.ignore
install -Dm644 /ctx/files/base/usr/lib/scorpio/drift-home.ignore /usr/lib/scorpio/drift-home.ignore
