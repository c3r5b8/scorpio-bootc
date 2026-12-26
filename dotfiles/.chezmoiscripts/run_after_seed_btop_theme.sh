#!/usr/bin/env bash
set -euo pipefail
target="$HOME/.config/btop/themes/current_theme.theme"
[[ -e "$target" || -L "$target" ]] || ln -sf "$HOME/.config/btop/themes/dark.theme" "$target"
