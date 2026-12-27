#!/usr/bin/bash
set -euo pipefail

ver="$(rpm -E %fedora)"
dnf5 install -y \
    "https://download1.rpmfusion.org/free/fedora/rpmfusion-free-release-${ver}.noarch.rpm" \
    "https://download1.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${ver}.noarch.rpm"
