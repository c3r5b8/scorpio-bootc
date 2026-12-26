#!/usr/bin/bash
set -euo pipefail

install -Dm755 /ctx/files/base/usr/libexec/scorpio/scorpio-update /usr/libexec/scorpio/scorpio-update
install -Dm644 /ctx/files/base/usr/lib/systemd/system/scorpio-update.service /usr/lib/systemd/system/scorpio-update.service
install -Dm644 /ctx/files/base/usr/lib/systemd/system/scorpio-update.timer /usr/lib/systemd/system/scorpio-update.timer

systemctl disable bootc-fetch-apply-updates.timer || true
systemctl enable scorpio-update.timer
