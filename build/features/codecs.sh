#!/usr/bin/bash
set -euo pipefail

dnf5 install -y --setopt=install_weak_deps=False \
    libavcodec-freeworld \
    gstreamer1-plugins-bad-free-extras \
    gstreamer1-plugins-bad-freeworld \
    gstreamer1-plugins-ugly
